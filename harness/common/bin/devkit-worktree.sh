#!/usr/bin/env bash
# devkit-worktree.sh — make dat-devkit work inside git worktrees.
#
# A freshly-created worktree has no `.claude/`, so the harness (rules, hooks,
# skills, agents, settings) doesn't load. This script copies the harness from
# the MAIN checkout into a worktree, with the right excludes, so every worktree
# behaves like the main checkout — while keeping per-worktree state isolated.
#
# Usage:
#   devkit-worktree.sh add  <path> [<branch>] [--base <ref>]
#       git worktree add the path (creating <branch> if given), then sync .claude/.
#   devkit-worktree.sh sync [<path>]
#       Copy .claude/ from the main checkout into <path> (default: cwd's worktree).
#       Run after creating a worktree by hand, or after upgrading the devkit.
#   devkit-worktree.sh sync-all
#       Sync every worktree of this repo.
#   devkit-worktree.sh list
#       List worktrees and whether each has .claude/ installed.
#
# Safe to re-run. Never copies worktrees/ or per-worktree state back in.
set -euo pipefail

# ── Resolve the main checkout (where .git lives as a real directory) ────────
# In a worktree, `.git` is a file and `git-common-dir` points at the main
# repo's .git; its parent is the main working tree that holds the source .claude/.
main_worktree() {
  local common
  common="$(git rev-parse --git-common-dir 2>/dev/null)" || return 1
  # Make absolute (git may print a relative path like ".git").
  case "$common" in
    /*) : ;;
    *)  common="$(cd "$(dirname "$common")" && pwd)/$(basename "$common")" ;;
  esac
  dirname "$common"
}

repo_root() { git rev-parse --show-toplevel 2>/dev/null; }

die() { printf 'devkit-worktree: %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || die "git not found"
command -v rsync >/dev/null 2>&1 || die "rsync not found"
git rev-parse --git-dir >/dev/null 2>&1 || die "not inside a git repository"

MAIN="$(main_worktree)" || die "could not resolve the main checkout"
SRC="$MAIN/.claude"

# Excludes shared by every sync:
#   worktrees/        — never recurse worktree dirs back into a worktree
#   .devkit/          — workflow STATE lives in the worktree CWD, stays per-worktree
#   .claude/.devkit/  — hook logs, isolated per worktree
RSYNC_EXCLUDES=(
  --exclude 'worktrees/'
  --exclude '.devkit/'
)

sync_one() {
  local dest_root="$1"
  [ -d "$dest_root" ] || die "worktree path does not exist: $dest_root"
  [ -d "$SRC" ] || die "main checkout has no .claude/ — run install.sh in $MAIN first"

  # Don't sync onto the main checkout itself.
  if [ "$(cd "$dest_root" && pwd)" = "$(cd "$MAIN" && pwd)" ]; then
    printf '· %s is the main checkout — nothing to sync\n' "$dest_root"
    return 0
  fi

  mkdir -p "$dest_root/.claude"
  # Preserve each worktree's own hook logs: exclude .claude/.devkit/ from delete.
  rsync -a "${RSYNC_EXCLUDES[@]}" --exclude '.devkit/' "$SRC/" "$dest_root/.claude/"
  printf '✓ synced .claude/ -> %s/.claude/\n' "$dest_root"
}

cmd_add() {
  local path="" branch="" base=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --base) base="$2"; shift 2 ;;
      -b|--branch) branch="$2"; shift 2 ;;
      *) if [ -z "$path" ]; then path="$1"
         elif [ -z "$branch" ]; then branch="$1"
         fi; shift ;;
    esac
  done
  [ -n "$path" ] || die "usage: devkit-worktree.sh add <path> [<branch>] [--base <ref>]"

  if [ -n "$branch" ]; then
    if [ -n "$base" ]; then
      git worktree add -b "$branch" "$path" "$base"
    else
      git worktree add -b "$branch" "$path"
    fi
  else
    git worktree add "$path"
  fi

  sync_one "$path"
  printf '\nWorktree ready. cd %s and open Claude Code — the harness will load.\n' "$path"
}

cmd_sync() {
  local path="${1:-$(repo_root)}"
  sync_one "$path"
}

cmd_sync_all() {
  git worktree list --porcelain \
    | awk '/^worktree /{print substr($0,10)}' \
    | while IFS= read -r wt; do
        sync_one "$wt" || true
      done
}

cmd_list() {
  printf '%-50s %-10s %s\n' "WORKTREE" "BRANCH" ".claude/"
  git worktree list --porcelain | awk '
    /^worktree /{wt=substr($0,10)}
    /^branch /{br=substr($0,8); sub(/^refs\/heads\//,"",br)}
    /^detached/{br="(detached)"}
    /^$/{ if (wt!="") { print wt "\t" br; wt=""; br="" } }
    END{ if (wt!="") print wt "\t" br }
  ' | while IFS=$'\t' read -r wt br; do
        marker="—"
        [ -d "$wt/.claude" ] && marker="yes"
        [ "$(cd "$wt" && pwd)" = "$(cd "$MAIN" && pwd)" ] && marker="main"
        printf '%-50s %-10s %s\n' "$wt" "${br:-?}" "$marker"
      done
}

cmd="${1:-}"
shift || true
case "$cmd" in
  add)       cmd_add "$@" ;;
  sync)      cmd_sync "$@" ;;
  sync-all)  cmd_sync_all ;;
  list)      cmd_list ;;
  *)         die "usage: devkit-worktree.sh {add|sync|sync-all|list}" ;;
esac
