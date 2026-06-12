# CONTEXT.md — Shared Project Language (Shared Reference)

Several skills (`/grill`, `/prd`, `/to-issues`, `/zoom-out`, `/improve-architecture`) read
and write a project-root `CONTEXT.md`. It's the kit's antidote to **verbosity and
misalignment**: a shared glossary so the agent and the codebase use the same words, which
cuts re-explanation and keeps specs/issues/reports in the project's own vocabulary.

## What it is

A short, durable, human-maintained file at the **project root** (`./CONTEXT.md`). It is
*not* documentation of how the code works — that's what the code and `/zoom-out` are for.
It's the **vocabulary and load-bearing facts** a newcomer (human or agent) needs to talk
about the project correctly.

## What goes in it

- **Domain glossary** — the project's nouns and verbs with one-line definitions. ("A
  *Tenant* is a billing account; *Members* belong to exactly one Tenant.")
- **Key concepts / invariants** — rules that are always true and easy to violate. ("All
  money is integer minor units; never floats.")
- **Module names that carry meaning** — deepened modules named during
  `/improve-architecture`, so future sessions reuse the term.
- **Pointers, not prose** — "Auth lives behind the `Session` seam; see `docs/adr/004`."

## What does NOT go in it

- File-by-file tours, call graphs, or anything that goes stale on refactor (use `/zoom-out`
  live instead).
- Secrets, credentials, or PII.
- Requirements or plans — those are `/prd` and issues.

## How skills use it

| Skill | Reads it to… | Writes to it when… |
|---|---|---|
| `/grill` | ask in the project's terms | (read-only) |
| `/prd` | spec in the project's terms | (read-only) |
| `/to-issues` | name issues in the project's terms | (read-only) |
| `/zoom-out` | explain in the project's terms | a new load-bearing term is discovered |
| `/improve-architecture` | reason about modules in the project's terms | a deepened module is named |

## Bootstrapping

If `CONTEXT.md` doesn't exist when a skill needs it, create a minimal one (title + empty
Glossary / Concepts sections) and add the terms you have. Keep it short — a CONTEXT.md
nobody maintains is worse than none. Pair it with ADRs in `docs/adr/` for *decisions*
(CONTEXT.md is for *vocabulary*).
