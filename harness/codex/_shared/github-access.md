# GitHub Access — Shared Reference (Codex)

Use this whenever a Codex skill needs to read or write GitHub data (PR metadata, diffs, comments, reviews). This devkit is GitHub-only and uses the `gh` CLI.

## Step 1 — Confirm `gh` is authenticated

```bash
gh auth status
```

- If it reports a logged-in account, you're ready — use `gh` commands directly.
- If it errors or says "not logged in", tell the user to run `gh auth login`
  (or set `GH_TOKEN` in their environment). Do not attempt to store tokens yourself.

## Step 2 — Common operations

```bash
# Default branch of the current repo
gh repo view --json defaultBranchRef --jq .defaultBranchRef.name

# PR metadata (base branch matters for diffs and reviews)
gh pr view <number|url> --json number,title,baseRefName,headRefName,url

# PR diff
gh pr diff <number|url>

# Create a PR
gh pr create --title "<title>" --body "<body>" --base <default-branch>

# Comment on a PR (general note)
gh pr comment <number|url> --body "<comment>"

# Submit a review (approve / request changes / comment)
gh pr review <number|url> --comment --body "<findings>"
```

## Step 3 — API fallback

When a `gh` subcommand doesn't cover what you need, drop to the REST API via
`gh api` — it reuses the same authentication:

```bash
# Example: list review comments on a PR
gh api repos/{owner}/{repo}/pulls/<number>/comments

# Example: post an inline review comment anchored to a line
gh api repos/{owner}/{repo}/pulls/<number>/comments \
  -f body="<comment>" -f commit_id="<sha>" -f path="<file>" -F line=<n> -f side=RIGHT
```

Resolve `{owner}/{repo}` with `gh repo view --json nameWithOwner --jq .nameWithOwner`.
