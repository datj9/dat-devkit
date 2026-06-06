# TypeScript Security

> Extends ../common/rules/security.md

## XSS Prevention (React / Next.js)

- Never render user-provided HTML without sanitizing first (DOMPurify).
- React's `dangerouslySetInnerHTML` must never receive unsanitized content.
- Never construct URLs, `src`, or `href` attributes from raw user input without
  validation — reject non-`https:` and `javascript:` schemes.

## No Dynamic Code Execution

- Never use `eval`, `new Function(...)`, or `setTimeout`/`setInterval` with a
  string argument on untrusted input.
- Never pass user input to a shell (`child_process.exec`) — use `execFile`/`spawn`
  with an argument array and no shell.

## Input Validation

- Validate ALL request/DTO data at the API boundary with a schema — **Zod** for
  new code, **Yup** where already in use, or `class-validator` + `ValidationPipe`
  in NestJS.
- Reject requests with unexpected fields (Zod `.strict()`, Yup `.noUnknown()`,
  Nest `forbidNonWhitelisted: true`).
- Server-side validation is mandatory regardless of client-side validation.

## CSRF

- For cookie/session-authenticated state-changing requests, require a CSRF token
  (e.g. double-submit cookie or a per-session token) and verify it server-side.
- Verify the `Origin` / `Referer` header on state-changing requests.
- Token-in-header auth (Bearer JWT) carried by JS is not automatically sent
  cross-site, so it is not CSRF-prone the way cookies are — pick the model
  deliberately and document it.

## API Security

- JWT: validate the signature — never decode without verifying.
- Never expose stack traces or internal error details to API clients.
- HTTPS in all environments.
- Return 401 for unauthenticated, 403 for unauthorized.
- Apply rate limiting on public endpoints.

## Dependency Security

- Run `npm audit --audit-level=high` (or `yarn npm audit` / `pnpm audit`) before
  merging to the default branch.
- No HIGH or CRITICAL vulnerabilities in dependencies.
- Never hardcode secrets — load from environment variables; keep `.env` out of
  version control.
