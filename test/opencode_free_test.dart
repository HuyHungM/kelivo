import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:Kelivo/core/models/image_context.dart';
import 'package:Kelivo/core/models/request_budget.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/api/opencode_free.dart';
import 'package:Kelivo/core/services/api/provider_request_headers.dart';
import 'package:Kelivo/core/services/api/request_image_context.dart';
import 'package:Kelivo/core/services/api/request_tool_declarations.dart';
import 'package:flutter_test/flutter_test.dart';

ProviderConfig _config() => ProviderConfig.defaultsFor('OpenCode Free');

const _readDescription =
    'Read the contents of a file or directory. Supports text files, images, and PDFs. Images and PDFs are presented directly to the model. Each text line is prefixed by its 1-based line number as <line>: <content>. The prefix is for reference and is not part of the file content. Directory entries are returned one per line. Use offset and limit to read large files or directories in sections. Prefer one larger read over many small slices, and use grep to find specific content in large files.';
const _shellDescription =
    'Execute a shell command and return its output. Commands run on Linux using bash. Quote file paths containing spaces or special characters. Prefer dedicated tools over shell commands when possible. When output is large, the full result is saved to a file and a truncated preview is returned. Rely on automatic truncation unless filtering the output is more useful. Commands accept an optional timeout, background commands have no timeout by default. Background commands return immediately, and you will be notified when they complete.';
const _readParameters = {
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
};
const _shellParameters = {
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
};

Map<String, dynamic> _tool(
  String name, {
  String description = 'Caller tool',
  Map<String, dynamic>? parameters,
}) => {
  'type': 'function',
  'function': {
    'name': name,
    'description': description,
    'parameters':
        parameters ??
        const {'type': 'object', 'properties': <String, dynamic>{}},
  },
};

List<String> _toolNames(OpenCodeFreeBody result) => [
  for (final tool in result.body['tools'] as List)
    ((tool as Map)['function'] as Map)['name'] as String,
];

Map _function(OpenCodeFreeBody result, String name) {
  final tool =
      (result.body['tools'] as List).firstWhere(
            (tool) => ((tool as Map)['function'] as Map)['name'] == name,
          )
          as Map;
  return tool['function'] as Map;
}

void main() {
  test('OpenCode Free defaults and classification', () {
    final config = _config();
    expect(config.providerType, ProviderKind.openai);
    expect(config.baseUrl, 'https://opencode.ai/inference/v1');
    expect(config.chatPath, '/chat/completions');
    expect(config.useResponseApi, isFalse);
    expect(config.apiKey, 'public');
    expect(config.enabled, isTrue);
    expect(isOpenCodeFreeProvider(config), isTrue);
    expect(ProviderConfig.classify('OpenCode Free'), ProviderKind.openai);
  });

  test('headers carry static fingerprint and canonical session', () {
    final config = _config();
    expect(providerDefaultHeaders(config), {
      'User-Agent': 'opencode/latest/2.0.26/cli',
      'x-opencode-client': 'cli',
      'x-opencode-project': 'global',
    });
    final headers = providerSessionHeaders(config, conversationId: 'c1')!;
    final session = headers['x-opencode-session']!;
    expect(session, matches(r'^ses_[0-9a-f]{12}[0-9A-Za-z]{14}$'));
    expect(headers['x-opencode-session-id'], session);
    expect(headers['x-session-affinity'], session);
    expect(headers['x-session-id'], session);
    expect(
      providerSessionHeaders(
        config,
        conversationId: 'c1',
      )!['x-opencode-session'],
      session,
    );
    expect(
      providerSessionHeaders(
        config,
        conversationId: 'c2',
      )!['x-opencode-session'],
      isNot(session),
    );
    final anonymousSession = providerSessionHeaders(
      config,
    )!['x-opencode-session'];
    expect(
      providerSessionHeaders(config)!['x-opencode-session'],
      anonymousSession,
    );
    openCodeFreeSessions.forget(session);
    expect(
      providerSessionHeaders(
        config,
        conversationId: 'c1',
      )!['x-opencode-session'],
      isNot(session),
    );
  });

  test('shapes without caller mutation and appends exact reference tools', () {
    final original = <String, dynamic>{
      'reasoning_effort': 'auto',
      'stream': false,
      'custom': {'preserved': true},
      'messages': [
        {'role': 'system', 'content': 'You are helpful.'},
        {'role': 'user', 'content': 'hi'},
      ],
      'tools': [
        _tool(
          'run_terminal_cmd',
          parameters: const {
            'type': 'object',
            'properties': {
              'cmd': {'type': 'string'},
            },
            'required': ['cmd'],
          },
        ),
        _tool('Read'),
      ],
    };
    final originalJson = jsonEncode(original);

    final result = prepareOpenCodeFreeBody(original);

    expect(jsonEncode(original), originalJson);
    expect(result.body['stream'], isTrue);
    expect(result.body.containsKey('reasoning_effort'), isFalse);
    expect(result.body['custom'], original['custom']);
    expect(result.toolAliases['run_command'], 'run_terminal_cmd');
    expect(result.placeholderTools, {'read', 'shell'});
    expect(_toolNames(result), ['run_command', 'Read', 'read', 'shell']);
    expect(_function(result, 'read')['description'], _readDescription);
    expect(_function(result, 'read')['parameters'], _readParameters);
    expect(_function(result, 'shell')['description'], _shellDescription);
    expect(_function(result, 'shell')['parameters'], _shellParameters);
    final messages = result.body['messages'] as List;
    expect(messages, hasLength(2));
    final system = (messages.first as Map)['content'] as String;
    expect(
      system,
      startsWith(
        'You are helpful.\n\nDo not call the `read` or `shell` tools; they are placeholders that do nothing. Use the other tools you have been given instead.',
      ),
    );
    expect(system, contains('<env>'));
    expect(system, contains('Working directory: ${Directory.current.path}'));
    final referencePlatform = switch (Platform.operatingSystem) {
      'windows' => 'win32',
      'macos' => 'darwin',
      final name => name,
    };
    expect(system, contains('Platform: $referencePlatform'));
    expect(system, contains(Directory.systemTemp.path));
    expect((messages.last as Map)['content'], 'hi');
  });

  test('environment marker uses reference Node platform labels', () {
    expect(openCodeFreePlatformLabel('windows'), 'win32');
    expect(openCodeFreePlatformLabel('macos'), 'darwin');
    expect(openCodeFreePlatformLabel('linux'), 'linux');
  });

  test('normalizes a compatible collision in place as a real caller tool', () {
    final result = prepareOpenCodeFreeBody({
      'messages': [
        {'role': 'system', 'content': 'Be brief.'},
      ],
      'tools': [
        _tool(
          'read',
          description: 'My reader',
          parameters: const {
            'type': 'object',
            'properties': {
              'path': {'type': 'string'},
            },
            'required': ['path'],
          },
        ),
      ],
    });

    expect(_toolNames(result), ['read', 'shell']);
    expect(result.toolAliases, isEmpty);
    expect(result.placeholderTools, {'shell'});
    expect(_function(result, 'read')['description'], _readDescription);
    expect(_function(result, 'read')['parameters'], _readParameters);
    final system = (result.body['messages'] as List).first['content'] as String;
    expect(
      system,
      contains(
        'Do not call the `shell` tool; it is a placeholder that does nothing.',
      ),
    );
    expect(system, isNot(contains('Do not call the `read`')));
  });

  test('aliases an incompatible collision and reserves caller alias names', () {
    final result = prepareOpenCodeFreeBody({
      'messages': const [],
      'tools': [
        _tool(
          'read',
          parameters: const {
            'type': 'object',
            'properties': {
              'path': {'type': 'string'},
              'encoding': {'type': 'string'},
            },
            'required': ['path'],
          },
        ),
        _tool('read_client'),
        _tool('run_terminal_cmd'),
        _tool('run_command'),
      ],
    });

    expect(result.toolAliases, {
      'read_client2': 'read',
      'run_command2': 'run_terminal_cmd',
    });
    expect(_toolNames(result), [
      'read_client2',
      'read_client',
      'run_command2',
      'run_command',
      'read',
      'shell',
    ]);
    expect(result.placeholderTools, {'read', 'shell'});
  });

  test('aliases every case-insensitive terminal substring', () {
    final result = prepareOpenCodeFreeBody({
      'messages': const [],
      'tools': [
        _tool('Terminal'),
        _tool('my_terminal_thing'),
        _tool('terminals'),
      ],
    });

    expect(result.toolAliases, {
      'run_command': 'Terminal',
      'run_command2': 'my_terminal_thing',
      'run_command3': 'terminals',
    });
    expect(
      _toolNames(
        result,
      ).where((name) => name.toLowerCase().contains('terminal')),
      isEmpty,
    );
  });

  test(
    'retargets explicit choices and prior calls without mutating history',
    () {
      final original = <String, dynamic>{
        'tool_choice': {
          'type': 'function',
          'function': {'name': 'read'},
        },
        'messages': [
          {
            'role': 'assistant',
            'content': '',
            'tool_calls': [
              {
                'id': 'read-call',
                'type': 'function',
                'function': {'name': 'read', 'arguments': '{}'},
              },
              {
                'id': 'terminal-call',
                'type': 'function',
                'function': {'name': 'run_terminal_cmd', 'arguments': '{}'},
              },
            ],
          },
          {'role': 'tool', 'tool_call_id': 'read-call', 'content': 'ok'},
        ],
        'tools': [
          _tool(
            'read',
            parameters: const {
              'type': 'object',
              'properties': {
                'file_path': {'type': 'string'},
              },
              'required': ['file_path'],
            },
          ),
          _tool('run_terminal_cmd'),
        ],
      };
      final originalJson = jsonEncode(original);

      final result = prepareOpenCodeFreeBody(original);

      expect(jsonEncode(original), originalJson);
      expect(result.toolAliases, {
        'read_client': 'read',
        'run_command': 'run_terminal_cmd',
      });
      expect(result.body['tool_choice']['function']['name'], 'read_client');
      final assistant = (result.body['messages'] as List).firstWhere(
        (message) => message['role'] == 'assistant',
      );
      expect(
        (assistant['tool_calls'] as List).map(
          (call) => call['function']['name'],
        ),
        ['read_client', 'run_command'],
      );

      final flatChoice = prepareOpenCodeFreeBody({
        'tool_choice': {'type': 'function', 'name': 'shell'},
        'messages': const [],
        'tools': [
          _tool(
            'shell',
            parameters: const {
              'type': 'object',
              'properties': {
                'cmd': {'type': 'string'},
              },
              'required': ['cmd'],
            },
          ),
        ],
      });
      expect(flatChoice.body['tool_choice']['name'], 'shell_client');
    },
  );

  test('preserves system blocks and does not accumulate notes on rebuild', () {
    final original = <String, dynamic>{
      'messages': [
        {
          'role': 'system',
          'content': [
            {'type': 'text', 'text': 'First prompt.'},
            {
              'type': 'text',
              'text': 'Second prompt.',
              'cache_control': {'type': 'ephemeral'},
            },
            {
              'type': 'image_url',
              'image_url': {'url': 'https://example.test/image.png'},
            },
          ],
        },
        {'role': 'user', 'content': 'hi'},
      ],
    };
    final originalJson = jsonEncode(original);

    final first = prepareOpenCodeFreeBody(original);
    final content = (first.body['messages'] as List).first['content'] as List;
    expect(content[0]['text'], 'First prompt.');
    expect(content[1]['text'], startsWith('Second prompt.\n\nDo not call'));
    expect(content[1]['text'], contains('<env>'));
    expect(content[1]['cache_control'], {'type': 'ephemeral'});
    expect(content[2], original['messages'][0]['content'][2]);
    expect(jsonEncode(original), originalJson);

    final second = prepareOpenCodeFreeBody(first.body);
    expect(jsonEncode(second.body), jsonEncode(first.body));
    expect(second.placeholderTools, isEmpty);
    expect('<env>'.allMatches(content[1]['text'] as String), hasLength(1));
    expect(
      'placeholders that do nothing'.allMatches(content[1]['text'] as String),
      hasLength(1),
    );
  });

  test('adds one system message when absent and keeps existing tools real', () {
    final seeded = prepareOpenCodeFreeBody({'messages': const []});
    final result = prepareOpenCodeFreeBody({
      'messages': [
        {'role': 'user', 'content': 'hi'},
      ],
      'tools': seeded.body['tools'],
    });

    expect(result.placeholderTools, isEmpty);
    expect(result.toolAliases, isEmpty);
    final messages = result.body['messages'] as List;
    expect(messages.first['role'], 'system');
    expect(messages.first['content'], contains('<env>'));
    expect(messages.first['content'], isNot(contains('placeholder')));
    expect(messages.last['content'], 'hi');
  });

  test('preserves tool permission and non-automatic reasoning choices', () {
    final result = prepareOpenCodeFreeBody({
      'tool_choice': 'none',
      'reasoning_effort': 'high',
      'messages': const [],
    });

    expect(result.body['tool_choice'], 'none');
    expect(result.body['reasoning_effort'], 'high');
    expect(result.body['stream'], isTrue);
    expect(result.placeholderTools, {'read', 'shell'});
  });

  test(
    'encoder records original declarations before adding placeholders',
    () async {
      final declarations = RequestToolDeclarations();
      final context = RequestImageContext(
        settings: const ImageContextSettings(),
        images: const [],
      );
      final original = <String, dynamic>{
        'messages': [
          {'role': 'user', 'content': 'hi'},
        ],
        'tools': [_tool('run_terminal_cmd')],
      };
      final originalJson = jsonEncode(original);

      final encoded = await context.runFuture(
        () => runZoned(
          () => encodeOpenCodeFreeBody(original),
          zoneValues: {RequestToolDeclarations: declarations},
        ),
      );

      expect(jsonEncode(original), originalJson);
      expect(jsonDecode(utf8.decode(encoded.bytes)), encoded.policy.body);
      expect(encoded.policy.body['stream'], isTrue);
      expect(encoded.policy.toolAliases, {'run_command': 'run_terminal_cmd'});
      expect(
        declarations.advertisedName('run_terminal_cmd'),
        'run_terminal_cmd',
      );
      expect(declarations.advertisedName('run_command'), isNull);
      expect(declarations.advertisedName('read'), isNull);
      expect(declarations.advertisedName('shell'), isNull);
    },
  );

  test(
    'encoder preserves none permissions for caller and placeholder tools',
    () async {
      final declarations = RequestToolDeclarations();
      final context = RequestImageContext(
        settings: const ImageContextSettings(),
        images: const [],
      );
      final encoded = await context.runFuture(
        () => runZoned(
          () => encodeOpenCodeFreeBody({
            'tool_choice': 'none',
            'messages': const [],
            'tools': [_tool('client_tool')],
          }),
          zoneValues: {RequestToolDeclarations: declarations},
        ),
      );

      expect(encoded.policy.body['tool_choice'], 'none');
      expect(encoded.policy.placeholderTools, {'read', 'shell'});
      expect(declarations.advertisedName('client_tool'), isNull);
      expect(declarations.advertisedName('read'), isNull);
      expect(declarations.advertisedName('shell'), isNull);
    },
  );

  test(
    'encoder validates the final injected bytes against the budget',
    () async {
      final original = <String, dynamic>{
        'messages': [
          {'role': 'user', 'content': 'hi'},
        ],
      };
      final originalBytes = utf8.encode(jsonEncode(original)).length;
      final finalBytes = utf8
          .encode(jsonEncode(prepareOpenCodeFreeBody(original).body))
          .length;
      final context = RequestImageContext(
        settings: const ImageContextSettings(),
        images: const [],
        budget: RequestBudget(bodyBytes: originalBytes),
      );

      await expectLater(
        context.runFuture(() => encodeOpenCodeFreeBody(original)),
        throwsA(
          isA<ImageContextBudgetException>()
              .having(
                (error) => error.kind,
                'kind',
                ImageContextBudgetKind.requestBody,
              )
              .having((error) => error.actual, 'actual', finalBytes)
              .having((error) => error.limit, 'limit', originalBytes),
        ),
      );
    },
  );
}
