# Kelivo for Android

## 2.0.1 (build 97) — 2026-12-26

### Fixed

- **OpenCode Free:** When chat and automatic titles share the same account, Kelivo waits for the first reply to finish before requesting a title. This prevents the title request from competing with your first message. If you change the title provider while waiting, Kelivo skips that title.
- **OpenCode Free:** A free usage limit now shows the provider's explanation without the raw JSON. Kelivo does not retry a quota refusal. Provider limits still apply.
- **Nous Research:** Kelivo now lists chat models that the signed-in account's catalog identifies as free. It excludes paid, subscription-only and unpriced models, including outdated favorites. Kelivo checks saved selections and request overrides against the filtered list before sending a chat.

### After updating

Kelivo refreshes older Nous catalogs on startup for enabled accounts. If the list is empty, check your connection and refresh the models under **Settings → Providers → Nous Research**. If your old selection is unavailable, choose a free model to continue.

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
