#!/bin/bash
# Fires on session end. Prints a pre-PR checklist if there are unpushed commits.

if ! git rev-parse --git-dir &>/dev/null; then
  exit 0
fi

AHEAD=$(git rev-list --count "@{u}..HEAD" 2>/dev/null || echo "0")

if [ "$AHEAD" -eq 0 ]; then
  exit 0
fi

echo ""
echo "================================================"
echo "dat-devkit — pre-PR checklist"
echo "================================================"
echo "  Branch: $(git branch --show-current)"
echo "  Commits ahead: $AHEAD"
echo ""
echo "Before opening a PR:"
echo "  [ ] Self-tested locally"
echo "  [ ] Ran /review on the diff"
echo "  [ ] Tests pass (CI green)"
echo "  [ ] Commit messages are conventional (feat/fix/docs/...)"
echo "  [ ] Security check if touching auth, secrets, or external data"
echo ""
echo "Open the PR:"
echo "  gh pr create        (or run the /pr skill)"
echo "================================================"
echo ""
exit 0
