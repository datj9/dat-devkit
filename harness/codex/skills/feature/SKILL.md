---
name: feature
description: Orchestrates a full feature delivery pipeline (plan → code → test → review → security audit). Writes artifacts to .devkit/ and drives each phase inline in the current session. Produces a tested, reviewed, security-audited implementation ready to commit. Use when the user says "build feature X", "implement Y", "add capability Z", "ship a new endpoint/page/module", or hands off a spec to execute end-to-end.
---

# Feature Workflow

End-to-end feature development driven directly by Codex. Each phase writes an
artifact under `.devkit/` and the next phase reads it. No sub-agents and no
state binary — Codex owns the whole pipeline in one session.

> Codex note: there is no separate `devkit-state.sh` binary. State lives as
> files in `.devkit/` plus a small `.devkit/state.json` you maintain by
> editing it (advancing a step = deleting it from the `pending` list).

## Step 1 — Initialize

Ask for:
1. A short ticket reference (optional — e.g. `#142`, or a slug) or a feature description
2. Coder mode: "Should I write the code, or will you? (auto/engineer)"

Set up the working directory and a minimal state file:
```bash
mkdir -p .devkit
SLUG="<ticket-or-slug>"
cat > .devkit/state.json <<JSON
{
  "workflow": "feature",
  "slug": "$SLUG",
  "coder_mode": "<auto|engineer>",
  "current_step": 1,
  "steps": ["plan", "code", "test", "review", "security", "complete"]
}
JSON
```

## Step 2 — Plan

Do the planning work directly in this session:
- Scan the repo: `ls -la` and `find . -name "*.ts" -o -name "*.tsx" -o -name "*.py" | head -40`
- Grep for similar features / patterns
- Draft a phased plan with: files to create/modify, test strategy per task
  (happy path, error, edge case), acceptance criteria, immutability /
  function-size / type-safety rules
- Write the plan to `.devkit/plan.md`

Print `## PLAN COMPLETE`. Bump `current_step` to 2 in `.devkit/state.json`.

## Step 3 — Code (or engineer pause)

**If coder_mode == auto:** implement the plan in this session.
- Immutability: create new objects, never mutate existing ones
- Functions < 50 lines, files < 800 lines
- TypeScript: no `any`, UPPER_CASE enum values, validate input at boundaries
- Python: modern typing (`X | None`, `list[T]`), Pydantic v2 for schemas
- Make atomic commits (one logical change each), conventional-commit format:
  `<type>(scope?): <subject>` — present tense, not capitalized, no period,
  max 72 chars. Prepend `[<ticket>]` after the colon only if a ticket exists.
  Valid types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert.
- Run the project linter on each file you write.

Print `## CODE COMPLETE`. Bump `current_step` to 3.

**If coder_mode == engineer:** print the plan and wait for the engineer to
implement. Resume on "done", then bump.

## Step 4 — Test

Write the tests in this session:
- Behaviour-first: tests describe what the system does through its public
  interface, not how it does it
- One assertion per behaviour; minimal mocking (only at system boundaries:
  network, clock, filesystem)
- ≥80% lines / functions / branches coverage
- TypeScript: `npx jest` (or project test script)
- Python: `pytest` (or project test script)

Run the suite. Print `## TESTS COMPLETE`. Bump `current_step` to 4.

## Step 5 — Review

Review the diff yourself against clean-code conventions:
- Read `git diff` (or `git diff <base>...HEAD`)
- Output: `.devkit/review.md` with `CRITICAL` / `HIGH` / `MEDIUM` findings,
  file:line references, and a `PASS/FAIL` verdict
- Block on CRITICAL. Surface HIGH for the engineer to decide. MEDIUM is
  informational.

Print `## REVIEW COMPLETE`. If verdict is NEEDS FIXES, print the findings and
ask: "Fix them now, or continue to the security audit?".

Bump `current_step` to 5.

## Step 6 — Security

Audit the diff for OWASP Top 10 issues:
- Access control, cryptographic failures, injection, insecure design,
  misconfiguration, vulnerable components, auth failures, data integrity,
  logging failures, SSRF
- Run a dependency CVE scan: `npm audit` (Node) or `pip-audit` (Python)
- Write `.devkit/security-audit.md` with findings and a `PASS/FAIL` verdict

Print `## AUDIT COMPLETE`. Bump `current_step` to 6.

## Step 7 — Complete

Mark complete:
```bash
cat > .devkit/state.json <<JSON
{ "workflow": "feature", "slug": "$SLUG", "status": "complete" }
JSON
```

Print a summary: steps completed / skipped, review verdict, security verdict.
Then suggest: "Run /pr to open a pull request."

## Skipping / pausing

- Skip a step: write a one-line note in `.devkit/state.json` (`"skipped": {"test": "no logic changes"}`) and continue.
- Pause: print "Workflow paused. Run /resume to continue." and stop.
