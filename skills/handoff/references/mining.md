# Gathering state and mining the conversation

## Gather state (Create, Update, Rebuild)

Run these together as plain shell commands (skip any that fail, e.g. no git):

- `git branch --show-current`, `git log --oneline -20`, `git status -s | head -30`, `git diff --stat`
- `ls` of the project root, plus any `README*`, `CLAUDE.md`, `docs/`, `plans/`, `TODO*`, `CHANGELOG*`
- `ls -t handoff-history/auto/ 2>/dev/null | head -5`: automatic pre-compaction snapshots, newest first
- If `handoff.md` exists: read it in full

If an auto snapshot is newer than handoff.md's `Updated` time, read it: it lists commits and uncommitted changes from a compaction that happened after the last update. Fold that work into 02 and 04.

## Mine the conversation (Create, Update)

Pick a pass by session size and print one line first, e.g. `Mining pass: Deep (long session, 40+ tool calls)`:

- **Quick** (short session): one pass with the checklist.
- **Deep** (long session): pass 1 with the checklist, then pass 2: "What from the FIRST half and the MIDDLE is missing? Which mid-session user feedback did I skip?"
- **Chunked** (very long session: many hours or 50+ tool calls): split the conversation into 3–4 chronological chunks at topic shifts, run the full checklist on each, tag findings early/mid/late, then merge (later decisions override earlier ones). Information in the middle of long contexts is the most likely to be missed.

If the conversation was compacted earlier in this session, the compaction summary is part of the conversation: mine it too, and cross-check it against the auto snapshots.

Extraction checklist:
- [ ] Goal and definition of done
- [ ] Work completed: every file and function changed, with specifics
- [ ] Approaches tried, in order, successful and failed
- [ ] Failed approaches and why
- [ ] Test results and measurements, as raw numbers
- [ ] Data/log/output files created (paths)
- [ ] Decisions made, with rejected alternatives and why
- [ ] Discoveries and gotchas
- [ ] Code facts: signatures, constants, thresholds, config keys
- [ ] User feedback and preferences
- [ ] Open questions
- [ ] Dependencies, risks, blockers

If you notice you are skimming, stop and re-read. The details are the value.
