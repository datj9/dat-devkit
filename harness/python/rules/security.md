# Python Security

> Extends ../common/rules/security.md

## SQL & Data Access

- Use an ORM or parameterized queries — **never** build SQL by string
  concatenation or f-strings with user input.
- Correct: `cursor.execute("SELECT * FROM users WHERE id = %s", (user_id,))`
- Wrong: `cursor.execute(f"SELECT * FROM users WHERE id = {user_id}")`
- With SQLAlchemy, pass bound parameters (`text(...).bindparams(...)` or the ORM
  query API) rather than interpolating values into the statement.

## Input Validation

- Validate ALL data crossing a trust boundary with **Pydantic v2** at the API
  boundary (request bodies, query params, external payloads, config).
- Reject unknown fields (`extra="forbid"`).
- Server-side validation is mandatory regardless of client-side checks.

## Secrets & Configuration

- Load secrets from environment variables via `pydantic-settings`
  (`get_settings()`), never hardcode them in source.
- Validate that required secrets are present at startup — fail fast if missing.
- Keep `.env` out of version control; commit a `.env.example` template instead.

## Authentication & Authorization

- All endpoints require authentication unless explicitly public.
- JWT: verify the signature — never decode without verification.
- Hash passwords with a strong algorithm (e.g. `bcrypt`/`argon2`); never store
  plaintext.
- Apply rate limiting on public endpoints.
- Return 401 for unauthenticated, 403 for unauthorized.

## Safe Execution

- Never pass user input to `subprocess` with `shell=True`; use an argument list.
- Never `eval()` / `exec()` untrusted input.
- Use `defusedxml` (or equivalent) when parsing untrusted XML.

## Logging

- Never log full request bodies or secrets — redact PII and credentials.
- Log auth events with timestamp, user ID, action, and source IP.

## Dependency Security

- Run `pip-audit` before merging to the default branch.
- No HIGH or CRITICAL vulnerabilities in dependencies.
