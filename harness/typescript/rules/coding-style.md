# TypeScript Coding Style

> Extends ../common/rules/coding-style.md

Applies across the TypeScript-dominant projects: NestJS services (corn),
Next.js apps (portfolio-management), Vite/React apps (smarshmallow), and
serverless/workspace TS (dragon-fruit).

## Type Safety

> Full rule with examples + alternatives table: [type-safety.md](./type-safety.md). The bullets here are surface-level reminders.

- No `any` types — use `unknown` and narrow, generics, union types, or `Record<string, unknown>`. See type-safety.md for which to pick.
- No `// @ts-ignore` or `as any` escape hatches. Use `// @ts-expect-error` with a reason if genuinely unavoidable.
- Prefer `interface` for object shapes; `type` for unions and aliases.
- UPPER_CASE enum values: `enum Status { PENDING = 'PENDING' }`.
- `tsconfig.json` should set `"strict": true` and `"noImplicitAny": true`.

## Runtime Validation at Boundaries

Static types vanish at runtime. Validate anything crossing a trust boundary
(HTTP request/response bodies, env vars, config files, third-party API
payloads, message-queue events) with a schema validator:

- Prefer **Zod** for new code — `schema.parse()` validates AND narrows in one step.
- **Yup** is acceptable where the codebase already uses it (e.g. existing
  serverless DTO validation).
- NestJS: use `class-validator` + `ValidationPipe` (with `whitelist: true` and
  `forbidNonWhitelisted: true`) for DTO validation at controllers.

## File Organization

- Many small, focused files over few large ones (see common coding-style).
- Co-locate by feature/domain, not by technical type.
- Barrel `index.ts` files only where they reduce import noise — avoid deep
  re-export chains that obscure where a symbol is defined.

## Linting & Formatting

- ESLint with `--max-warnings 0` — warnings are failures.
- Enable `@typescript-eslint/no-explicit-any` (error preferred).
- Prettier (or ESLint stylistic rules) for formatting — run on save / pre-commit.
- After GraphQL schema changes: run codegen — see [graphql-workflow.md](./graphql-workflow.md).
