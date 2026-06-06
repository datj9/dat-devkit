---
name: review
description: Reviews code changes against clean-code conventions and an OWASP security checklist, with automatic security escalation when the diff touches authentication, authorization, secrets, or PII. Works on a local diff, the current branch, or a GitHub PR (number or URL). Output is CRITICAL / HIGH / MEDIUM findings with file:line references and a PASS/FAIL verdict. Use when the user says "review", "code review", "check this PR", "look at my changes", "is this safe to ship", or pastes a GitHub PR URL.
version: 1.0.0
author: Dat
---

# Review Workflow

Review code changes with automatic security escalation.

> GitHub access: follow [`_shared/github-access.md`](../_shared/github-access.md).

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
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" init review <pr-number-or-ticket>
```

## Step 2 — Reviewer (sonnet)

Dispatch the Reviewer agent (`agents/reviewer.md`):
- For a PR: "Review PR <number> (<head> → <base>). Get the diff via `gh pr diff`."
- For local: "Review local changes. Run `git diff`."

Wait for `## REVIEW COMPLETE`, then advance:
```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" advance
```

## Step 3 — Security check (auto-trigger)

Scan the diff for auth/secret/PII indicators:
```bash
git diff HEAD~N | grep -iE "(auth|login|password|jwt|token|secret|pii|encrypt|permission|role)" | head -5
```
(For a PR, pipe `gh pr diff <number>` instead of `git diff`.)

- Matches found: print "Auth/secret/PII changes detected — running security audit
  automatically." and dispatch the Security agent (`agents/security.md`, haiku).
  Wait for `## AUDIT COMPLETE`, then advance.
- No matches: skip security.
  ```bash
  "${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" skip security "no auth/secret/PII changes detected"
  ```

## Step 4 — Complete

```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" complete
```

Print the review summary (CRITICAL / HIGH / MEDIUM + PASS/FAIL) and the security
verdict if it ran.

If a PR was provided, offer to post the findings:
- General note: `gh pr comment <number|url> --body "<findings>"`
- Formal review: `gh pr review <number|url> --comment --body "<findings>"`
