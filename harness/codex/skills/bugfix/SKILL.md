---
name: bugfix
description: End-to-end bug-fix workflow that runs /diagnose first to produce a disciplined root-cause report (.devkit/diagnose.md), then drives coder → tester → reviewer phases inline. Adds a regression test, verifies against clean-code conventions, and ships a tested, reviewed fix on a branch. Use when the user says "fix this bug", "fix and ship", "debug and fix X", "there's a regression — fix it", or hands off a stack trace and wants a tested, reviewed fix.
---

# Bug Fix Workflow

Diagnose, fix, test, and review a single bug. The diagnosis discipline lives in
`/diagnose` — this skill consumes its output and drives the rest.

> Codex note: state lives in `.devkit/`. No `devkit-state.sh` binary — bump
> `.devkit/state.json` between phases.

## Step 1 — Initialize

Ask for:
1. Bug description or ticket reference (optional)
2. Error logs or stack trace, if available
3. Coder mode: `auto` (Codex writes the fix) or `engineer` (Codex stops at the
   fix plan, you write it)

```bash
mkdir -p .devkit
SLUG="<ticket-or-slug>"
cat > .devkit/state.json <<JSON
{
  "workflow": "bugfix",
  "slug": "$SLUG",
  "coder_mode": "<auto|engineer>",
  "current_step": 1,
  "steps": ["diagnose", "code", "test", "review", "complete"]
}
JSON
```

## Step 2 — Diagnose

Run `/diagnose` on the bug. It produces `.devkit/diagnose.md` containing the
feedback loop, ranked hypotheses, root cause, and fix plan.

**Wait for `## DIAGNOSE COMPLETE`** before continuing. If `/diagnose` prints
`## DIAGNOSE BLOCKED` (no Phase 1 feedback loop could be built), stop here and
surface the blockers — fixing without a repro means the fix cannot be verified.

Bump `current_step` to 2.

## Step 3 — Code (or engineer pause)

- `--coder auto`: apply the Phase 5 fix plan from `.devkit/diagnose.md`
  directly in this session. Immutability, function-size, type-safety, and
  conventional-commit rules from `/feature` apply. Wait for `## CODE COMPLETE`.
- `--coder engineer`: print the Phase 5 fix plan and wait for the engineer to
  apply it. Resume on "done".

Bump `current_step` to 3.

## Step 4 — Test

Write tests in this session. The regression test is specified in
`.devkit/diagnose.md` Phase 5 — write it at that seam. If the report says
"no correct seam exists", write the broadest test you can and note the gap.

Run the Phase 1 feedback loop against the un-minimised scenario to confirm the
original symptom is gone. Print `## TESTS COMPLETE`. Bump `current_step` to 4.

## Step 5 — Review

Review the diff yourself. Output: `.devkit/review.md` with CRITICAL / HIGH /
MEDIUM findings. Block on CRITICAL. Surface HIGH for the engineer to decide.
MEDIUM is informational. Bump `current_step` to 5.

## Step 6 — Complete

```bash
cat > .devkit/state.json <<JSON
{ "workflow": "bugfix", "slug": "$SLUG", "status": "complete" }
JSON
```

Print a summary: files changed, regression test name, reviewer verdict. Run
the Phase 6 cleanup checklist from `.devkit/diagnose.md` — verify no
`[DEBUG-...]` strings leaked into the diff and no throwaway scripts are left
behind.

If the bug touched auth, secrets, PII, financial logic, or external API code:
suggest `/audit` before opening the PR. End by suggesting "/pr to open a
pull request".

## Out of scope

- Disciplined investigation — `/diagnose` owns the diagnosis loop.
- Writing the PR and pushing — `/pr` does that.
