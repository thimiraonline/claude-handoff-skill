# Handoff before Clear

Handoff before Clear gives Claude one command, `/handoff`, that keeps a single file, `handoff.md`, in your project folder. Every new session picks up exactly where the last one stopped, and never retries an approach that already failed.

Long conversations get worse as they grow, and `/compact` carries old dead ends forward inside its summary. Handoff before Clear writes down what matters instead: the goal, current state, files involved, what changed, what failed and why, and the next step. You then clear the chat and start fresh from that file.

## How to use it

Run the handoff command (in Claude Code it carries the plugin name as a prefix). Claude asks what you want to do and recommends one option:

| Option | Use it when | What happens |
| --- | --- | --- |
| Create | First long session, no handoff yet | Claude writes the full handoff.md and shows it to you |
| Resume | First message of a fresh session | Claude reads handoff.md, checks your files, gives a five-line recap and waits for your go-ahead |
| Update | End of any later session | Claude saves the old file to handoff-history/, merges this session's work, and never deletes a recorded dead end |
| Rebuild | The chat was cleared without a handoff | Claude rebuilds handoff.md from your project files and git history, then asks up to four short questions |

You can skip the menu by naming the mode, for example `/handoff update`.

## What it reads and writes

Handoff before Clear contains only instructions for Claude, and it sends nothing over the network.

- It reads your project files, your commit history and your uncommitted changes.
- It writes `handoff.md` and the `handoff-history/` folder in your project.
- If you choose to keep `handoff-history/` out of version control, it adds that folder to your repository's ignore list.
- When you choose to close a session, it commits only this session's files, and only after you confirm.

## License

MIT. The source, changelog and an example handoff are in the plugin's GitHub repository.
