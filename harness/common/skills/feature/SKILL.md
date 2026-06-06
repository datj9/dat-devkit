---
name: feature
description: Orchestrates a full feature delivery pipeline (plan → code → test → review → security audit) by dispatching specialized agents in sequence and writing artifacts to .devkit/. Produces a tested, reviewed, security-audited implementation ready to commit. Use when the user says "build feature X", "implement Y", "add capability Z", "ship a new endpoint/page/module", or hands off a spec to execute end-to-end.
version: 1.0.0
author: Dat
disable-model-invocation: true
---

# Feature Workflow

End-to-end feature development with agent orchestration.

## Step 1 — Initialize

Ask for:
1. A short ticket reference (optional — e.g. `#142`, or a slug) or a feature description
2. Coder mode: "Should I write the code, or will you? (auto/engineer)"
   - Check memory `devkit-coder-mode` for a default; offer it if set.

Initialize state (use a slug if there's no ticket):
```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" init feature <ticket-or-slug> --coder <mode>
```
Parse the JSON response. Save coder mode to memory if first time.

## Step 2 — Planner (opus)

Dispatch the Planner agent (`agents/planner.md`):
- Prompt: "You are the Planner agent. The request: <description>. Follow your agent instructions. Write the plan to `.devkit/plan.md`."

Wait for `## PLAN COMPLETE`, then:
```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" advance
```

## Step 3 — Coder (sonnet) or engineer pause

**If coder_mode == auto:** dispatch the Coder agent (`agents/coder.md`):
- Prompt: "You are the Coder agent. Read `.devkit/plan.md` and implement it. Follow your agent instructions."
- Wait for `## CODE COMPLETE`.

**If coder_mode == engineer:** print "Your turn to code. The plan is in
`.devkit/plan.md`. Say 'done' when ready to continue." Wait for "done".

Then `advance`.

## Step 4 — Tester (sonnet)

Dispatch the Tester agent (`agents/tester.md`):
- Prompt: "You are the Tester agent. Read `.devkit/plan.md` and the git diff. Write tests. Follow your agent instructions."

Wait for `## TESTS COMPLETE`. Advance.

## Step 5 — Reviewer (sonnet)

Dispatch the Reviewer agent (`agents/reviewer.md`):
- Prompt: "You are the Reviewer agent. Review the git diff. Write review to `.devkit/review.md`. Follow your agent instructions."

Wait for `## REVIEW COMPLETE`. Advance.
If the verdict is NEEDS FIXES, print the findings and ask: "Fix them now, or continue to the security audit?"

## Step 6 — Security (haiku)

Dispatch the Security agent (`agents/security.md`):
- Prompt: "You are the Security agent. Audit the git diff. Write report to `.devkit/security-audit.md`. Follow your agent instructions."

Wait for `## AUDIT COMPLETE`. Advance.

## Step 7 — Complete

```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" complete
```
Print a summary: steps completed / skipped, review verdict, security verdict.
Then suggest: "Run /pr to open a pull request."

## Skipping / pausing

- Skip a step: `"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" skip <step> "<reason>"` — print the warning, continue.
- Pause: `"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" checkpoint "<reason>"` — print "Workflow paused. Run /resume to continue."
