# GraphQL Workflow

> Applies to projects using GraphQL Code Generator (graphql-codegen) —
> e.g. smarshmallow, dragon-fruit, corn.

Generated types must stay in sync with the GraphQL schema and operations. The
generated output is the source of truth for the TypeScript layer — never edit it
by hand.

## After editing `.graphql` / `.gql` files (schema or operations)

1. **Run codegen** to regenerate the typed output:
   ```bash
   npm run codegen        # or: yarn codegen / pnpm codegen
   ```
   The exact script name is whatever the project defines in `package.json`
   (commonly `codegen` or `generate`), driven by `codegen.ts` / `codegen.yml`.

2. **Commit the regenerated files alongside the schema change.** A `.graphql`
   change without its regenerated types is an incomplete commit.

## Conventions

| Path (typical) | Purpose |
|---|---|
| `**/*.graphql`, `**/*.gql` | Schema and operation definitions (hand-written) |
| `src/generated/**` (or `src/gql/**`) | Auto-generated types and hooks — do NOT edit |
| `codegen.ts` / `codegen.yml` | graphql-codegen configuration |

- Treat everything under the generated output directory as read-only build
  artifact: don't hand-edit it, don't import from it before running codegen.
- For client projects (React/Next.js), prefer the typed document nodes / hooks
  emitted by codegen over hand-written query strings.

## Codegen is mandatory

Never commit `.graphql` / `.gql` changes without running codegen. If the
generated types diverge from the schema, downstream TypeScript compilation will
fail. The `post-write-graphql.sh` hook reminds you after any `.graphql` edit.
