# Git Workflow

> Branch, commit, and ticket conventions are CONFIGURABLE. The defaults below assume conventional commits with an optional ticket id. Override them in `.claude/devkit-plan.json` under the `git_workflow` block — hooks read that config, not this file.

## Configurable conventions

The `git_workflow` block in `.claude/devkit-plan.json` drives branch/commit validation hooks. Keys:

| Key | Meaning |
|---|---|
| `branch_types` | Allowed branch-name prefixes (array) |
| `commit_types` | Allowed commit-message types (array) |
| `ticket_pattern` | Regex for a ticket id, e.g. `^GH-\d+$` |
| `ticket_required` | `true` to force a ticket id on every branch/commit, `false` to make it optional |
| `branch_examples` | Sample branch names shown in hook error messages |
| `commit_examples` | Sample commit messages shown in hook error messages |

If the block is absent, the defaults below apply.

## Branch Naming
Format: `<type>/<short-desc>` or `<type>/<ticket>` — both valid by default.
Default types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert.

Examples: `feat/add-oauth`, `fix/null-pointer`, `feat/GH-42`.

By default a ticket id is OPTIONAL — use a short kebab description when there's no ticket. Set `ticket_required: true` in the config to enforce one.

Branch from the default branch:
```
git checkout master && git pull origin master
git checkout -b feat/add-oauth
```

## Commit Messages
Format: `<type>(scope?): <subject>` with an optional `[<ticket>]` after the colon.
- Present tense, not capitalized, no period, max 72 chars
- One isolated fix/feature per commit
- When you have a ticket, put it in square brackets so it's easy to grep and links in GitHub

Examples:
```
feat(auth): add JWT refresh token endpoint
fix(loan): handle null bank code in submission
feat(auth): [GH-42] add OAuth login flow
chore: bump README version
```

Default commit types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert.

## Pull Requests
Title: `<type>: <summary>`, or `[<ticket>] <summary>` when you have a ticket — example: `feat: add OAuth login` or `[GH-42] add OAuth login`.

Practices:
- Self-review the diff before requesting review
- Keep PRs small and focused — one concern per PR
- Squash commits for features and bug fixes
- Write a description that explains the *why*, not just the *what*

## Never push directly to protected branches

Protected: `master`, `main`.

All changes go through a PR from a feature branch. Never run:

- `git push origin master` (or `main`) — open a PR instead
- `git push --force` / `git push -f` / `git push --force-with-lease` — history rewrites require explicit user consent, not agent action
- `git push origin <feature>:master` — pushing a feature branch onto a protected destination bypasses review

These are blocked at the tool layer by `.claude/hooks/block-protected-push.sh`. If you see the block, open a PR instead — or ask the user to run the push themselves if they have a real emergency reason.
