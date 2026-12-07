---
name: "handoff"
description: "One /handoff command: asks via multiple choice whether to Create, Resume, Update or Rebuild the project's handoff.md, then does it. Use for /handoff or any handoff request."
---

# Handoff

Keeps a single `handoff.md` in the project root so a fresh session can continue with zero loss of context and never repeats a failed approach. Ideas adapted from REMvisual/claude-handoff (MIT): deep mining, evidence capture, self-validation, history snapshots, close-session flow.

## Guards

- **Only run when the user asks to DO a handoff now.** If they only ask what it does, or want to hand-edit the file, answer or ask first.
- **Not in plan mode.** This skill writes files; exit plan mode first.
- **No freeform handoffs.** Never write a handoff-like summary outside this skill: it would skip the checks below.

## Step 1: Ask what to do

1. Check whether `handoff.md` exists in the project root, and whether this session has done any work yet. Read nothing else yet.
2. If the user's message already names a mode (e.g. `/handoff update`), skip the question and run that mode.
3. Otherwise call AskUserQuestion with ONE single-select question:
   - Question: "What do you want to do with the handoff?"
   - Header: "Handoff", multiSelect: false
   - Options (recommended one first, with "(Recommended)" in its label):
     - **Create**: write the first handoff.md from this session (before the first /clear)
     - **Resume**: start this fresh session from handoff.md
     - **Update**: add this session's progress to handoff.md (before /clear)
     - **Rebuild**: no usable chat history (e.g. cleared without a handoff); rebuild handoff.md by scanning the project
   - Recommend: no file + this session did work → Create; no file + fresh session → Rebuild; file exists + fresh session → Resume; file exists + work done → Update.
4. If AskUserQuestion is unavailable, ask the same question in plain text with numbered options and wait.

Guards on the choice:
- Create chosen but handoff.md exists → ask: overwrite, or Update instead?
- Resume or Update chosen but no handoff.md → say so and offer Create or Rebuild.

## Global rules (all writing modes)

- **Verified facts only.** Re-open files to confirm their current state; never rely on memory of earlier edits. Mark anything uncertain `UNVERIFIED`.
- **Specific, not summarised.** Exact paths, function names, commands, error text, line numbers. Never write "improved"; write "improved from X to Y". Abstract summaries ("fixed bugs") are worth nothing to the next session.
- **Failed approaches are the most valuable content.** They are the most expensive thing to rediscover.
- **Capture the user's voice.** Every correction, preference and frustration they expressed.
- **Length follows content.** Light session: roughly 60–150 lines. Heavy session: 150–400+. Too long is cheap; too short costs hours of re-investigation. Never pad or restate.
- **Section 05 and Key Decisions are never trimmed.** Only old session logs get summarised.

## Gather state (Create, Update, Rebuild)

Run these together as plain shell commands (skip any that fail, e.g. no git):

- `git branch --show-current`, `git log --oneline -20`, `git status -s | head -30`, `git diff --stat`
- `ls` of the project root, plus any `README*`, `CLAUDE.md`, `docs/`, `plans/`, `TODO*`, `CHANGELOG*`
- If `handoff.md` exists: read it in full

## Mine the conversation (Create, Update)

Pick a pass by session size and print one line first, e.g. `Mining pass: Deep (long session, 40+ tool calls)`:

- **Quick** (short session): one pass with the checklist.
- **Deep** (long session): pass 1 with the checklist, then pass 2: "What from the FIRST half and the MIDDLE is missing? Which mid-session user feedback did I skip?"
- **Chunked** (very long session: many hours or 50+ tool calls): split the conversation into 3–4 chronological chunks at topic shifts, run the full checklist on each, tag findings early/mid/late, then merge (later decisions override earlier ones). Information in the middle of long contexts is the most likely to be missed.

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

## Template

Use these section names exactly; the next session relies on them. Omit a section marked (optional) when it has nothing.

```
# handoff.md — <one-line summary of current work>
_Updated: <date/time> · Session <n> · Status: IN PROGRESS | BLOCKED | COMPLETED · Branch/commit: <if git>_

## Since Last Handoff (optional: Update only)
- Planned (old 06) vs what actually happened; questions answered; risks that materialised; still on track or priorities shifted? 3–8 bullets.

## Stale References (optional)
- `identifier` — named in the old handoff but not found in the code now. Flag only; don't guess.

## 01 THE GOAL
- End goal (3–5 sentences): what, why, the user's end state
- Definition of done / acceptance criteria
- Locked constraints and decisions

## 02 CURRENT STATE
- What works (and how it was verified)
- What is broken or incomplete (exact error + repro command)
- Progress against plan (done / in progress / not started)

## 03 FILES INVOLVED
### Source · ### Tests · ### Config · ### Data & results
- path — role — [modified this session | read only | new | needs changes | done]
- Key functions, constants, env vars, commands

## 04 WHAT CHANGED
### Session <n> — <date>
- file → what changed → why
### Earlier sessions (summary)
- 3–5 lines per older session
### Temporary hacks to clean up
- debug logs, hard-coded values, commented-out code

## 05 WHAT FAILED + WHY ⚠️ DO NOT REPEAT
- **Approach:** … **Result:** … (numbers/error) **Why:** … **Status:** DEAD END — RULED OUT (session <n>)
- Disproven hypotheses and rabbit holes to avoid

## KEY DECISIONS
- Decision — why — rejected alternatives and why (session <n>)

## EVIDENCE & DATA
- Measurements, before/after numbers, comparison tables (markdown), test counts, paths to raw result files. Small raw blocks (<20 lines) that are primary evidence.

## USER FEEDBACK & PREFERENCES
- Every correction, preference, frustration and process instruction from the user, close to their words.

## 06 NEXT STEP
1. Single most important next action (file / function / command)
2–5. The steps that follow, in order

## RISKS & OPEN QUESTIONS
- Risks / blockers (or "None")
- Questions needing the user's input (or "None")

## QUICK START
    # Key files to read first (3–5)
    # Verify current state: <test / run command>
    # Next action: <the one thing to do first>

## RESUME INSTRUCTIONS
1. Read this file fully.
2. Check the files in 03; flag any drift from this handoff.
3. Do NOT retry anything in 05 unless the user says so.
4. Read the key files, then 2–3 adjacent files not listed (configs, shared utils): this file covers what the last session focused on, not everything that matters.
5. Continue from 06, step 1, after the user's go-ahead.
```

## Mode: Create

1. Gather state, then mine the conversation.
2. Write every section in ONE write, complete on the first go (not a rough draft). Session = 1.
3. Run **Self-check**, then **Close**.

## Mode: Update

An update, not a rewrite: knowledge from earlier sessions must survive.

1. Gather state (this reads the existing handoff in full), then mine the conversation.
2. Save a snapshot first: copy the current file to `handoff-history/handoff_session<n>.md` (create the folder). Never delete snapshots.
3. Grep the code for each file path and key identifier named in the old handoff; list missing ones under Stale References.
4. Update by section:
   - **Header**: new date/time, session number + 1, status, branch/commit.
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

1. Gather state, then go deeper: read README/docs/plans, the main entry points and config, the full `git log` (commit messages often record what was tried and reverted), TODO/FIXME comments, and test results (run the test command if one exists and is safe).
2. Fill every section you can, marking inferred items `UNVERIFIED`. Session = 1. Put this line under the header: `_Rebuilt from project files on <date>; no conversation history was available._`
3. Ask the user up to 4 short questions for what files can't show (AskUserQuestion where a choice fits, otherwise plain text): the goal and definition of done; approaches that already failed; decisions or constraints they set; what they want done next.
4. Fold their answers in, then run **Self-check** and **Close**.

## Mode: Resume

1. Read `handoff.md` in full.
2. Check every file in 03 against the handoff; grep a few key identifiers to detect drift.
3. Reply in 5 lines or fewer: (1) goal, (2) where we are, (3) drift or "no drift", (4) dead ends you will not repeat, (5) the first thing you'll verify and the next step you'll take.
4. Wait for the user's go-ahead before changing anything.
5. For the rest of the session: treat 05 as ruled out unless the user says otherwise, and point it out if they suggest something already there; work from 06 in order; remind the user to run `/handoff update` before /clear.

## Self-check (after every write)

Count lines with a tool (`wc -l handoff.md`) and print: `Length check: <n> lines (<pass> pass)`. Then confirm each, and fix any that fail before going on:

- [ ] 02 names specific files AND functions, with real numbers where measured
- [ ] 05 has one entry per distinct failed approach discussed (or says "None so far")
- [ ] Evidence uses actual numbers, not adjectives
- [ ] Key Decisions includes at least one rejected alternative, where any existed
- [ ] User Feedback is filled (or "None expressed")
- [ ] 06 step 1 is concrete, not "continue working"
- [ ] Quick Start has a real verify command and data file paths
- [ ] Nothing in 06 or Open Questions still asks for a decision the user already made

If a section is thin, go back through the conversation (early, middle and late) and extract what is missing. Don't pad.

## Close (after Create, Update or Rebuild)

1. Show the user the handoff (or the diff summary for Update) and list uncertainties so they can correct them now.
2. Ask: "Close this session? **Yes**: commit and give you the paste prompt. **No**: keep working." (If the user says "close without commit", skip the commit and warn that changes stay uncommitted.)
3. On **Yes**, if git is in use: run `git status -s`, stage only files related to this session's work plus `handoff.md` and `handoff-history/`, and commit as `session: <short slug>` with a one-line summary. Mention unrelated changes but don't commit them; ask if unsure. Show the commit hash.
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

5. On **No**: "Handoff saved. Run `/handoff update` again before you clear." Then keep working.