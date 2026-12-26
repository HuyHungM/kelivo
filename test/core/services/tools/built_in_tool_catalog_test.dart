import 'package:flutter_test/flutter_test.dart';

import 'package:Kelivo/core/services/memory/memory_prompts.dart';
import 'package:Kelivo/core/services/subagent/delegation.dart';
import 'package:Kelivo/core/services/tools/built_in_tool_catalog.dart';
import 'package:Kelivo/core/services/tools/tool_schema_overrides.dart';
import 'package:Kelivo/core/services/tools/view_image_tool.dart';
import 'package:Kelivo/core/models/tool_schema_override.dart';
import 'package:Kelivo/core/services/workspace/workspace_tools_service.dart';
import 'package:Kelivo/features/home/services/local_tools_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'delegate exposes all editable paths without freezing the live choices',
    () {
      final entry = BuiltInToolCatalog.entries(
        lang: MemoryPromptLang.en,
        legacyMemoryMode: false,
      ).singleWhere((e) => e.name == Delegation.name);
      final params = ToolSchemaOverrides.describeParams(
        entry.defaultDefinition,
      );
      expect(params.map((p) => p.path), [
        'tasks',
        'tasks.items.agent',
        'tasks.items.title',
        'tasks.items.model',
        'tasks.items.resume',
        'tasks.items.prompt',
        'background',
      ]);
      expect(params.every((p) => p.enumValues == null), isTrue);
      final variants = ToolSchemaOverrides.apply(
        [
          Delegation.definition(
            const ['general', 'Reviewer'],
            models: const ['Writer'],
          ),
          Delegation.definition(const ['Reviewer']),
        ],
        const {
          Delegation.name: ToolSchemaOverride(
            description: 'Delegate a review.',
            paramDescriptions: {
              'tasks.items.model': 'Model for this review.',
              'tasks.items.agent': 'Reviewer to use.',
            },
          ),
        },
      );
      Map properties(Map definition) =>
          definition['function']['parameters']['properties']['tasks']['items']['properties']
              as Map;
      expect(variants.first['function']['description'], 'Delegate a review.');
      expect(properties(variants.first)['agent']['enum'], [
        'general',
        'Reviewer',
      ]);
      expect(properties(variants.first)['model']['enum'], ['Writer']);
      expect(
        properties(variants.first)['model']['description'],
        'Model for this review.',
      );
      expect(
        properties(variants.last)['agent']['description'],
        'Reviewer to use.',
      );
      expect(properties(variants.last)['agent']['enum'], ['Reviewer']);
      expect(properties(variants.last), isNot(contains('model')));
    },
  );

  test(
    'workspace catalog includes every executable schema and accepts overrides',
    () {
      final entries =
          BuiltInToolCatalog.entries(
                lang: MemoryPromptLang.en,
                legacyMemoryMode: false,
              )
              .where(
                (entry) =>
                    entry.group == BuiltInToolGroup.workspace ||
                    entry.group == BuiltInToolGroup.images,
              )
              .toList();
      expect(entries.map((e) => e.name).toSet(), {
        ...WorkspaceToolsService.toolNames,
        LocalToolNames.generateImage,
      });
      final image = entries.singleWhere((entry) => entry.name == 'view_image');
      expect(image.group, BuiltInToolGroup.images);
      expect(ViewImageTool.supportsFiles(image.defaultDefinition), isTrue);
      expect(ViewImageTool.supportsHistory(image.defaultDefinition), isTrue);
      expect(
        entries
            .where((entry) => entry.group == BuiltInToolGroup.images)
            .map((entry) => entry.name),
        ['view_image', LocalToolNames.generateImage],
      );
      expect(
        entries.map((entry) => entry.name),
        isNot(contains('read_chat_image')),
      );
      for (final definition in WorkspaceToolsService.definitions()) {
        final name = definition['function']['name'];
        if (name == 'view_image') continue;
        expect(
          entries.singleWhere((entry) => entry.name == name).defaultDefinition,
          definition,
        );
      }
      final result = ToolSchemaOverrides.apply(
        WorkspaceToolsService.definitions(),
        {
          'read_file': const ToolSchemaOverride(
            description: 'Custom file reader',
          ),
        },
      );
      final read = result.singleWhere(
        (d) => d['function']['name'] == 'read_file',
      );
      expect(read['function']['description'], 'Custom file reader');
      expect(read['function']['parameters']['required'], ['path']);
    },
  );
  test('retired iOS capabilities never enter the editable catalog', () {
    final names = BuiltInToolCatalog.entries(
      lang: MemoryPromptLang.en,
      legacyMemoryMode: false,
    ).map((e) => e.name);

    for (final name in [
      LocalToolNames.weather,
      LocalToolNames.healthSummary,
      LocalToolNames.remindersQuery,
      LocalToolNames.remindersCreate,
      LocalToolNames.remindersComplete,
    ]) {
      expect(names, isNot(contains(name)));
    }
  });
}
