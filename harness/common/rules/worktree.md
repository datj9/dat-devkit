# Worktree Hygiene

A freshly-created git worktree has **no `.claude/`**, so none of the harness (rules,
hooks, skills, agents, settings) loads there until it's copied in. The devkit ships a
helper that does this correctly — use it instead of copying by hand.

## Create or sync a worktree

```bash
# Create a worktree on a new branch AND install the harness into it:
.claude/bin/devkit-worktree.sh add ../my-feature -b feature/my-feature

# Already created a worktree by hand? Install the harness into it:
.claude/bin/devkit-worktree.sh sync ../my-feature

# Re-sync every worktree (e.g. after upgrading the devkit in the main checkout):
.claude/bin/devkit-worktree.sh sync-all

# See which worktrees have the harness installed:
.claude/bin/devkit-worktree.sh list
```

The `/worktree` skill wraps this — say "make a worktree for X" and the agent runs it.

The helper resolves the **main checkout** via `git rev-parse --git-common-dir` and copies
its `.claude/` into the worktree, **excluding** `worktrees/` (never recurse worktree state
back in) and `.devkit/` (workflow state — see below). It's safe to re-run.

## When to run

- Right after `git worktree add` — or just use `devkit-worktree.sh add`, which does both.
- The first time you enter a worktree that has no `.claude/` yet.
- After installing or upgrading the devkit in the main checkout — `sync-all` so every
  active worktree picks up the new rules/hooks/skills.

## What this gives you

- Hooks (branch/commit validation, pre-push tests, secret scan) fire inside the worktree
  exactly as in the main checkout. They use `git rev-parse --git-dir`, which resolves
  correctly through a worktree's `.git` *file*.
- Skills and slash commands resolve.
- `devkit-plan.json` (statusline budgets, ticket-format config) is shared.

## What stays isolated per worktree

- **`.devkit/`** — `/feature` and `/bugfix` workflow STATE lives in the worktree's CWD, so
  two worktrees can run independent workflows without clobbering each other. The helper
  never copies it between worktrees.
- **`.claude/.devkit/` hook logs** — each worktree keeps its own.

## Don't

- **Don't symlink `.claude/`.** Claude Code resolves hook paths relative to
  `$CLAUDE_PROJECT_DIR`, and hooks write logs under `.claude/.devkit/` — you want those
  isolated per worktree, not shared through a symlink.
- **Don't hand-copy with a bare `cp -r`** — you'll drag `worktrees/` and another
  worktree's `.devkit/` state in with it. Use the helper, which excludes both.
