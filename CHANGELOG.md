# Kelivo for Android

## 2.0.0 (build 96) — 2026-12-26

### Before upgrading

Back up your chats and save your provider settings and API keys securely before opening this version. On startup, Kelivo removes 27 retired built-in presets, including OpenAI, Gemini, Claude, Grok and DeepSeek. This clears their saved credentials, pinned models and model selections. You can add these services as custom providers. Existing custom providers keep their settings.

This fork uses the package name `com.psyche.kelivo`. Android requires a compatible signing certificate for an in-place update. If installation fails because the signatures differ, verify your backup before uninstalling anything. Uninstalling can erase local data.

### Added

- OpenCode Free, OpenCode Zen with an API key, and Nous Research with device sign-in. OpenRouter remains available.
- Vietnamese translations for the app and Android shortcuts.

### Changed

- This fork now supports Android only. The embedded Ubuntu workspace, terminal and MCP tools remain available.
- The chat composer groups attachment and secondary actions. Workspace directory listings limit memory use and stop scanning when cancelled.
- Usage statistics reuse per-purpose totals when ranking conversations by cost.

### Fixed

- The file browser follows links within the workspace and authorized mounts while blocking links that escape those locations.
