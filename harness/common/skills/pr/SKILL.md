---
name: pr
description: Guided GitHub flow with the gh CLI — create a branch, auto-format changed files, write a conventional commit, then open a pull request with a generated title and body. Use when the user says "open a PR", "create a pull request", "ship this", "commit and PR", "push my changes", or finishes a feature and wants it on GitHub.
version: 1.0.0
author: Dat
---

# PR Workflow

A guided GitHub flow using `gh`. Read `.claude/devkit-plan.json` `git_workflow` for
branch/commit/ticket conventions (tickets are OPTIONAL). For auth see
[`_shared/github-access.md`](../_shared/github-access.md).

Detect the default branch once and reuse it:
```bash
BASE=$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)
```

## Step A — Create a branch

Ask for the change type (from `git_workflow.branch_types`) and an optional ticket.
Branch name: `<type>/<ticket>` if a ticket exists, else `<type>/<short-slug>`.

```bash
git checkout "$BASE" && git pull origin "$BASE"
git checkout -b "<type>/<ticket-or-slug>"
```

Skip this step if the user is already on a feature branch.

## Step B — Auto-format, then commit

Detect the formatter from `package.json` + config files and run it on changed files only:

```bash
CHANGED=$(git diff --name-only --diff-filter=ACMR)
```
- `package.json` "format"/"lint:fix" script → run it (e.g. `npm run format`)
- `biome.json` → `npx biome format --write $CHANGED`
- `.prettierrc*` → `npx prettier --write $CHANGED`
- `.eslintrc*` / eslint config → `npx eslint --fix $CHANGED`
- `pyproject.toml` `[tool.ruff]` → `ruff format $CHANGED && ruff check --fix $CHANGED`

If none found: warn "No formatter detected — skipping auto-format" and continue.

Write a conventional commit: `<type>(scope?): <subject>` — present tense, not
capitalized, no period, ≤72 chars. Prepend `[<ticket>]` after the colon only if a
ticket exists. Then:
```bash
git add $CHANGED
git commit -m "<message>"
git push -u origin "$(git branch --show-current)"
```

## Step C — Generate the PR title and body

Title: `<subject>` (prefix `[<ticket>] ` if a ticket exists).

Body template:
```
## What changed
<one-paragraph summary of the diff>

## How to test
<numbered steps to verify locally>

## Checklist
- [ ] Self-tested locally
- [ ] /review run on the diff
- [ ] Tests pass
```

## Step D — Create the PR

```bash
gh pr create --title "<title>" --body "<body>" --base "$BASE"
```

Print the PR URL returned by `gh pr create`. Suggest running `/review` if not yet done.
