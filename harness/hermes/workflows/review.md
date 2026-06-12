# Workflow: review

Structured code review of the current diff or a GitHub PR.

## When to use

- User says: "review my diff", "review this PR", "review #142", "what do you think of these changes".
- Pre-merge sanity check before opening or merging a PR.
- After running the `feature` or `bugfix` workflow and skipping the embedded review step.

## Steps

### 1. Determine the diff scope

Ask the user (or infer):
- Uncommitted working-tree diff? → `git diff`
- Current branch vs `master`/`main`? → `git diff origin/master...HEAD`
- A specific PR? → ask for `<number|url>`, use `gh pr diff <ref>`
- A range? → `git diff <from>..<to>`

### 2. Dispatch the reviewer

```python
reviewer_brief = open(".hermes/agents/reviewer.md").read()
delegate_task(
    goal=f"Review the diff at {diff_scope}. Write findings to .devkit/review.md.",
    context=reviewer_brief,
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## REVIEW COMPLETE`.

### 3. Auto-escalate to security if needed

If the diff touches any of:
- Authentication or authorization code (login, session, JWT, OAuth, RBAC, ACLs)
- Secret handling (env vars, key management, encryption)
- External input boundaries (HTTP handlers, file upload, CLI parsers, message queues)
- SQL or any data store query
- PII handling (email addresses, phone numbers, names, government IDs)

...then ALSO run the `security` agent on the same scope:

```python
security_brief = open(".hermes/agents/security.md").read()
delegate_task(
    goal=f"Per-diff OWASP audit of {diff_scope}. Write findings to .devkit/security-audit.md.",
    context=f"{security_brief}\n\n### Scope: per-diff",
    toolsets=["terminal", "file", "search"],
)
```

### 4. Present findings — DO NOT FIX UNLESS ASKED

Output a tight summary of:
- Verdict (APPROVED / NEEDS FIXES / BLOCKED)
- Counts by severity (CRITICAL, HIGH, MEDIUM)
- Top 3 findings inline, rest by reference to `.devkit/review.md` / `.devkit/security-audit.md`

Then ask: "Want me to fix these, or just leave the report?" — only edit code if the user explicitly says yes.
