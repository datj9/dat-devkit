---
name: bugfix
description: End-to-end bug-fix workflow that runs /diagnose first to produce a disciplined root-cause report (.devkit/diagnose.md), then orchestrates coder → tester → reviewer agents to apply the fix, add a regression test, and verify against clean-code conventions. Use when the user says "fix this bug", "fix and ship", "debug and fix X", "there's a regression — fix it", or hands off a stack trace and wants a tested, reviewed fix on a branch.
version: 1.0.0
author: Dat
---

# Bug Fix Workflow

Diagnose, fix, test, and review a single bug. The diagnosis discipline lives in
`/diagnose` — this skill consumes its output and drives the rest.

## Step 1 — Initialize

Ask for:
1. Bug description or ticket reference (optional)
2. Error logs or stack trace, if available
3. Coder mode: `auto` (agent writes the fix) or `engineer` (agent stops at the fix plan, you write it)

```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" init bugfix <ticket-or-slug> --coder <mode>
```

## Step 2 — Diagnose

Run `/diagnose` on the bug. It produces `.devkit/diagnose.md` containing the feedback
loop, ranked hypotheses, root cause, and fix plan.

**Wait for `## DIAGNOSE COMPLETE`** before continuing. If `/diagnose` prints
`## DIAGNOSE BLOCKED` (no Phase 1 feedback loop could be built), stop here and surface
the blockers — fixing without a repro means the fix cannot be verified. Then advance.

## Step 3 — Coder (sonnet) or engineer pause

- `--coder auto`: dispatch the Coder agent (`agents/coder.md`) with the Phase 5 fix
  plan from `.devkit/diagnose.md` as input. Wait for `## CODE COMPLETE`.
- `--coder engineer`: print the Phase 5 fix plan and wait for the engineer to apply it.
  Resume on "done".

Then advance.

## Step 4 — Tester (sonnet)

Dispatch the Tester agent (`agents/tester.md`). The regression test is specified in
`.devkit/diagnose.md` Phase 5 — Tester writes it at that seam. If the report says
"no correct seam exists", Tester writes the broadest test it can and notes the gap.

Wait for `## TESTS COMPLETE`. Re-run the Phase 1 feedback loop against the
un-minimised scenario to confirm the original symptom is gone. Advance.

## Step 5 — Reviewer (sonnet)

Dispatch the Reviewer agent (`agents/reviewer.md`). Output: `.devkit/review.md` with
CRITICAL / HIGH / MEDIUM findings. Block on CRITICAL. Surface HIGH for the engineer
to decide. MEDIUM is informational. Advance.

## Step 6 — Complete

```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" complete
```
Print a summary: files changed, regression test name, reviewer verdict. Run the Phase
6 cleanup checklist from `.devkit/diagnose.md` — verify no `[DEBUG-...]` strings leaked
into the diff and no throwaway scripts are left behind.

If the bug touched auth, secrets, PII, financial logic, or external API code: suggest
`/audit` before opening the PR. End by suggesting "/pr to open a pull request".

## Out of scope

- Disciplined investigation — `/diagnose` owns the diagnosis loop.
- Writing the PR and pushing — `/pr` does that.
