---
name: handoff
description: "One /handoff command: asks via multiple choice whether to Create, Resume, Update or Rebuild the project's handoff.md, then does it. Use for /handoff or any handoff request."
---

# Handoff

Keeps a single `handoff.md` in the project root so a fresh session can continue with zero loss of context and never repeats a failed approach. Ideas adapted from REMvisual/claude-handoff (MIT).

Files in this skill (read only what the chosen mode needs):
- `references/template.md`: the handoff.md structure (Create, Update, Rebuild)
- `references/mining.md`: gathering state and mining the conversation (Create, Update, Rebuild)
- `references/write-modes.md`: Create, Update, Rebuild steps, self-check, history cleanup, close flow
- `templates/session-rules-snippet.md`: lines to add to a project's CLAUDE.md
Optional, Claude Code only: the project's GitHub repository offers a PreCompact hook that the user can install themselves. It saves snapshots to `handoff-history/auto/` before each compaction. This skill only reads those snapshots when they exist; it never installs or runs the hook.

**Command spelling:** installed as the Handoff before Clear plugin in Claude Code, this skill runs as `/handoff-before-clear:handoff`; installed on its own, as `/handoff`. Whenever you print a command for the user (paste prompts, reminders), use the spelling that invoked this run.

## Guards

- **Only run when the user asks to DO a handoff now.** If they only ask what it does, or want to hand-edit the file, answer or ask first.
- **Not in plan mode.** This skill writes files; exit plan mode first.
- **No freeform handoffs.** Never write a handoff-like summary outside this skill: it would skip the checks.

## Step 1: Ask what to do

1. Check whether `handoff.md` exists in the project root, whether `handoff-history/auto/` has snapshots, and whether this session has done any work yet. Read nothing else yet.
2. If the user's message already names a mode (e.g. `/handoff update`), skip the question and run that mode.
3. Otherwise call AskUserQuestion with ONE single-select question: question "What do you want to do with the handoff?", header "Handoff", multiSelect false, and the four options below. Put the recommended one first, with "(Recommended)" in its label. Recommend: no file + this session did work → Create; no file + fresh session → Rebuild; file exists + fresh session → Resume; file exists + work done → Update.
4. If AskUserQuestion is unavailable, ask the same question in plain text with numbered options and wait.

The four options:

- **Create**: write the first handoff.md from this session (before the first /clear)
- **Resume**: start this fresh session from handoff.md
- **Update**: add this session's progress to handoff.md (before /clear)
- **Rebuild**: no usable chat history (e.g. cleared without a handoff); rebuild handoff.md by scanning the project

Guards on the choice:
- Create chosen but handoff.md exists → ask: overwrite, or Update instead?
- Resume or Update chosen but no handoff.md → say so and offer Create or Rebuild.

## Step 2: Run the mode

- **Resume** → follow "Mode: Resume" below. Load no reference files.
- **Create, Update or Rebuild** → read `references/write-modes.md`, `references/template.md` and `references/mining.md` now (actual Read calls), then follow the mode's steps there.

## Global rules (all writing modes)

- **Verified facts only.** Re-open files to confirm their current state; never rely on memory of earlier edits. Mark anything uncertain `UNVERIFIED`.
- **Specific, not summarised.** Exact paths, function names, commands, error text, line numbers. Never "improved"; write "improved from X to Y".
- **Failed approaches are the most valuable content.** They are the most expensive thing to rediscover.
- **Capture the user's voice.** Every correction, preference and frustration they expressed.
- **Length follows content.** Light session: roughly 60–150 lines. Heavy session: 150–400+. Never pad or restate.
- **Section 05 and Key Decisions are never trimmed.** Only old session logs get summarised.

## Mode: Resume

1. Read `handoff.md` in full.
2. Check every file in 03 against the handoff; grep a few key identifiers to detect drift.
3. If `handoff-history/auto/` holds a snapshot newer than handoff.md's `Updated` time, a compaction or clear happened after the last update: read the newest one and treat its commits and uncommitted changes as work the handoff does not cover yet.
4. Reply in 5 lines or fewer: (1) goal, (2) where we are, (3) drift or "no drift" (including any newer auto snapshot), (4) dead ends you will not repeat, (5) the first thing you'll verify and the next step you'll take.
5. Wait for the user's go-ahead before changing anything.
6. For the rest of the session: treat 05 as ruled out unless the user says otherwise, and point it out if they suggest something already there; work from 06 in order; remind the user to run `/handoff update` before /clear.
