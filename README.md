# /handoff: a Claude skill for session handoffs

`/handoff` keeps one file, `handoff.md`, in your project folder. Every new Claude session picks up exactly where the last one stopped, and never retries an approach that already failed.

## Why

- **Long sessions get worse.** As a conversation grows, answer quality drops.
- **`/compact` alone is not enough.** It shortens the chat, but dead ends ride along inside the summary, so the same bug comes back.
- **The fix:** write down the goal, current state, files, changes, failures and next step in `handoff.md`, run `/clear`, and start fresh from that file.

## Install

**Claude Code**

```bash
git clone https://github.com/thimiraonline/claude-handoff-skill.git
mkdir -p ~/.claude/skills
cp -r claude-handoff-skill/skills/handoff ~/.claude/skills/
```

Restart Claude Code, then type `/handoff`.

**Claude app (claude.ai)**

Download `handoff.skill` from the [latest release](https://github.com/thimiraonline/claude-handoff-skill/releases/latest) and upload it as a skill in Settings, if your plan and organization allow custom skills. The hook below is Claude Code only.

**See what you get:** [`examples/handoff.md`](examples/handoff.md) is a filled-in session-3 handoff for a fictional project.

### Optional: auto snapshot before every compaction (Claude Code)

`skills/handoff/hooks/precompact-handoff.sh` runs just before Claude Code compacts the chat, whether you ran `/compact` or it happened automatically. It saves branch, recent commits, uncommitted changes and the current next step to `handoff-history/auto/`, and keeps the newest 5. It only acts in a git repo or a folder with `handoff.md`, and it never blocks compaction.

```bash
chmod +x ~/.claude/skills/handoff/hooks/precompact-handoff.sh
```

Then add this to `~/.claude/settings.json` (merge it into an existing `"hooks"` block if you have one):

```json
{
  "hooks": {
    "PreCompact": [
      {
        "matcher": "",
        "hooks": [
          { "type": "command", "command": "~/.claude/skills/handoff/hooks/precompact-handoff.sh" }
        ]
      }
    ]
  }
}
```

Resume, Update and Rebuild all read these snapshots, so work done after the last handoff is no longer lost.

### Optional: let every session resume on its own

On Create and Rebuild, the skill offers to append a short `## Session handoff` block to the project's `CLAUDE.md` (see `skills/handoff/templates/claude-md-snippet.md`). With it, a new session runs `/handoff resume` by itself, and Claude reminds you to run `/handoff update` before you clear.

## Files

```
README.md  CHANGELOG.md  LICENSE  VERSION
examples/handoff.md               sample filled handoff
skills/handoff/
├── SKILL.md                      menu, rules, Resume mode
├── references/
│   ├── template.md               handoff.md structure
│   ├── mining.md                 gathering state + conversation mining
│   └── write-modes.md            Create / Update / Rebuild, self-check, history, close
├── templates/
│   └── claude-md-snippet.md      lines for a project's CLAUDE.md
└── hooks/
    └── precompact-handoff.sh     optional PreCompact snapshot hook
```

Resume loads only `SKILL.md`; the reference files load only for Create, Update and Rebuild.

## Usage

Type `/handoff`. Claude shows a single-choice question with four options and marks one **(Recommended)** based on whether `handoff.md` exists and whether this session has done any work.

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

Current version: **1.1.0** (see [`VERSION`](VERSION) and [`CHANGELOG.md`](CHANGELOG.md)). Each release on GitHub carries a ready-to-upload `handoff.skill`.

## License

[MIT](LICENSE) © 2026 Thimira Madhusanka Thenuwara.

## Credits

Built on the six-part handoff idea (goal, state, files, changes, failures, next step). Deep mining, evidence capture, self-validation and the close-session flow are adapted from [REMvisual/claude-handoff](https://github.com/REMvisual/claude-handoff) (MIT).
