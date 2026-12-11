# Gathering state and mining the conversation

## Gather state (Create, Update, Rebuild)

Collect these together (skip any that don't apply, for example when the project has no version control):

- From version control: the current branch, the last 20 commits (one line each), which files are changed or new, and a per-file summary of uncommitted changes
- The list of files in the project root, plus any readme, project notes, docs or plans folders, to-do lists and changelog
- The newest five files in `handoff-history/auto/`, if that folder exists: raw state snapshots, newest first
- If `handoff.md` exists: read it in full

If a snapshot is newer than handoff.md's `Updated` time, read it: it lists commits and uncommitted changes from a compaction that happened after the last update. Fold that work into 02 and 04.

## Mine the conversation (Create, Update)

Pick a pass by session size and print one line first, e.g. `Mining pass: Deep (long session, 40+ tool calls)`:

- **Quick** (short session): one pass with the checklist.
- **Deep** (long session): pass 1 with the checklist, then pass 2: "What from the FIRST half and the MIDDLE is missing? Which mid-session user feedback did I skip?"
- **Chunked** (very long session: many hours or 50+ tool calls): split the conversation into 3–4 chronological chunks at topic shifts, run the full checklist on each, tag findings early/mid/late, then merge (later decisions override earlier ones). Information in the middle of long contexts is the most likely to be missed.

If the conversation was compacted earlier in this session, the compaction summary is part of the conversation: mine it too, and cross-check it against any snapshots.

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
