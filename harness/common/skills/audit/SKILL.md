---
name: audit
description: Runs an OWASP Top 10 security audit (access control, cryptographic failures, injection, insecure design, misconfiguration, vulnerable components, auth failures, data integrity, logging failures, SSRF) and a dependency CVE scan against the project's package manager, then writes a PASS/FAIL report to .devkit/security-audit.md and optionally posts findings to a GitHub PR. Use when the user says "audit", "security audit", "OWASP", "compliance check", "scan dependencies", "check for vulnerabilities", or before merging.
version: 1.0.0
author: Dat
disable-model-invocation: true
---

# Audit Workflow

Run an OWASP Top 10 review and a package vulnerability scan.

> GitHub access: follow [`_shared/github-access.md`](../_shared/github-access.md).

## Step 1 — Determine scope

- GitHub PR (number or URL) provided: fetch the diff with `gh pr diff <number|url>`.
- No PR given: use the local diff, or scan the entire project.

Initialize state:
```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" init audit <pr-number-or-slug>
```

## Step 2 — Security agent (haiku)

Dispatch the Security agent (`agents/security.md`):
- Runs both the OWASP Top 10 checks AND the dependency vulnerability scan.
- Prompt: "Audit the code changes. Run both the OWASP Top 10 review and the dependency scan. Write to `.devkit/security-audit.md`."

Wait for `## AUDIT COMPLETE`, then:
```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" advance
```

## Step 3 — Complete

```bash
"${CLAUDE_PLUGIN_ROOT}/bin/devkit-state.sh" complete
```
Print the audit summary and overall PASS/FAIL verdict.

If a PR was provided, offer to post the audit:
- `gh pr comment <number|url> --body "<audit summary>"`
