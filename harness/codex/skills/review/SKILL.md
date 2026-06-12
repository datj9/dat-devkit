---
name: review
description: Reviews code changes against clean-code conventions and an OWASP security checklist, with automatic security escalation when the diff touches authentication, authorization, secrets, or PII. Works on a local diff, the current branch, or a GitHub PR (number or URL). Output is CRITICAL / HIGH / MEDIUM findings with file:line references and a PASS/FAIL verdict. Use when the user says "review", "code review", "check this PR", "look at my changes", "is this safe to ship", or pastes a GitHub PR URL.
---

# Review Workflow

Review code changes with automatic security escalation.

> GitHub access: follow [`_shared/github-access.md`](../_shared/github-access.md).

> Codex note: state lives in `.devkit/`. No `devkit-state.sh` binary — bump
> `.devkit/state.json` between phases.

## Step 1 — Determine scope

- GitHub PR (number or URL) provided: fetch metadata and diff.
  ```bash
  gh pr view <number|url> --json number,title,baseRefName,headRefName,url
  gh pr diff <number|url>
  ```
- No PR given: use the local diff (staged + unstaged, or the branch diff vs the
  default branch).

Initialize state:
```bash
mkdir -p .devkit
SLUG="<pr-number-or-ticket>"
cat > .devkit/state.json <<JSON
{
  "workflow": "review",
  "slug": "$SLUG",
  "current_step": 1,
  "steps": ["review", "security", "complete"]
}
JSON
```

## Step 2 — Review

Review the diff yourself in this session:
- Clean-code conventions: immutability, function size, type safety, naming,
  cohesion/coupling, error handling, test coverage of the change
- Output: `.devkit/review.md` with `CRITICAL` / `HIGH` / `MEDIUM` findings,
  file:line references, and a `PASS/FAIL` verdict
- For a PR: "Review PR <number> (<head> → <base>). Get the diff via `gh pr diff`."
- For local: "Review local changes. Run `git diff`."

Print `## REVIEW COMPLETE`. Bump `current_step` to 2.

## Step 3 — Security check (auto-trigger)

Scan the diff for auth/secret/PII indicators:
```bash
git diff HEAD~N | grep -iE "(auth|login|password|jwt|token|secret|pii|encrypt|permission|role)" | head -5
```
(For a PR, pipe `gh pr diff <number>` instead of `git diff`.)

- Matches found: print "Auth/secret/PII changes detected — running security
  audit automatically." and run the OWASP Top 10 review yourself, writing
  `.devkit/security-audit.md`. Bump `current_step` to 3.
- No matches: skip security, note the skip reason in `.devkit/state.json`.

## Step 4 — Complete

```bash
cat > .devkit/state.json <<JSON
{ "workflow": "review", "slug": "$SLUG", "status": "complete" }
JSON
```

Print the review summary (CRITICAL / HIGH / MEDIUM + PASS/FAIL) and the
security verdict if it ran.

If a PR was provided, offer to post the findings:
- General note: `gh pr comment <number|url> --body "<findings>"`
- Formal review: `gh pr review <number|url> --comment --body "<findings>"`
