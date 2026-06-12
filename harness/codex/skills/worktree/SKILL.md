---
name: worktree
description: Creates a git worktree for parallel work on a branch and installs the dat-devkit harness into it so the new worktree behaves like the main checkout — while keeping each worktree's workflow state isolated. Also syncs an existing worktree. Use when the user says "make a worktree", "work on this in parallel", "spin up a worktree for X", "my worktree has no skills", or "sync my worktree".
---

# Worktree

A new git worktree starts with **no harness directory** (`.codex/` here), so skills and
shared docs don't load there. This skill creates the worktree and copies the harness into
it with the right excludes, keeping each worktree's workflow state isolated.

> Codex note: the Codex target has no `bin/` — there's no `devkit-worktree.sh`. Use raw
> `git worktree` + a scoped `rsync`, as below.

## Workflow

1. **Confirm intent.** Get the worktree path and branch. Place worktrees as a sibling of
   the repo (`../<repo>-<feature>`) unless told otherwise. Name the branch per the
   project's conventions.

2. **Resolve the main checkout** (source of truth for the harness):
   ```bash
   MAIN="$(dirname "$(git rev-parse --git-common-dir)")"
   ```

3. **Create the worktree:**
   ```bash
   git worktree add -b <type>/<slug> <path>
   ```

4. **Copy the harness in, excluding nested worktrees and per-worktree state:**
   ```bash
   rsync -a --exclude 'worktrees/' --exclude '.devkit/' "$MAIN/.codex/" "<path>/.codex/"
   ```
   (Adjust `.codex` → `.gemini` on the Gemini target.)

5. **Tell the user to open the agent in the new worktree.** Skills load there next session.
   Any `/feature` or `/bugfix` run keeps its own `.devkit/` state, isolated per worktree.

## Notes

- **Don't `cp -r` the whole harness dir by hand** — it drags `worktrees/` and other
  worktrees' `.devkit/` state in. The `rsync` excludes above prevent that.
- **Don't symlink** the harness dir — keep per-worktree state isolated.
- After upgrading the devkit in the main checkout, re-run the `rsync` (step 4) for each
  active worktree so they pick up new skills.

## Out of scope

- Removing worktrees — use `git worktree remove <path>` directly.
- Branch/PR mechanics once you're working in the worktree — that's `/pr`.
