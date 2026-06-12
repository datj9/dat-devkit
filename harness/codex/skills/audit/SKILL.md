---
name: audit
description: Runs an OWASP Top 10 security audit (access control, cryptographic failures, injection, insecure design, misconfiguration, vulnerable components, auth failures, data integrity, logging failures, SSRF) and a dependency CVE scan against the project's package manager, then writes a PASS/FAIL report to .devkit/security-audit.md and optionally posts findings to a GitHub PR. Use when the user says "audit", "security audit", "OWASP", "compliance check", "scan dependencies", "check for vulnerabilities", or before merging.
---

# Audit Workflow

Run an OWASP Top 10 review and a package vulnerability scan.

> GitHub access: follow [`_shared/github-access.md`](../_shared/github-access.md).

> Codex note: state lives in `.devkit/`. No `devkit-state.sh` binary — bump
> `.devkit/state.json` between phases.

## Step 1 — Determine scope

- GitHub PR (number or URL) provided: fetch the diff with `gh pr diff <number|url>`.
- No PR given: use the local diff, or scan the entire project.

Initialize state:
```bash
mkdir -p .devkit
SLUG="<pr-number-or-slug>"
cat > .devkit/state.json <<JSON
{
  "workflow": "audit",
  "slug": "$SLUG",
  "current_step": 1,
  "steps": ["security", "complete"]
}
JSON
```

## Step 2 — Security

Run the audit yourself in this session:
- OWASP Top 10 checks: access control, cryptographic failures, injection,
  insecure design, misconfiguration, vulnerable components, auth failures,
  data integrity, logging failures, SSRF
- Dependency vulnerability scan: `npm audit` (Node) or `pip-audit` (Python)
- Write the report to `.devkit/security-audit.md` with findings and a
  `PASS/FAIL` verdict

Print `## AUDIT COMPLETE`. Bump `current_step` to 2.

## Step 3 — Complete

```bash
cat > .devkit/state.json <<JSON
{ "workflow": "audit", "slug": "$SLUG", "status": "complete" }
JSON
```
Print the audit summary and overall PASS/FAIL verdict.

If a PR was provided, offer to post the audit:
- `gh pr comment <number|url> --body "<audit summary>"`
