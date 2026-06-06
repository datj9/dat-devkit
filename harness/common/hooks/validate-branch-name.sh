#!/bin/bash
# Enforces configurable branch naming.
#
# GitHub-native, ticket-OPTIONAL by default:
#   <type>/<short-kebab-desc>   e.g. feat/add-oauth, fix/null-crash
#   <type>/<ticket>             e.g. feat/GH-42      (also accepted)
#
# Set git_workflow.ticket_required = true in .claude/devkit-plan.json to
# require a ticket id matching git_workflow.ticket_pattern.

if ! command -v jq &>/dev/null; then
  echo "Warning: jq not installed — branch name validation skipped. Install jq to enable this check." >&2
  exit 0
fi

PAYLOAD=$(cat)
COMMAND=$(echo "$PAYLOAD" | jq -r '.tool_input.command // ""' 2>/dev/null)

if ! echo "$COMMAND" | grep -qE "git (checkout -b|switch -c)"; then
  exit 0
fi

BRANCH=$(echo "$COMMAND" | grep -oE "(checkout -b|switch -c)\s+\S+" | awk '{print $NF}')

if [ -z "$BRANCH" ]; then
  exit 0
fi

CONFIG_PATH="${CLAUDE_PROJECT_DIR:-$(pwd)}/.claude/devkit-plan.json"
DEFAULT_BRANCH_TYPES="feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert|hotfix"
DEFAULT_TICKET_PATTERN="[A-Z]+-[0-9]+"
DEFAULT_BRANCH_EXAMPLES="feat/add-oauth, fix/null-crash, feat/GH-42"
DEFAULT_PREFIX_DOC="Ticket id is optional. When used, format it like GH-42. See: .claude/rules/git-workflow.md"
DEFAULT_TICKET_REQUIRED="false"

BRANCH_TYPES="$DEFAULT_BRANCH_TYPES"
TICKET_PATTERN="$DEFAULT_TICKET_PATTERN"
BRANCH_EXAMPLES="$DEFAULT_BRANCH_EXAMPLES"
PREFIX_DOC="$DEFAULT_PREFIX_DOC"
TICKET_REQUIRED="$DEFAULT_TICKET_REQUIRED"

if [ -f "$CONFIG_PATH" ]; then
  if ! jq -e . "$CONFIG_PATH" >/dev/null 2>&1; then
    echo "Invalid git workflow config: $CONFIG_PATH"
    echo "Fix .claude/devkit-plan.json before creating branches."
    exit 1
  fi

  CONFIG_BRANCH_TYPES=$(jq -r '(.git_workflow.branch_types // []) | map(select(type == "string" and test("^[A-Za-z0-9_-]+$"))) | join("|")' "$CONFIG_PATH")
  INVALID_BRANCH_TYPES=$(jq -r '(.git_workflow.branch_types // []) | map(select(type != "string" or (test("^[A-Za-z0-9_-]+$") | not))) | join(", ")' "$CONFIG_PATH")
  CONFIG_TICKET_PATTERN=$(jq -r '.git_workflow.ticket_pattern // empty' "$CONFIG_PATH")
  CONFIG_BRANCH_EXAMPLES=$(jq -r '(.git_workflow.branch_examples // []) | map(select(type == "string" and length > 0)) | join(", ")' "$CONFIG_PATH")
  CONFIG_PREFIX_DOC=$(jq -r '.git_workflow.ticket_prefixes_doc // empty' "$CONFIG_PATH")
  CONFIG_TICKET_REQUIRED=$(jq -r 'if .git_workflow.ticket_required == true then "true" elif .git_workflow.ticket_required == false then "false" else empty end' "$CONFIG_PATH")

  if [ -n "$INVALID_BRANCH_TYPES" ]; then
    echo "Invalid branch types in .claude/devkit-plan.json: $INVALID_BRANCH_TYPES"
    echo "Branch types may only contain letters, numbers, underscores, and hyphens."
    exit 1
  fi

  [ -n "$CONFIG_BRANCH_TYPES" ] && BRANCH_TYPES="$CONFIG_BRANCH_TYPES"
  [ -n "$CONFIG_TICKET_PATTERN" ] && TICKET_PATTERN="$CONFIG_TICKET_PATTERN"
  [ -n "$CONFIG_BRANCH_EXAMPLES" ] && BRANCH_EXAMPLES="$CONFIG_BRANCH_EXAMPLES"
  [ -n "$CONFIG_PREFIX_DOC" ] && PREFIX_DOC="$CONFIG_PREFIX_DOC"
  [ -n "$CONFIG_TICKET_REQUIRED" ] && TICKET_REQUIRED="$CONFIG_TICKET_REQUIRED"
fi

if [ "$TICKET_REQUIRED" = "true" ]; then
  # Ticket mandatory: <type>/<ticket>
  PATTERN="^($BRANCH_TYPES)/($TICKET_PATTERN)$"
  REQUIRED_DESC="<type>/<ticket-id>"
else
  # Ticket optional: <type>/<kebab-or-ticket> (allow uppercase so ticket
  # ids like GH-42 pass alongside kebab-case descriptions)
  PATTERN="^($BRANCH_TYPES)/[A-Za-z0-9][A-Za-z0-9._/-]*$"
  REQUIRED_DESC="<type>/<short-kebab-desc> (or <type>/<ticket-id>)"
fi

echo "" | grep -qE "$PATTERN" >/dev/null 2>&1
GREP_RC=$?
if [ "$GREP_RC" -gt 1 ]; then
  echo "Invalid branch pattern derived from .claude/devkit-plan.json"
  echo "Check git_workflow.branch_types / ticket_pattern."
  exit 1
fi

if ! echo "$BRANCH" | grep -qE "$PATTERN"; then
  echo "Invalid branch name: '$BRANCH'"
  echo "Required: $REQUIRED_DESC"
  if [ "$TICKET_REQUIRED" = "true" ]; then
    echo "Ticket pattern: $TICKET_PATTERN"
  fi
  echo "Examples: $BRANCH_EXAMPLES"
  echo "Valid types: $(echo "$BRANCH_TYPES" | tr '|' ', ')"
  echo "Tickets: $PREFIX_DOC"
  echo "Edit .claude/devkit-plan.json git_workflow to customize."
  echo "See: .claude/rules/git-workflow.md"
  exit 1
fi

echo "Branch '$BRANCH' is valid."
exit 0
