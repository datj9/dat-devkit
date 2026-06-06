---
name: gitlab-pr
description: Creates a GitLab merge request from the current branch using the glab CLI (or a GitLab MCP server). Use when the user says "open a GitLab MR", "create a merge request", "raise an MR on GitLab", or works in a GitLab-hosted repo. Optional plugin — requires glab.
version: 1.0.0
author: dat-devkit (optional plugin)
---

# GitLab MR

> **Optional plugin.** This skill is only available when the `gitlab` plugin is
> installed (`install.sh --with gitlab`). It requires the **glab CLI**
> (authenticated via `glab auth login`) or a configured GitLab MCP server. The
> default dat-devkit is GitHub-native and uses `gh` instead.

## Workflow

1. **Confirm prerequisites.** Check `glab` is available and authenticated:
   ```bash
   command -v glab && glab auth status
   ```
   If missing, tell the user to install and authenticate `glab` (or enable a
   GitLab MCP server) — do not fall back to `gh`, which targets GitHub.

2. **Verify the branch.** Ensure work is committed and the branch is pushed:
   ```bash
   git push -u origin "$(git branch --show-current)"
   ```
   Never push directly to a protected branch — open an MR from a feature branch.

3. **Draft the MR description** from the full branch diff against the default
   branch (`git diff <default>...HEAD`): summary of changes + a short test plan.

4. **Create the MR:**
   ```bash
   glab mr create \
     --source-branch "$(git branch --show-current)" \
     --title "<summary>" \
     --description "<generated description>" \
     --remove-source-branch=false
   ```

5. **Report the MR URL** back to the user.

## Notes

- Title and description format follow the project's own conventions — read the
  repo's contributing guide if present.
- Keep one logical change per MR; squash on merge if the project prefers it.
- This skill does not approve or merge — that stays a human decision.
