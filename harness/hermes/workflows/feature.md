# Workflow: feature

End-to-end feature delivery — plan, code, test, review, security audit. Each step dispatches a focused sub-agent via `delegate_task` using the role briefs in `.hermes/agents/`.

## When to use

User says: "build feature X", "implement Y", "add capability Z", "ship a new endpoint/page/module", or hands you a spec to execute end-to-end.

## Prerequisites

- On a feature branch (not `master`/`main`). If not, ask the user for a branch name and run `git checkout -b feat/<slug>` — the branch hook will reject anything off-pattern.
- Working tree clean (or only the spec file uncommitted). If dirty, ask the user whether to stash.

## Steps

### 1. Plan (planner agent, deep-reasoning model)

```python
plan_brief = open(".hermes/agents/planner.md").read()
delegate_task(
    goal="Produce an implementation plan and write it to .devkit/plan.md.",
    context=f"{plan_brief}\n\n### Feature request\n{user_description}\n\n### Repo root\n{repo_root}",
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## PLAN COMPLETE`. Read `.devkit/plan.md` and confirm with the user before coding. If they reject, ask for revisions and re-run the planner.

### 2. Code (coder agent, fast/mid model) — OR engineer codes

Ask the user once: "Should I write the code, or will you?" — remember the answer with the `memory` tool as a per-user preference under key `devkit-coder-mode`.

**If "auto":**

```python
coder_brief = open(".hermes/agents/coder.md").read()
delegate_task(
    goal="Implement .devkit/plan.md task-by-task, committing atomically.",
    context=f"{coder_brief}\n\n### Plan\n{plan_md}\n\n### Repo root\n{repo_root}",
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## CODE COMPLETE`.

**If "engineer":** print "Your turn to code. The plan is in `.devkit/plan.md`. Reply 'done' when ready to continue." Wait for the user.

### 3. Test (tester agent, fast/mid model)

```python
tester_brief = open(".hermes/agents/tester.md").read()
delegate_task(
    goal="Write tests covering the diff per .devkit/plan.md test strategy.",
    context=f"{tester_brief}\n\n### Plan\n{plan_md}",
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## TESTS COMPLETE`.

### 4. Review (reviewer agent, deep-reasoning model)

```python
reviewer_brief = open(".hermes/agents/reviewer.md").read()
delegate_task(
    goal="Review the diff against conventions + OWASP. Write findings to .devkit/review.md.",
    context=reviewer_brief,
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## REVIEW COMPLETE`. Read the verdict.

**If verdict is NEEDS FIXES:** print the findings and ask the user: "Fix them now (re-run coder with the review as input), or continue to the security audit?"

### 5. Security audit (security agent, mid-tier model)

```python
security_brief = open(".hermes/agents/security.md").read()
delegate_task(
    goal="Per-diff OWASP audit. Write findings to .devkit/security-audit.md.",
    context=f"{security_brief}\n\n### Scope: per-diff",
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## AUDIT COMPLETE`. If the verdict is BLOCKED, do NOT proceed — surface the findings and ask the user to fix or override.

### 6. Wrap up

Summarise to the user:
- Tasks planned / implemented
- Tests added
- Review verdict + count of findings by severity
- Security verdict + count
- Suggested next step: "Run the `pr` workflow to open a pull request."

## Artifacts

Everything lands under `.devkit/`. That directory should be in `.gitignore` (the installer adds it). They're disposable per-feature state.

## Skipping / pausing

- Skip a step (e.g. the user has already done it): just note it in the summary and move on.
- Pause mid-workflow: tell the user where you stopped and what file holds the next-step input (`.devkit/plan.md`, `.devkit/review.md`, etc.). When the user comes back, read it and resume from the appropriate step.
