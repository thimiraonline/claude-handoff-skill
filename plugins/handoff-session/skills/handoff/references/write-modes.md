# Create, Update and Rebuild

Before starting, you have read `template.md` and `mining.md` from this folder.

## Mode: Create

1. Gather state, then mine the conversation (`mining.md`).
2. Ask the **setup questions** (below) in one AskUserQuestion call.
3. Write every section of `template.md` in ONE write, complete on the first go (not a rough draft). Session = 1.
4. Apply the history choice (below), offer the CLAUDE.md snippet (below), then run **Self-check** and **Close**.

## Mode: Update

An update, not a rewrite: knowledge from earlier sessions must survive.

1. Gather state (this reads the existing handoff in full), then mine the conversation.
2. Save a snapshot first: copy the current file to `handoff-history/handoff_session<n>.md` (create the folder). Then run **History cleanup**.
3. Grep the code for each file path and key identifier named in the old handoff; list missing ones under Stale References.
4. Update by section:
   - **Header**: new date/time, session number + 1, status, branch/commit. Keep the `_History:` line.
   - **Since Last Handoff**: compare the old 06 with what actually happened.
   - **01**: change only if goal, done criteria or constraints really changed; note `(updated <date>: <reason>)`.
   - **02**: replace with the current verified state; delete stale lines.
   - **03**: add new files, drop irrelevant ones, refresh status tags.
   - **04**: add a `Session <n>` block; collapse older sessions to 3–5 line summaries; refresh the hacks list.
   - **05**: NEVER delete; only add, with session numbers. If an old dead end proves wrong, keep it and mark `REOPENED (session <n>): <reason>`.
   - **KEY DECISIONS / EVIDENCE / USER FEEDBACK**: add new items; keep old ones unless superseded (mark `SUPERSEDED (session <n>)`).
   - **06, RISKS & OPEN QUESTIONS, QUICK START**: rewrite for now; move finished steps into 04.
   - **RESUME INSTRUCTIONS**: keep as is.
5. Run **Self-check**, then report a short diff summary (changes to 02 and 06, new 05 entries, stale references, mismatches between the old file and the code, uncertainties), then **Close**.

## Mode: Rebuild

For a project with no handoff.md and no usable chat history.

1. Gather state, then go deeper: read README/docs/plans, the main entry points and config, the full `git log` (commit messages often record what was tried and reverted), TODO/FIXME comments, every snapshot in `handoff-history/auto/` (oldest to newest: they show how the work moved between compactions), and test results (run the test command if one exists and is safe).
2. Fill every section you can, marking inferred items `UNVERIFIED`. Session = 1. Put this line under the header: `_Rebuilt from project files on <date>; no conversation history was available._`
3. Ask the user up to 4 short questions for what files can't show (AskUserQuestion where a choice fits, otherwise plain text): the goal and definition of done; approaches that already failed; decisions or constraints they set; what they want done next. Add the **setup questions** to the same call if there's room, otherwise ask them next.
4. Fold their answers in, apply the history choice, offer the CLAUDE.md snippet, then run **Self-check** and **Close**.

## Setup questions (Create and Rebuild only)

Ask in one AskUserQuestion call, single-select each:

1. "Should handoff-history/ be committed to git?" — **Commit it (Recommended)**: snapshots travel with the code · **Keep it out of git**: adds `handoff-history/` to `.gitignore`. Skip this question if there is no git.
2. "How many old handoff snapshots should be kept?" — **10 (Recommended)** · **5** · **All**.

Record the answers in the header line `_History: keep <N | all> snapshots · <committed | gitignored>_`. If the user skips, use the recommended defaults. Update mode reads this line and never asks again.

## History choice

- **gitignored**: append `handoff-history/` to `.gitignore` (create it if missing) unless already listed. `handoff.md` itself stays committed.
- **committed**: make sure `.gitignore` does not exclude `handoff-history/`.

## History cleanup (Update, after saving the snapshot)

1. Read N from the `_History:` line (default 10 if missing).
2. List `handoff-history/handoff_session*.md` sorted by session number. If there are more than N, delete the oldest ones until N remain. If deletion is refused, move them into `handoff-history/_to_delete/` and tell the user.
3. Do the same for `handoff-history/auto/` with a fixed limit of 5 (newest kept). The hook also prunes these itself.
4. Never touch `handoff.md` or any file outside `handoff-history/`. Mention what was removed in the diff summary.

## CLAUDE.md snippet (Create and Rebuild only)

Read `../templates/session-rules-snippet.md`. If the project's `CLAUDE.md` does not already contain the line `## Session handoff`, ask: "Add the handoff rules to this project's CLAUDE.md, so every new session reads handoff.md on its own?" (**Yes (Recommended)** / **No**). On Yes, append the snippet to `CLAUDE.md` (create the file if missing). Never rewrite existing CLAUDE.md content.

## Self-check (after every write)

Count lines with a tool (`wc -l handoff.md`) and print: `Length check: <n> lines (<pass> pass)`. Then confirm each, and fix any that fail before going on:

- [ ] 02 names specific files AND functions, with real numbers where measured
- [ ] 05 has one entry per distinct failed approach discussed (or says "None so far")
- [ ] Evidence uses actual numbers, not adjectives
- [ ] Key Decisions includes at least one rejected alternative, where any existed
- [ ] User Feedback is filled (or "None expressed")
- [ ] 06 step 1 is concrete, not "continue working"
- [ ] Quick Start has a real verify command and data file paths
- [ ] The `_History:` line is present
- [ ] Nothing in 06 or Open Questions still asks for a decision the user already made

If a section is thin, go back through the conversation (early, middle and late) and extract what is missing. Don't pad.

## Close

1. Show the user the handoff (or the diff summary for Update) and list uncertainties so they can correct them now.
2. Ask: "Close this session? **Yes**: commit and give you the paste prompt. **No**: keep working." (If the user says "close without commit", skip the commit and warn that changes stay uncommitted.)
3. On **Yes**, if git is in use: run `git status -s`, stage only files related to this session's work plus `handoff.md`, `CLAUDE.md` if the snippet was added, `.gitignore` if changed, and `handoff-history/` when it is committed. Commit as `session: <short slug>` with a one-line summary. Mention unrelated changes but don't commit them; ask if unsure. Show the commit hash.
4. Print this paste prompt:

```
-------------------------------------------------------
PASTE THIS INTO YOUR NEXT SESSION (after /clear):
-------------------------------------------------------
/handoff resume
(handoff.md, session <n>). Read it, check the listed files plus 2–3 adjacent ones,
summarise goal / state / dead ends / first verification / next step,
then wait for my go-ahead.
-------------------------------------------------------
```

If the CLAUDE.md snippet is installed, add one line under it: `(Or just say hi: CLAUDE.md tells the new session to resume on its own.)`

5. On **No**: "Handoff saved. Run `/handoff update` again before you clear." Then keep working.
