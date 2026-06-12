---
name: prd
description: Synthesizes the current conversation (ideally after a /grill session) into a concise product requirements doc at .devkit/prd.md — problem, users, scope in/out, requirements, acceptance criteria, risks — and optionally opens it as a GitHub issue. Uses the project's own domain vocabulary, references existing ADRs, and avoids stale file paths. Use when the user says "write a PRD", "spec this out", "turn this into requirements", "document what we decided", or finishes grilling a design and wants it captured.
version: 1.0.0
author: Dat
---

# PRD

Turn resolved understanding into a durable spec. A PRD answers **what** and **why**, never
**how** — no file paths, no class names, no implementation. Those go stale; intent doesn't.

> GitHub access (optional issue creation): [`_shared/github-access.md`](../_shared/github-access.md).
> Shared vocabulary: [`_shared/context-doc.md`](../_shared/context-doc.md).

## Before you write

- **Prefer running `/grill` first.** A PRD written over unresolved ambiguity just encodes
  the ambiguity. If decisions are still fuzzy, say so and offer to grill first.
- **Speak the project's language.** Read `CONTEXT.md` (if present) and reuse its terms.
  Read `docs/adr/` so the PRD doesn't contradict a recorded decision.

## Document structure

Write `.devkit/prd.md`:

```
# PRD — <title>

## Problem
What's broken or missing, and why it matters now. One paragraph.

## Users / actors
Who touches this and what they're trying to do.

## Goals
Bulleted, outcome-shaped. "A user can X" — not "build a Y".

## Non-goals (explicitly out of scope)
The boundaries. This is the most valuable section — it prevents scope creep.

## Requirements
Numbered, testable statements of behavior. Each one is something /to-issues can slice
and /tdd can verify. Mark MUST / SHOULD / MAY.

## Acceptance criteria
A checklist the finished work must satisfy. Observable, not internal.

## Risks & open questions
What could go wrong, what's still unknown, what assumptions we're making.

## References
Links to the source conversation decisions, related ADRs, prior issues. Reference by
path/URL — do not paste their contents.
```

## Rules

- **Behavior, not implementation.** "Rejects an order with a negative total" — not "add a
  guard clause in OrderService".
- **Every requirement must be testable.** If you can't imagine the test, it's not a
  requirement yet — it's a wish. Sharpen or drop it.
- **Non-goals are mandatory.** An empty non-goals section means scope wasn't pinned down.
- **Cite, don't copy.** Reference ADRs and prior issues by link.

## Optional — open as a GitHub issue

If the user wants it tracked, ask first, then:
```bash
gh issue create --title "<title>" --body-file .devkit/prd.md
```
Print the issue URL. Do not auto-label or assign unless asked.

## Composition

- After `/grill` resolves the unknowns, this records them.
- Hand the PRD to `/to-issues` to decompose into vertical-slice tickets, or to `/feature`
  to execute directly.

## Out of scope

- Resolving ambiguity — that's `/grill`.
- Breaking work into tickets — that's `/to-issues`.
- Any implementation or test code.
