# Workflow: bugfix

Reproduce → fix → test → review for a single defect.

## When to use

User says: "fix bug X", "this is broken", "users are reporting Y", "the production logs show Z", or hands you a stack trace / error message.

## Prerequisites

- On a `fix/...` branch. If not, create one: `git checkout -b fix/<short-slug>`.
- Clean working tree.

## Steps

### 1. Reproduce + diagnose (diagnose workflow)

Run the [`diagnose`](diagnose.md) workflow with the bug report as input. It will:
- Reproduce the failure locally.
- Hypothesise root cause.
- Write findings + a proposed fix to `.devkit/diagnose.md`.

Do NOT skip this — coding before you can reproduce is how regressions ship.

### 2. Confirm fix scope with the user

Read `.devkit/diagnose.md` aloud (summarised), and ask:
"Diagnosis: <one-line>. Proposed fix: <one-line>. Proceed?"

If the user wants a different fix, update `.devkit/diagnose.md` to reflect their choice before continuing.

### 3. Fix (coder agent, fast/mid model)

```python
coder_brief = open(".hermes/agents/coder.md").read()
diagnose_md = open(".devkit/diagnose.md").read()
delegate_task(
    goal="Apply the fix described in .devkit/diagnose.md.",
    context=f"{coder_brief}\n\n### Diagnosis & proposed fix\n{diagnose_md}",
    toolsets=["terminal", "file", "search"],
)
```

The coder MUST commit the fix and a regression test together (or as two adjacent commits). The fix without a regression test is not done.

Wait for `## CODE COMPLETE`.

### 4. Verify the fix actually fixes it

Re-run the reproduction steps from `.devkit/diagnose.md`. If the bug still reproduces, return to step 3 with the new observation.

### 5. Review (reviewer agent, deep-reasoning model)

```python
reviewer_brief = open(".hermes/agents/reviewer.md").read()
delegate_task(
    goal="Review the diff. Pay extra attention to: was a regression test added? Did the fix introduce new code paths that themselves lack tests?",
    context=reviewer_brief,
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## REVIEW COMPLETE`. If NEEDS FIXES, address before opening a PR.

### 6. Wrap up

Summarise: root cause, fix, regression test, review verdict. Suggest: "Run the `pr` workflow to open the fix as a pull request."
