# handoff.md template

Use these section names exactly; the next session relies on them. Omit a section marked (optional) when it has nothing.

```
# handoff.md — <one-line summary of current work>
_Updated: <YYYY-MM-DD HH:MM> · Session <n> · Status: IN PROGRESS | BLOCKED | COMPLETED · Branch/commit: <if git>_
_History: keep <N> snapshots · <committed | gitignored>_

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
