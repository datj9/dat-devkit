#!/usr/bin/env bash
# Shared helpers for dat-devkit Hermes git hooks. Sourced, not executed.
#
# Conventions:
#   - DEVKIT_REPO_ROOT  — absolute path to the project root (caller sets it).
#   - DEVKIT_PLAN_JSON  — path to .hermes/devkit-plan.json (caller sets it).
#   - jq required for config parsing; if missing, hooks fail-OPEN with a warning.
#
# Provides:
#   devkit_have_jq             → 0 if jq available, 1 otherwise.
#   devkit_jq_get <jq-filter>  → echo jq result on DEVKIT_PLAN_JSON, empty on missing.
#   devkit_hook_log <hook> <verdict> <reason>
#                              → append JSONL to .hermes/.devkit/hook-log.jsonl, capped at 500.
#   devkit_warn <msg>          → echo a yellow warning to stderr.
#   devkit_fail <msg>          → echo a red error to stderr.

devkit_have_jq() {
  command -v jq >/dev/null 2>&1
}

devkit_jq_get() {
  local filter="$1"
  [ -f "$DEVKIT_PLAN_JSON" ] || { echo ""; return 0; }
  devkit_have_jq || { echo ""; return 0; }
  jq -r "$filter // empty" "$DEVKIT_PLAN_JSON" 2>/dev/null
}

devkit_hook_log() {
  devkit_have_jq || return 0
  local hook="$1" verdict="$2" reason="$3"
  local file="$DEVKIT_REPO_ROOT/.hermes/.devkit/hook-log.jsonl"
  local dir="${file%/*}"
  mkdir -p "$dir" 2>/dev/null || return 0
  jq -nc \
    --arg ts "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" \
    --arg hook "$hook" \
    --arg verdict "$verdict" \
    --arg reason "$reason" \
    '{ts:$ts, hook:$hook, verdict:$verdict, reason:$reason}' \
    >> "$file" 2>/dev/null || return 0
  if [ -f "$file" ]; then
    tail -n 500 "$file" > "$file.tmp" 2>/dev/null && mv "$file.tmp" "$file" 2>/dev/null || true
  fi
}

devkit_warn() {
  printf '\033[33m[devkit] %s\033[0m\n' "$*" >&2
}

devkit_fail() {
  printf '\033[31m[devkit] %s\033[0m\n' "$*" >&2
}

# Resolve repo root + plan json into the shell that sourced us.
devkit_init() {
  DEVKIT_REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)"
  if [ -z "$DEVKIT_REPO_ROOT" ]; then
    devkit_fail "not inside a git repository — hook bailing"
    exit 0
  fi
  DEVKIT_PLAN_JSON="$DEVKIT_REPO_ROOT/.hermes/devkit-plan.json"
  export DEVKIT_REPO_ROOT DEVKIT_PLAN_JSON
}
