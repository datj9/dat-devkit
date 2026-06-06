#!/bin/bash
# PostToolUse hook — fires after Write|Edit on .graphql / .gql files.
# Reminds the agent to regenerate GraphQL types with graphql-codegen.

if ! command -v jq &>/dev/null; then
  exit 0
fi

PAYLOAD=$(cat)
FILE=$(echo "$PAYLOAD" | jq -r '.tool_input.file_path // .tool_input.path // ""' 2>/dev/null)

if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
  exit 0
fi

EXT="${FILE##*.}"

# Only act on .gql / .graphql files
case "$EXT" in
  gql|graphql) ;;
  *) exit 0 ;;
esac

# Only nudge if this project actually uses graphql-codegen.
PROJECT_ROOT=$(git -C "$(dirname "$FILE")" rev-parse --show-toplevel 2>/dev/null || echo "")
HAS_CODEGEN=""
if [ -n "$PROJECT_ROOT" ]; then
  HAS_CODEGEN=$(find "$PROJECT_ROOT" -maxdepth 2 \
    \( -name "codegen.ts" -o -name "codegen.yml" -o -name "codegen.yaml" -o -name ".graphqlrc*" \) \
    -not -path "*/node_modules/*" 2>/dev/null | head -1)
fi

echo "GraphQL schema/operation changed: $FILE"
echo ""
echo "Checklist:"
echo "  1. Run your codegen script to regenerate typed output"
echo "     (e.g. \`npm run codegen\` / \`yarn codegen\` / \`pnpm codegen\`)"
echo "  2. Commit the regenerated files alongside this change"

if [ -n "$HAS_CODEGEN" ]; then
  echo ""
  echo "  Detected codegen config: $HAS_CODEGEN"
fi

exit 0
