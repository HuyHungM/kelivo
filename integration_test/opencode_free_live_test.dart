import 'package:Kelivo/core/providers/model_provider.dart';
import 'package:Kelivo/core/providers/settings_provider.dart';
import 'package:Kelivo/core/services/api/chat_api_service.dart';
import 'package:Kelivo/core/services/api/stream/stream_chunk.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final config = ProviderConfig.defaultsFor('OpenCode Free');

  testWidgets('OpenCode Free live discovery, streaming, and tool round', (
    tester,
  ) async {
    final models = await ProviderManager.listModels(
      config,
    ).timeout(const Duration(seconds: 45));
    final modelIds = models.map((model) => model.id).toList();
    expect(modelIds, contains('big-pickle'));
    debugPrint('OPENCODE_LIVE models=${modelIds.join(',')}');

    final text = await ChatApiService.generateMessage(
      config: config,
      modelId: 'big-pickle',
      conversationId: 'opencode-live-device-check',
      messages: const [
        {'role': 'user', 'content': 'Reply with exactly LIVE_OK.'},
      ],
      maxTokens: 128,
      requestTimeout: const Duration(seconds: 90),
    );
    expect(text.text, contains('LIVE_OK'));
    debugPrint('OPENCODE_LIVE stream=${text.text.trim()}');

    var toolCalls = 0;
    final chunks = await ChatApiService.sendMessageStream(
      config: config,
      modelId: 'big-pickle',
      conversationId: 'opencode-live-device-check',
      messages: const [
        {
          'role': 'user',
          'content': 'Call live_echo once with value "native", then stop.',
        },
      ],
      tools: const [
        {
          'type': 'function',
          'function': {
            'name': 'live_echo',
            'description': 'Return a connectivity probe result.',
            'parameters': {
              'type': 'object',
              'properties': {
                'value': {'type': 'string'},
              },
              'required': ['value'],
              'additionalProperties': false,
            },
          },
        },
      ],
      extraBody: const {
        'tool_choice': {
          'type': 'function',
          'function': {'name': 'live_echo'},
        },
      },
      maxTokens: 256,
      requestTimeout: const Duration(seconds: 90),
      onToolCall: (name, args, {toolCallId}) async {
        expect(name, 'live_echo');
        expect(args['value'], 'native');
        toolCalls++;
        return 'live-native-tool-ok';
      },
    ).toList();
    expect(toolCalls, 1);
    expect(chunks.whereType<ToolCallResult>(), hasLength(1));
    expect(chunks.whereType<Finish>(), hasLength(1));
    debugPrint('OPENCODE_LIVE tool_rounds=PASS chunks=${chunks.length}');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
