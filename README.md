<p align="center"><img src="plugins/handoff-session/.claude-plugin/icon.png" alt="Handoff Session logo" width="128" height="128"></p>

# Handoff Session: session handoffs for Claude

Handoff Session gives you one command, `/handoff`, that keeps a single file, `handoff.md`, in your project folder. Every new Claude session picks up exactly where the last one stopped, and never retries an approach that already failed.

## Why

- **Long sessions get worse.** As a conversation grows, answer quality drops.
- **`/compact` alone is not enough.** It shortens the chat, but dead ends ride along inside the summary, so the same bug comes back.
- **The fix:** write down the goal, current state, files, changes, failures and next step in `handoff.md`, run `/clear`, and start fresh from that file.

## Install

**As a plugin in Claude Code (recommended)**

```bash
claude plugin marketplace add thimiraonline/claude-handoff-skill
claude plugin install handoff-session@thimiraonline
```

Or, inside a session: `/plugin marketplace add thimiraonline/claude-handoff-skill`, then `/plugin install handoff-session@thimiraonline`. Start a new session and type `/handoff-session:handoff` (plugin skills carry the plugin name as a prefix).

**In the Claude app (claude.ai, Claude Desktop, Cowork)**

In the Plugins section, add a marketplace from a GitHub repository and enter `thimiraonline/claude-handoff-skill`, then add **Handoff Session**. Organization owners can sync the same repository for everyone from Organization settings › Plugins & skills.

**As a plain skill (no plugin)**

Copy the folder `plugins/handoff-session/skills/handoff` into `~/.claude/skills/`. The command is then `/handoff`.

**See what you get:** [`examples/handoff.md`](examples/handoff.md) is a filled-in session-3 handoff for a fictional project.

## What the plugin does

The plugin is instructions only: no scripts, hooks or servers, and nothing is sent over the network.

- It reads your project files and git state, and writes `handoff.md` and `handoff-history/`.
- Only if you say yes, it appends a short block to `CLAUDE.md` and a line to `.gitignore`.
- On "Close session", it commits this session's files only after you confirm.

## Optional: snapshot hook for Claude Code

[`extras/precompact-handoff.sh`](extras/precompact-handoff.sh) is a small shell script you can install yourself. It is not part of the plugin. Just before Claude Code compacts a conversation, it writes one Markdown file to `handoff-history/auto/` with the branch, the last 15 commits, `git status -s`, `git diff --stat` and the next step from `handoff.md`, and keeps the newest 5. It does nothing in a project without a `handoff.md`, sends nothing over the network, and never blocks compaction. Resume, Update and Rebuild read these snapshots when they exist.

To install it, save the script to `~/.claude/hooks/precompact-handoff.sh`, make it executable, and add this to `~/.claude/settings.json` (merge it into an existing `"hooks"` block if you have one):

```json
{
  "hooks": {
    "PreCompact": [
      {
        "matcher": "",
        "hooks": [
          { "type": "command", "command": "~/.claude/hooks/precompact-handoff.sh" }
        ]
      }
    ]
  }
}
```

### Optional: let every session resume on its own

On Create and Rebuild, the skill offers to append a short `## Session handoff` block to the project's `CLAUDE.md` (see `skills/handoff/templates/claude-md-snippet.md`). With it, a new session resumes by itself, and Claude reminds you to update the handoff before you clear.

## Files

```
.claude-plugin/marketplace.json   lets Claude install the plugin from this repo
plugins/handoff-session/          the plugin (this folder is what the directory lists)
├── .claude-plugin/
│   ├── plugin.json               name, version, icon
│   └── icon.png                  plugin icon
├── README.md  LICENSE
└── skills/handoff/
    ├── SKILL.md                  menu, rules, Resume mode
    ├── references/
    │   ├── template.md           handoff.md structure
    │   ├── mining.md             gathering state + conversation mining
    │   └── write-modes.md        Create / Update / Rebuild, self-check, history, close
    └── templates/
        └── claude-md-snippet.md  lines for a project's CLAUDE.md
extras/precompact-handoff.sh      optional snapshot hook (installed by hand)
assets/logo.svg                   logo source
examples/handoff.md               sample filled handoff
README.md  CHANGELOG.md  LICENSE  VERSION
```

Resume loads only `SKILL.md`; the reference files load only for Create, Update and Rebuild.

## Usage

Type `/handoff-session:handoff` (plugin) or `/handoff` (plain skill). The examples below use `/handoff`. Claude shows a single-choice question with four options and marks one **(Recommended)** based on whether `handoff.md` exists and whether this session has done any work.

| Option | Use it when | What you do |
| --- | --- | --- |
| **Create** | First long session, no handoff yet | Check section 05, then `/clear` |
| **Resume** | First message after `/clear` or in a new session | Read the 5-line recap, say "go" |
| **Update** | End of any later session, before `/clear` | Check the diff summary |
| **Rebuild** | Chat was cleared without a handoff | Answer up to 4 short questions |

To skip the question, type the mode: `/handoff create`, `/handoff resume`, `/handoff update`, `/handoff rebuild`.

### The loop

```
/handoff create  (or /handoff rebuild)
        │
        ▼
     /clear ──► /handoff resume ──► build the project
        ▲                                   │
        └──────── /handoff update ◄─────────┘
                 (repeat every session)
```

## What's inside handoff.md

| Section | What it holds | Rule |
| --- | --- | --- |
| Header | Date, session number, status, branch/commit | Updated every time |
| Since Last Handoff | Old plan vs what actually happened | Update only |
| Stale References | Names in the old handoff no longer in the code | Only when found |
| 01 The Goal | End goal, definition of done, constraints | Changes only if the goal does |
| 02 Current State | What works, what's broken (exact error + command) | Replaced each time |
| 03 Files Involved | Every relevant file, its role and status | Refreshed each time |
| 04 What Changed | Per-session log, temporary hacks to clean up | Old sessions summarised |
| 05 What Failed + Why | Every dead end, with result and reason | **Never deleted** |
| Key Decisions | Choices made and alternatives rejected | Never deleted |
| Evidence & Data | Real numbers, test counts, tables | Numbers, not adjectives |
| User Feedback | Your corrections and preferences | Added to each time |
| 06 Next Step | The single next action, then 2–5 more | Rewritten each time |
| Risks & Open Questions | Blockers and questions for you | Rewritten each time |
| Quick Start | Files to read, verify command, next action | Rewritten each time |
| Resume Instructions | How the next session should start | Never changes |

After every write, Claude counts the lines and runs a self-check (specific files named, real numbers, a concrete first step) before showing you the file.

## Closing a session

After Create, Update or Rebuild, Claude asks **"Close this session?"**

- **Yes:** commits only this session's files plus `handoff.md` and `handoff-history/`, then prints a paste prompt for the next session.
- **Close without commit:** same, without the commit.
- **No:** keep working; run `/handoff update` before you clear.

Every Update first saves the previous file in `handoff-history/`, so nothing is lost.

## History settings

On Create and Rebuild, the skill asks two questions once and records the answers in the handoff header (`_History: keep 10 snapshots · committed_`):

- **Commit `handoff-history/` to git, or keep it out** (adds it to `.gitignore`). `handoff.md` itself is always committed.
- **How many old snapshots to keep:** 10 (default), 5 or all. Update deletes the oldest beyond that. Auto snapshots from the hook are capped at 5.

## Best practices

- Hand off while the session is still working well, not after it starts going in circles.
- Update after every meaningful chunk of work, not only before `/clear`.
- Always read section 05 before clearing.
- Correct mistakes before `/clear`; afterwards the context is gone.
- Commit `handoff.md` so its history travels with the code.

## Version

Current version: **1.3.0** (see [`VERSION`](VERSION) and [`CHANGELOG.md`](CHANGELOG.md)). The plugin version lives in `plugins/handoff-session/.claude-plugin/plugin.json`; raise it with every release so installed copies update.

## License

[MIT](LICENSE) © 2026 Thimira Madhusanka Thenuwara.

## Credits

Built on the six-part handoff idea (goal, state, files, changes, failures, next step). Deep mining, evidence capture, self-validation and the close-session flow are adapted from [REMvisual/claude-handoff](https://github.com/REMvisual/claude-handoff) (MIT).
