# Changelog

All notable changes to the `/handoff` skill. Versions follow [Semantic Versioning](https://semver.org/): major for changes that break existing `handoff.md` files, minor for new features, patch for fixes.

## [1.5.1] — 2026-12-11

### Changed
- Removed text that looks like a web address from the plugin files: "handoff.md" in the plugin and skill descriptions (".md" is also a domain ending), the plugin-prefixed command name, a repository path in the skill, and the `homepage` and `repository` fields in `plugin.json`.

## [1.5.0] — 2026-12-11

Changes to pass Anthropic's directory review. What the skill does is unchanged apart from the first item.

### Removed
- The offer to append a "Session handoff" block to a project's `CLAUDE.md`. The block is now in the top-level README for people to paste themselves; the plugin never edits that file.
- Install line, web address and the word "hook" from the plugin's README and skill files; `author.email` and `author.url` from `plugin.json`.

### Changed
- Shell commands in the skill's instructions are now described in plain words (for example "the last 20 commits" instead of the command). Claude still gathers the same information.

## [1.4.0] — 2026-12-07

### Changed
- Renamed the plugin to **Handoff before Clear** (`handoff-before-clear`): "handoff-session" was too close to another plugin's name in Anthropic's directory. In Claude Code the command is now `/handoff-before-clear:handoff`; as a plain skill it stays `/handoff`.
- Plugin folder is now `plugins/handoff-before-clear/`.

### Removed
- The `VERSION` file and the `documentationUrl`, `supportUrl` and `icon` fields from `plugin.json`. The icon stays at the default `.claude-plugin/icon.png`.

## [1.3.0] — 2026-12-07

### Changed
- Renamed the plugin from Baton to **Handoff Session** (`handoff-session`); "baton" is already used in Anthropic's directory. In Claude Code the command is now `/handoff-session:handoff`.
- Moved the plugin into `plugins/handoff-session/`, with its icon at `.claude-plugin/icon.png`, its own README and LICENSE.
- The plugin is now instructions only, to meet the directory's rules for unverified publishers. The PreCompact snapshot hook moved to `extras/precompact-handoff.sh` as an optional manual install for Claude Code.

### Removed
- `hooks/hooks.json` and the `network` field from `plugin.json`.
- The standalone shell script: the optional hook now lives as text in `docs/snapshot-hook.md`, so the repository holds no executable files.
- The grid pattern from `assets/logo.svg` and all metadata from the icon PNG.
- The `VERSION` file: the version now lives only in `plugins/handoff-session/.claude-plugin/plugin.json` and this changelog.

## [1.2.0] — 2026-12-07

### Added
- Packaged as the **Baton** plugin: `.claude-plugin/plugin.json` (with icon), `.claude-plugin/marketplace.json`, and `hooks/hooks.json`, so Claude Code and the Claude app can install it straight from this repository.
- Logo (`logo.png`, source in `assets/logo.svg`).
- README section that lists everything the plugin runs and writes.

### Changed
- The PreCompact hook now acts only in projects that already have a `handoff.md`, uses `CLAUDE_PROJECT_DIR`, and no longer needs Python.
- The skill prints `/baton:handoff` in prompts when it runs as the plugin, `/handoff` otherwise.

## [1.1.0] — 2026-12-07

### Added
- Optional PreCompact hook (`hooks/precompact-handoff.sh`): saves git state and the current next step to `handoff-history/auto/` before every compaction, keeping the newest 5. Resume, Update and Rebuild read these snapshots.
- CLAUDE.md snippet (`templates/session-rules-snippet.md`): offered on Create and Rebuild so new sessions run `/handoff resume` on their own.
- History settings: on Create and Rebuild, choose whether `handoff-history/` is committed or gitignored, and how many snapshots to keep (10, 5 or all). Stored in a new `_History:` header line; Update prunes old snapshots.
- Example handoff (`examples/handoff.md`), MIT `LICENSE`, this changelog and a `VERSION` file.
- Packaged `handoff.skill` attached to each GitHub release.

### Changed
- `SKILL.md` split into a 63-line core (menu, rules, Resume) plus `references/template.md`, `references/mining.md` and `references/write-modes.md`, loaded only for Create, Update and Rebuild.

## [1.0.0] — 2026-12-07

### Added
- One `/handoff` command with a four-option menu: Create, Resume, Update, Rebuild.
- Six-part `handoff.md` (goal, state, files, changes, failures, next step) plus Key Decisions, Evidence & Data, User Feedback, Risks & Open Questions, Quick Start and Resume Instructions.
- Conversation mining (Quick / Deep / Chunked passes), self-check, `handoff-history/` snapshots, and a close-session flow with commit and paste prompt.
