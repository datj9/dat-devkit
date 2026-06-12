---
name: worktree
description: Creates a git worktree for parallel work on a branch and installs the dat-devkit harness (rules, hooks, skills, agents, settings) into it so the new worktree behaves exactly like the main checkout — while keeping each worktree's workflow state isolated. Also syncs an existing worktree or re-syncs all of them after a devkit upgrade. Use when the user says "make a worktree", "work on this in parallel", "spin up a worktree for X", "my worktree has no skills/hooks", or "sync my worktrees".
version: 1.0.0
author: Dat
---

# Worktree

A new git worktree starts with **no `.claude/`**, so the harness doesn't load there. This
skill creates the worktree and installs the harness into it correctly — the right files,
the right excludes, workflow state kept per-worktree.

> Background and the don't-symlink rationale: [`../../rules/worktree.md`](../../rules/worktree.md).

## The helper does the work

All operations go through `${CLAUDE_PROJECT_DIR}/.claude/bin/devkit-worktree.sh`. It
resolves the main checkout (`git rev-parse --git-common-dir`) as the source of truth and
rsyncs its `.claude/` into the target, excluding `worktrees/` and `.devkit/` state.

## Workflow

1. **Confirm intent.** Get the worktree path and branch. Conventionally place worktrees as
   a sibling of the repo (`../<repo>-<feature>`) or under `.claude/worktrees/<name>` — ask
   if unspecified. Pick a branch name following the project's `git_workflow.branch_types`
   (see `.claude/devkit-plan.json`).

2. **Create + install in one step:**
   ```bash
   "${CLAUDE_PROJECT_DIR}/.claude/bin/devkit-worktree.sh" add <path> -b <type>/<slug>
   ```
   This runs `git worktree add` and then syncs `.claude/` into the new worktree.

3. **For an existing worktree** that's missing the harness:
   ```bash
   "${CLAUDE_PROJECT_DIR}/.claude/bin/devkit-worktree.sh" sync <path>
   ```

4. **After upgrading the devkit** in the main checkout, refresh every worktree:
   ```bash
   "${CLAUDE_PROJECT_DIR}/.claude/bin/devkit-worktree.sh" sync-all
   ```

5. **Inspect** which worktrees have the harness:
   ```bash
   "${CLAUDE_PROJECT_DIR}/.claude/bin/devkit-worktree.sh" list
   ```

6. **Tell the user to open Claude Code in the new worktree.** Hooks and skills load on the
   next session there. Any `/feature` or `/bugfix` run inside it keeps its own `.devkit/`
   state, isolated from the main checkout and other worktrees.

## Notes

- **Don't `cp -r .claude` by hand** — it drags `worktrees/` and other worktrees' `.devkit/`
  state in. The helper excludes both.
- **Don't symlink `.claude/`** — hook logs under `.claude/.devkit/` must stay per-worktree.
- This is the `claude` target. On `codex`/`gemini` there's no `bin/`; the codex variant of
  this skill falls back to raw `git worktree add` + a scoped `rsync`.

## Out of scope

- Removing worktrees — use `git worktree remove <path>` directly.
- Branch/PR mechanics once you're working in the worktree — that's `/pr`.
