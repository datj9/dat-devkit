# Security — OWASP Top 10 & Best Practices

## Mandatory Checks Before Every Commit
- [ ] No hardcoded secrets (API keys, passwords, tokens, private keys)
- [ ] All user inputs validated at system boundaries
- [ ] SQL: parameterized queries only — no string concatenation
- [ ] Every endpoint has authentication/authorization verified
- [ ] Error messages do not leak: stack traces, paths, PII, DB details
- [ ] Sensitive data not written to logs
- [ ] Rate limiting considered for public-facing endpoints

## OWASP Top 10 Focus

| Risk | Requirement |
|------|-------------|
| Injection | Parameterized queries / prepared statements; never string-concat SQL or shell commands |
| Broken Access Control | Enforce authorization on every protected route; principle of least privilege |
| Identification & Auth Failures | Validate JWT/session on all protected routes; never skip signature verification |
| Cryptographic Failures | Encrypt sensitive data at rest and in transit (HTTPS always); no homegrown crypto |
| Security Logging Failures | Audit trail for data-modification events; never log secrets or PII |
| SSRF / XSS / CSRF | Validate and sanitize all external input; escape output; CSRF tokens on state-changing requests |

## Audit Trail
Log for every data modification: timestamp, user id, action, resource id.
Logs must be retained and not deletable by the application.

## Secret Management
- NEVER hardcode secrets in source code
- Use environment variables; validate required secrets at startup
- Rotate any exposed secret immediately
- Add `.env` to `.gitignore` before the first commit
