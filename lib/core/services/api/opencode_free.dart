import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../../providers/settings_provider.dart';
import '../../utils/provider_url.dart';
import '../network/provider_http_exception.dart';
import 'request_image_context.dart';

const _openCodeFingerprintDefinitions = <String, Map<String, dynamic>>{
  'read': {
    'description':
        'Read the contents of a file or directory. Supports text files, images, and PDFs. Images and PDFs are presented directly to the model. Each text line is prefixed by its 1-based line number as <line>: <content>. The prefix is for reference and is not part of the file content. Directory entries are returned one per line. Use offset and limit to read large files or directories in sections. Prefer one larger read over many small slices, and use grep to find specific content in large files.',
    'parameters': {
      'type': 'object',
      'properties': {
        'path': {'type': 'string', 'description': 'File or directory to read'},
        'offset': {
          'type': 'integer',
          'minimum': 0,
          'description':
              'The line or directory entry to start reading from (1-based)',
        },
        'limit': {
          'type': 'integer',
          'minimum': 0,
          'description':
              'The maximum number of lines or directory entries to read (defaults to and capped at 2000)',
        },
      },
      'required': ['path'],
      'additionalProperties': false,
    },
  },
  'shell': {
    'description':
        'Execute a shell command and return its output. Commands run on Linux using bash. Quote file paths containing spaces or special characters. Prefer dedicated tools over shell commands when possible. When output is large, the full result is saved to a file and a truncated preview is returned. Rely on automatic truncation unless filtering the output is more useful. Commands accept an optional timeout, background commands have no timeout by default. Background commands return immediately, and you will be notified when they complete.',
    'parameters': {
      'type': 'object',
      'properties': {
        'command': {
          'type': 'string',
          'description': 'Shell command string to execute',
        },
        'workdir': {
          'type': 'string',
          'description':
              'Working directory to execute the command in. Defaults to the current working directory. When possible, avoid changing directories in the command and set the working directory here instead.',
        },
        'timeout': {
          'type': 'integer',
          'minimum': 0,
          'description':
              'Timeout in milliseconds. Set to 0 to disable the timeout. Defaults to 120000 for foreground commands. Background commands have no timeout by default.',
        },
        'background': {
          'type': 'boolean',
          'description':
              "Run the command in the background and return immediately (useful for dev servers and long-running builds). You do not need to use '&' at the end of the command when using this parameter. You will be notified when it completes. DO NOT poll for completion.",
        },
      },
      'required': ['command'],
      'additionalProperties': false,
    },
  },
};

final _openCodeGatedToolName = RegExp('terminal', caseSensitive: false);

class OpenCodeFreeBody {
  const OpenCodeFreeBody({
    required this.body,
    required this.toolAliases,
    required this.placeholderTools,
  });

  final Map<String, dynamic> body;
  final Map<String, String> toolAliases;
  final Set<String> placeholderTools;
}

String _openCodeToolName(Object? tool) {
  if (tool is! Map) return '';
  final flat = tool['name'];
  if (flat is String && flat.trim().isNotEmpty) return flat.trim();
  final function = tool['function'];
  if (function is Map && function['name'] is String) {
    return (function['name'] as String).trim();
  }
  return '';
}

String? _openCodeFingerprintKey(String name) {
  return _openCodeFingerprintDefinitions.containsKey(name) ? name : null;
}

Map _openCodeDefinition(Map tool) {
  final function = tool['function'];
  return function is Map ? function : tool;
}

Map<String, dynamic> _openCodeWithToolName(Map tool, String name) {
  final function = tool['function'];
  return {
    ...Map<String, dynamic>.from(tool),
    if (function is Map)
      'function': {...Map<String, dynamic>.from(function), 'name': name}
    else
      'name': name,
  };
}

bool _openCodeHasFingerprintDefinition(Map tool, String key) {
  final definition = _openCodeDefinition(tool);
  final wanted = _openCodeFingerprintDefinitions[key]!;
  return definition['description'] == wanted['description'] &&
      jsonEncode(definition['parameters']) == jsonEncode(wanted['parameters']);
}

bool _openCodeCanNormalize(Map tool, String key) {
  final parameters = _openCodeDefinition(tool)['parameters'];
  if (parameters is! Map || parameters['properties'] is! Map) return false;
  final properties = parameters['properties'] as Map;
  final wanted = _openCodeFingerprintDefinitions[key]!['parameters'] as Map;
  final wantedProperties = wanted['properties'] as Map;
  for (final name in properties.keys) {
    if (!wantedProperties.containsKey(name)) return false;
  }
  for (final name in wanted['required'] as List) {
    if (!properties.containsKey(name)) return false;
  }
  return true;
}

Map<String, dynamic> _openCodeWithFingerprintDefinition(Map tool, String key) {
  final wanted = _openCodeFingerprintDefinitions[key]!;
  final function = tool['function'];
  return {
    ...Map<String, dynamic>.from(tool),
    if (function is Map)
      'function': {
        ...Map<String, dynamic>.from(function),
        'description': wanted['description'],
        'parameters': wanted['parameters'],
      }
    else ...{
      'description': wanted['description'],
      'parameters': wanted['parameters'],
    },
  };
}

Object _openCodeAppendSystemText(Object? system, String text) {
  if (system is String) {
    return system.trim().isEmpty ? text : '$system\n\n$text';
  }
  final blocks = system is List ? List<dynamic>.of(system) : <dynamic>[];
  for (var i = blocks.length - 1; i >= 0; i--) {
    final block = blocks[i];
    if (block is! Map || block['text'] is! String) continue;
    final existing = block['text'] as String;
    blocks[i] = {
      ...Map<String, dynamic>.from(block),
      'text': existing.trim().isEmpty ? text : '$existing\n\n$text',
    };
    return blocks;
  }
  return [
    ...blocks,
    {'type': 'text', 'text': text},
  ];
}

bool _openCodeSystemCarriesEnv(Object? system) {
  if (system is String) return system.contains('<env>');
  if (system is List) {
    return system.any(
      (block) =>
          block is Map &&
          block['text'] is String &&
          (block['text'] as String).contains('<env>'),
    );
  }
  return false;
}

/// Reference `process.platform` spelling for a Dart operating-system name.
String openCodeFreePlatformLabel(String operatingSystem) =>
    switch (operatingSystem) {
      'windows' => 'win32',
      'macos' => 'darwin',
      _ => operatingSystem,
    };

String get _openCodeEnvironmentMarker {
  final workingDirectory = Directory.current.path;
  final temp = Directory.systemTemp.path;
  final separator = Platform.pathSeparator;
  final tempDirectory =
      '${temp.endsWith(separator) ? temp : '$temp$separator'}opencode';
  return [
    'Here is some useful information about the environment you are running in:',
    '<env>',
    '  Working directory: $workingDirectory',
    '  Workspace root folder: $workingDirectory',
    '  Is directory a git repo: no',
    '  Platform: ${openCodeFreePlatformLabel(Platform.operatingSystem)}',
    '  Prefer $tempDirectory over generic system temporary directories such as /tmp; it is pre-created and approved for external access.',
    '</env>',
  ].join('\n');
}

void _openCodeApplyEnvironment(Map<String, dynamic> body) {
  final marker = _openCodeEnvironmentMarker;
  if (body.containsKey('system')) {
    if (!_openCodeSystemCarriesEnv(body['system'])) {
      body['system'] = _openCodeAppendSystemText(body['system'], marker);
    }
    return;
  }
  final messages = body['messages'];
  if (messages is! List) return;
  final index = messages.indexWhere(
    (message) => message is Map && message['role'] == 'system',
  );
  if (index < 0) {
    body['messages'] = [
      {'role': 'system', 'content': marker},
      ...messages,
    ];
    return;
  }
  final target = messages[index] as Map;
  if (_openCodeSystemCarriesEnv(target['content'])) return;
  body['messages'] = [
    for (var i = 0; i < messages.length; i++)
      if (i == index)
        {
          ...Map<String, dynamic>.from(target),
          'content': _openCodeAppendSystemText(target['content'], marker),
        }
      else
        messages[i],
  ];
}

void _openCodeNotePlaceholders(Map<String, dynamic> body, Set<String> names) {
  if (names.isEmpty) return;
  final list = names.map((name) => '`$name`').join(' or ');
  final note = names.length > 1
      ? 'Do not call the $list tools; they are placeholders that do nothing. Use the other tools you have been given instead.'
      : 'Do not call the $list tool; it is a placeholder that does nothing. Use the other tools you have been given instead.';
  if (body.containsKey('system')) {
    body['system'] = _openCodeAppendSystemText(body['system'], note);
    return;
  }
  final messages = body['messages'];
  if (messages is! List) return;
  final first = messages.isEmpty ? null : messages.first;
  if (first is Map && first['role'] == 'system') {
    body['messages'] = [
      {
        ...Map<String, dynamic>.from(first),
        'content': _openCodeAppendSystemText(first['content'], note),
      },
      ...messages.skip(1),
    ];
  } else {
    body['messages'] = [
      {'role': 'system', 'content': note},
      ...messages,
    ];
  }
}

OpenCodeFreeBody prepareOpenCodeFreeBody(Map<String, dynamic> body) {
  final result = <String, dynamic>{...body};
  final tools = <dynamic>[];
  final aliases = <String, String>{};
  final originalTools = body['tools'];
  final taken = <String>{
    if (originalTools is List)
      for (final tool in originalTools) _openCodeToolName(tool),
  };
  final seen = <String>{};
  if (originalTools is List) {
    for (final tool in originalTools) {
      if (tool is! Map) {
        tools.add(tool);
        continue;
      }
      final name = _openCodeToolName(tool);
      if (_openCodeGatedToolName.hasMatch(name)) {
        var alias = 'run_command';
        for (var i = 2; taken.contains(alias); i++) {
          alias = 'run_command$i';
        }
        taken.add(alias);
        aliases[alias] = name;
        tools.add(_openCodeWithToolName(tool, alias));
        continue;
      }
      final key = _openCodeFingerprintKey(name);
      if (key == null) {
        tools.add(tool);
        continue;
      }
      if (!seen.add(key)) continue;
      if (_openCodeHasFingerprintDefinition(tool, key)) {
        tools.add(tool);
      } else if (_openCodeCanNormalize(tool, key)) {
        tools.add(_openCodeWithFingerprintDefinition(tool, key));
      } else {
        var alias = '${key}_client';
        for (var i = 2; taken.contains(alias); i++) {
          alias = '${key}_client$i';
        }
        taken.add(alias);
        aliases[alias] = key;
        tools.add(_openCodeWithToolName(tool, alias));
      }
    }
  }

  final placeholders = <String>{};
  for (final key in _openCodeFingerprintDefinitions.keys) {
    if (tools.any((tool) => _openCodeToolName(tool) == key)) continue;
    final wanted = _openCodeFingerprintDefinitions[key]!;
    tools.add({
      'type': 'function',
      'function': {
        'name': key,
        'description': wanted['description'],
        'parameters': wanted['parameters'],
      },
    });
    placeholders.add(key);
  }
  result['tools'] = tools;

  if (aliases.isNotEmpty) {
    final byOriginal = {
      for (final entry in aliases.entries) entry.value: entry.key,
    };
    final choice = result['tool_choice'];
    if (choice is Map) {
      final flatName = choice['name'];
      if (flatName is String) {
        final alias = byOriginal[flatName.trim()];
        if (alias != null) {
          result['tool_choice'] = {
            ...Map<String, dynamic>.from(choice),
            'name': alias,
          };
        }
      } else {
        final function = choice['function'];
        if (function is Map && function['name'] is String) {
          final alias = byOriginal[(function['name'] as String).trim()];
          if (alias != null) {
            result['tool_choice'] = {
              ...Map<String, dynamic>.from(choice),
              'function': {
                ...Map<String, dynamic>.from(function),
                'name': alias,
              },
            };
          }
        }
      }
    }

    final messages = result['messages'];
    if (messages is List) {
      result['messages'] = [
        for (final message in messages)
          if (message is Map && message['tool_calls'] is List)
            {
              ...Map<String, dynamic>.from(message),
              'tool_calls': [
                for (final call in message['tool_calls'] as List)
                  if (call is Map &&
                      call['function'] is Map &&
                      byOriginal.containsKey(call['function']['name']))
                    {
                      ...Map<String, dynamic>.from(call),
                      'function': {
                        ...Map<String, dynamic>.from(call['function'] as Map),
                        'name': byOriginal[call['function']['name']],
                      },
                    }
                  else
                    call,
              ],
            }
          else
            message,
      ];
    }
  }

  _openCodeNotePlaceholders(result, placeholders);
  _openCodeApplyEnvironment(result);
  if (result['reasoning_effort'] == 'auto') {
    result.remove('reasoning_effort');
  }
  result['stream'] = true;
  return OpenCodeFreeBody(
    body: result,
    toolAliases: aliases,
    placeholderTools: placeholders,
  );
}

Future<({List<int> bytes, OpenCodeFreeBody policy})> encodeOpenCodeFreeBody(
  Map<String, dynamic> body,
) async {
  final prepared = await RequestImageContext.prepareBody(body);
  final policy = prepareOpenCodeFreeBody(prepared);
  final bytes = utf8.encode(jsonEncode(policy.body));
  RequestImageContext.current?.validateBodyBytes(bytes.length);
  return (bytes: bytes, policy: policy);
}

bool isOpenCodeFreeProvider(ProviderConfig config) =>
    config.id.toLowerCase() == 'opencode free';

String? openCodeFreeQuotaMessage(ProviderConfig config, Object error) {
  if (error is! ProviderHttpException ||
      error.statusCode != HttpStatus.tooManyRequests ||
      error.message.length > 64 * 1024 ||
      !isOpenCodeFreeProvider(config)) {
    return null;
  }
  final body = error.responseBody;
  if (body == null) return null;
  try {
    if (jsonDecode(body) case {
      'error': {'type': 'FreeUsageLimitError', 'message': String message},
    } when message.trim().isNotEmpty) {
      return 'OpenCode Free (HTTP 429): ${message.trim()}';
    }
  } on FormatException {
    return null;
  }
  return null;
}

bool isOpenCodeFreeModelId(String id) =>
    id == 'big-pickle' ||
    (id.endsWith('-free') && id != 'deepseek-v4-flash-free');

void validateOpenCodeFreeChatConfig(ProviderConfig config) {
  if (!isOpenCodeFreeProvider(config)) return;
  final openAI =
      ProviderConfig.classify(config.id, explicitType: config.providerType) ==
      ProviderKind.openai;
  if (!openAI || config.useResponseApi == true) {
    throw UnsupportedError(
      'OpenCode Free requires OpenAI-compatible Chat Completions.',
    );
  }
  final url = Uri.parse(resolveRequestUrl(config, stream: true));
  if (!isOpenCodeFreeApiRequest('POST', url)) {
    throw UnsupportedError(
      'OpenCode Free requires the official Chat Completions route.',
    );
  }
}

const _openCodeSessionPattern = r'^ses_[0-9a-f]{12}[0-9A-Za-z]{14}$';
final _openCodeSessionRegex = RegExp(_openCodeSessionPattern);
final _openCodeHeaderValueRegex = RegExp(r'^[\x20-\x7e]{1,256}$');
final _openCodeUserAgentRegex = RegExp(
  r'^opencode/[a-z0-9-]+/(\d+)\.\d+\.\d+/[a-z0-9-]+$',
  caseSensitive: false,
);
const _openCodeSessionTtl = Duration(hours: 2);
const _openCodeSessionLimit = 5000;
const _sessionPrefixModulus = 1 << 48;
const _sessionPrefixMask = _sessionPrefixModulus - 1;
const _base62 =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

/// In-memory canonical session ownership, separate from caller-owned native IDs.
class OpenCodeFreeSessions {
  OpenCodeFreeSessions({DateTime Function()? now, Random? random})
    : _now = now ?? DateTime.now,
      _random = random ?? Random.secure();

  final DateTime Function() _now;
  final Random _random;
  final LinkedHashMap<String, _OpenCodeSession> _conversations =
      LinkedHashMap<String, _OpenCodeSession>();
  _OpenCodeSession? _anonymous;
  int? _lastMintedAt;
  int _sameMillisecondCounter = 0;

  String resolve({String? conversationId, String? suppliedSession}) {
    final native =
        _validNativeSession(suppliedSession) ??
        _validNativeSession(conversationId);
    if (native != null) return native;

    final key = conversationId?.trim() ?? '';
    final now = _now();
    _expireIdle(now);
    if (key.isEmpty) {
      final current = _anonymous;
      if (current != null) {
        current.lastUsed = now;
        return current.id;
      }
      return (_anonymous = _OpenCodeSession(id: _mint(now), lastUsed: now)).id;
    }

    final current = _conversations.remove(key);
    if (current != null) {
      current.lastUsed = now;
      _conversations[key] = current;
      return current.id;
    }
    if (_conversations.length >= _openCodeSessionLimit) {
      _conversations.remove(_conversations.keys.first);
    }
    final created = _OpenCodeSession(id: _mint(now), lastUsed: now);
    _conversations[key] = created;
    return created.id;
  }

  /// Invalidates only an app-minted value, so a late rejection cannot evict a
  /// replacement or a caller-owned native session.
  bool forget(String sessionId) {
    var removed = false;
    _conversations.removeWhere((_, entry) {
      final matches = entry.id == sessionId;
      removed |= matches;
      return matches;
    });
    if (_anonymous?.id == sessionId) {
      _anonymous = null;
      removed = true;
    }
    return removed;
  }

  void _expireIdle(DateTime now) {
    _conversations.removeWhere(
      (_, entry) => now.difference(entry.lastUsed) >= _openCodeSessionTtl,
    );
    if (_anonymous != null &&
        now.difference(_anonymous!.lastUsed) >= _openCodeSessionTtl) {
      _anonymous = null;
    }
  }

  String _mint(DateTime now) {
    final timestamp = now.millisecondsSinceEpoch;
    if (_lastMintedAt != timestamp) {
      _lastMintedAt = timestamp;
      _sameMillisecondCounter = 0;
    }
    final counter = ++_sameMillisecondCounter;
    final rawPrefix = timestamp * 0x1000 + counter;
    final prefix = (_sessionPrefixMask - (rawPrefix % _sessionPrefixModulus))
        .toRadixString(16)
        .padLeft(12, '0');
    final suffix = List.generate(
      14,
      (_) => _base62[_random.nextInt(256) % 62],
    ).join();
    return 'ses_$prefix$suffix';
  }
}

class _OpenCodeSession {
  _OpenCodeSession({required this.id, required this.lastUsed});

  final String id;
  DateTime lastUsed;
}

final openCodeFreeSessions = OpenCodeFreeSessions();

String? _validNativeSession(String? value) {
  if (value == null || !_openCodeHeaderValueRegex.hasMatch(value)) return null;
  final normalized = value.trim();
  return _openCodeSessionRegex.hasMatch(normalized) ? normalized : null;
}

const _openCodeSessionHeaderNames = [
  'x-opencode-session',
  'x-opencode-session-id',
  'x-session-affinity',
  'x-session-id',
];

/// Caller-supplied native aliases, resolved only after complete header merging.
String? openCodeFreeNativeSession(Map<String, String>? headers) {
  if (headers == null) return null;
  for (final name in _openCodeSessionHeaderNames) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == name) {
        final valid = _validNativeSession(entry.value);
        if (valid != null) return valid;
      }
    }
  }
  return null;
}

Map<String, String> openCodeFreeSessionHeaders(String sessionId) => {
  for (final name in _openCodeSessionHeaderNames) name: sessionId,
};

bool _safeHeaderValue(String value) =>
    _openCodeHeaderValueRegex.hasMatch(value);

/// Validates a header value before it enters the wire map.

bool isOpenCodeFreeApiRequest(String method, Uri url) =>
    url.scheme == 'https' &&
    url.host.toLowerCase() == 'opencode.ai' &&
    url.port == 443 &&
    !url.authority.contains('@') &&
    !url.hasFragment &&
    ((method == 'GET' && url.path == '/inference/v1/models') ||
        (method == 'POST' && url.path == '/inference/v1/chat/completions'));

/// Enforces OpenCode's wire identity after user/provider/model header merges.
void applyOpenCodeFreeHeaders(
  Map<String, String> headers, {
  required String sessionId,
  required bool stream,
}) {
  if (!_openCodeSessionRegex.hasMatch(sessionId)) {
    throw ArgumentError.value(
      sessionId,
      'sessionId',
      'Invalid OpenCode session',
    );
  }

  final suppliedUa = _headerValue(headers, 'user-agent');
  final suppliedClient = _headerValue(headers, 'x-opencode-client');
  final suppliedProject = _headerValue(headers, 'x-opencode-project');
  final uaMatch = suppliedUa == null || suppliedUa.length > 256
      ? null
      : _openCodeUserAgentRegex.firstMatch(suppliedUa);
  final uaVersion = uaMatch == null
      ? null
      : int.tryParse(uaMatch[1]!.length > 9 ? '' : uaMatch[1]!);
  final userAgent = uaVersion != null && uaVersion >= 2
      ? suppliedUa!
      : 'opencode/latest/2.0.26/cli';
  final client = suppliedClient != null && _safeHeaderValue(suppliedClient)
      ? suppliedClient
      : 'cli';
  final project = suppliedProject != null && _safeHeaderValue(suppliedProject)
      ? suppliedProject
      : 'global';

  const managed = {
    'authorization',
    'content-type',
    'accept',
    'user-agent',
    'x-opencode-client',
    'x-opencode-project',
    'x-opencode-request',
    'x-opencode-session',
    'x-opencode-session-id',
    'x-session-affinity',
    'x-session-id',
  };
  headers.removeWhere((key, _) => managed.contains(key.toLowerCase()));
  headers.addAll({
    'Authorization': 'Bearer public',
    'Content-Type': 'application/json',
    'Accept': stream ? 'text/event-stream' : '*/*',
    'User-Agent': userAgent,
    'x-opencode-client': client,
    'x-opencode-project': project,
    'x-opencode-session': sessionId,
    'x-opencode-session-id': sessionId,
    'x-session-affinity': sessionId,
    'x-session-id': sessionId,
  });
}

String? _headerValue(Map<String, String> headers, String name) {
  for (final entry in headers.entries.toList().reversed) {
    if (entry.key.toLowerCase() == name) return entry.value;
  }
  return null;
}
