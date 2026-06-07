# Workflow: pr

Guided branch → commit → push → pull-request creation using the GitHub `gh` CLI, following the conventions in `.hermes/devkit-plan.json`.

## When to use

User says: "open a PR", "create a pull request", "ship it", "let's merge this", "submit for review".

## Prerequisites

- `gh` CLI installed and authenticated (`gh auth status`).
- On a non-protected branch (the `pre-push` git hook will block otherwise).
- Working tree clean OR all desired changes already staged.

## Steps

### 1. Verify branch + commits

```bash
git rev-parse --abbrev-ref HEAD       # current branch
git log --oneline origin/master..HEAD # commits about to be pushed
```

If on `master`/`main`, stop: "You're on a protected branch. Create a feature branch first: `git checkout -b feat/<slug>`." Do NOT push.

If there are no commits ahead of `origin/master`, stop: "No commits to push. Stage and commit changes first."

### 2. Pre-PR review (if not run already)

Check the user has already run the `review` workflow on this diff (look for a recent `.devkit/review.md`). If not, run it now — DO NOT open a PR without a review pass.

If the review verdict was NEEDS FIXES and the findings haven't been addressed, ask: "Review flagged N issues. Fix before opening the PR, or override and open anyway?"

### 3. Push the branch

```bash
git push -u origin "$(git rev-parse --abbrev-ref HEAD)"
```

The `pre-push` hook will:
- Block force-pushes
- Block pushes to protected branches
- Run the project's test command (escape with `DEVKIT_PREPUSH_SKIP=1` only if explicitly approved by the user)

If the hook blocks, surface the reason verbatim and ask the user how to proceed.

### 4. Draft the PR body

Auto-generate from `git log` + `.devkit/review.md`:

```
## Summary
<one paragraph — what & why>

## Changes
<bulleted list of commits, present tense>

## Test plan
<from .devkit/plan.md if present, else inferred from diff>

## Review
<verdict from .devkit/review.md, e.g. "APPROVED with 2 MEDIUM findings noted">
```

Do NOT include AI/tool attribution, "Hermes", emoji bot markers, or [verified] tags in the title or body unless the user explicitly asks.

### 5. Open the PR

```bash
gh pr create --base master --title "<commit-style title>" --body-file /tmp/pr-body.md
```

Title format: same conventional-commit shape as commit messages (`feat(auth): add JWT refresh endpoint`).

### 6. Post-create

Print:
- PR URL
- Review verdict + finding counts
- Suggested next: "Anything to do before merge? CI checks? Manual smoke test?"

Do NOT auto-merge. The merge is a human decision.

## Notes

- For PRs into other branches (not master/main), pass `--base <branch>` explicitly.
- For draft PRs, add `--draft`.
- If the user maintains a CHANGELOG.md and this is a user-visible change, ask whether to add an entry.
