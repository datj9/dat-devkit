# Workflow: audit

Full-codebase OWASP security audit + dependency vulnerability scan.

## When to use

User says: "security audit", "OWASP scan", "check for vulnerabilities", "is this codebase secure", "scan dependencies for CVEs".

This is a heavier workflow than the per-diff `review` — expect it to take several minutes and consume meaningful tokens.

## Prerequisites

- Clean working tree (or at least no in-progress security-sensitive edits).
- Dependency manifest committed (`package.json` + lockfile, `pyproject.toml` + lockfile, etc.).

## Steps

### 1. Dispatch the security agent (full-codebase scope)

```python
security_brief = open(".hermes/agents/security.md").read()
delegate_task(
    goal="Full-codebase OWASP audit + dependency CVE scan. Write findings to .devkit/security-audit.md.",
    context=f"{security_brief}\n\n### Scope: full-codebase",
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## AUDIT COMPLETE`.

### 2. Triage with the user

Read `.devkit/security-audit.md`. Output:
- Verdict
- Counts by severity (CRITICAL / HIGH / MEDIUM)
- CRITICAL findings inline (full text)
- HIGH findings: title + file:line (link to report for full text)
- Dependency scan summary (CVE counts, top 3 packages)

Ask: "Triage one-by-one, batch-fix in a new branch, or just leave the report?"

### 3. Fix in a dedicated branch (only on user request)

If the user asks for fixes, do NOT mix them into the current branch. Create a `fix/security-audit-YYYYMMDD` branch and dispatch the coder agent with the audit findings as input:

```python
coder_brief = open(".hermes/agents/coder.md").read()
audit_md = open(".devkit/security-audit.md").read()
delegate_task(
    goal="Fix the CRITICAL and HIGH findings in .devkit/security-audit.md.",
    context=f"{coder_brief}\n\n### Audit findings\n{audit_md}",
    toolsets=["terminal", "file", "search"],
)
```

Each fix gets its own commit. Re-run the security agent on the resulting diff to verify the findings are closed.

### 4. Wrap up

Summarise: total findings, fixed, deferred, deferred-with-rationale. If anything's BLOCKED, recommend not deploying until resolved.
