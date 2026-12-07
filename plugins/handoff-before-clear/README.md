# Handoff before Clear

Handoff before Clear gives Claude one command, `/handoff`, that keeps a single file, `handoff.md`, in your project folder. Every new session picks up exactly where the last one stopped, and never retries an approach that already failed.

Long conversations get worse as they grow, and `/compact` carries old dead ends forward inside its summary. Handoff before Clear writes down what matters instead: the goal, current state, files involved, what changed, what failed and why, and the next step. You then clear the chat and start fresh from that file.

## Install

In Claude Code, run `/plugin install handoff-before-clear --marketplace thimiraonline/claude-handoff-skill`. In the Claude app, add it from the directory or from the Plugins section.

## How to use it

Run the command (in Claude Code it is `/handoff-before-clear:handoff`). Claude asks what you want to do and recommends one option:

| Option | Use it when | What happens |
| --- | --- | --- |
| Create | First long session, no handoff yet | Claude writes the full handoff.md and shows it to you |
| Resume | First message of a fresh session | Claude reads handoff.md, checks your files, gives a five-line recap and waits for your go-ahead |
| Update | End of any later session | Claude saves the old file to handoff-history/, merges this session's work, and never deletes a recorded dead end |
| Rebuild | The chat was cleared without a handoff | Claude rebuilds handoff.md from your project files and git history, then asks up to four short questions |

You can skip the menu by naming the mode, for example `/handoff update`.

## What it reads and writes

Handoff before Clear is instructions only. It contains no scripts, hooks or servers, and it sends nothing over the network.

- It reads your project files and git state (branch, log, status, diff).
- It writes `handoff.md` and `handoff-history/` in your project folder.
- Only if you say yes, it appends a short "Session handoff" block to your project's `CLAUDE.md` and a line to `.gitignore`.
- When you choose to close a session, it commits only this session's files, and only after you confirm.

## License

MIT. Source, changelog and an example handoff: https://github.com/thimiraonline/claude-handoff-skill
