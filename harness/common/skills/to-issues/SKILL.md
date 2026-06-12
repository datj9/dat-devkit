---
name: to-issues
description: Decomposes a plan or PRD into many thin, independent vertical-slice GitHub issues — each touching every layer (data → logic → UI → test) so it's demoable on its own — rather than horizontal layer-by-layer tickets. Classifies each slice as AFK (agent-implementable) or HITL (needs a human decision), sequences by dependency, gets user sign-off, then publishes in order. Use when the user says "break this into issues", "decompose this plan", "create tickets", "slice this PRD", or has a spec ready to turn into trackable work.
version: 1.0.0
author: Dat
---

# To Issues

Carve a plan into **tracer-bullet vertical slices**. Each slice is a thin end-to-end path
that touches every integration layer it needs — schema, logic, endpoint, UI, test — so it
can be built, demoed, and verified on its own. **Prefer many thin slices over few thick
ones.**

> GitHub access: [`_shared/github-access.md`](../_shared/github-access.md).
> Domain vocabulary: [`_shared/context-doc.md`](../_shared/context-doc.md).

## Anti-pattern: horizontal slicing

```
WRONG (horizontal — nothing works until the last ticket lands):
  #1 build all the DB tables
  #2 build all the API endpoints
  #3 build all the UI

RIGHT (vertical — each ticket is a working sliver):
  #1 user can create one draft (table + endpoint + form + test)
  #2 user can publish a draft (state field + endpoint + button + test)
```

## Workflow

1. **Gather context.** Use the conversation, or fetch the source: `.devkit/prd.md`, or a
   referenced issue (`gh issue view <n>`). Read `CONTEXT.md` and `docs/adr/` so issue
   language matches the domain and respects prior decisions.

2. **Explore the codebase (optional).** Understand the current state with
   `codegraph_context` so slices are grounded in what exists.

3. **Draft the slices.** For each, decide:
   - **Title** — short, behavior-shaped.
   - **Type** — `AFK` (implementable end-to-end with no human decision) or `HITL`
     (needs an architectural call, design review, or product judgment). Prefer AFK.
   - **Blocked by** — which other slices must land first.

4. **Quiz the user.** Present the numbered breakdown (title / type / blocked-by / which
   requirements it covers) and ask: Is the granularity right? Are the dependencies
   correct? Should any slice be split or merged? Are the AFK/HITL labels accurate?
   **Iterate until the user approves.** Do not publish before approval.

5. **Publish in dependency order.** Publishing parents first means children can cite real
   issue numbers in "Blocked by". For each slice:
   ```bash
   gh issue create --title "<title>" --body "<body from template>"
   ```

## Issue body template

```
## Parent
<link to the source PRD/issue, or "None">

## What to build
The end-to-end behavior, described by outcome. Name domain concepts, NOT file paths —
paths go stale fast. (A decision-dense prototype sketch is fine where it adds clarity.)

## Acceptance criteria
- [ ] <observable behavior 1>
- [ ] <observable behavior 2>

## Type
AFK | HITL

## Blocked by
<#issue refs, or "None — can start immediately">
```

## Rules

- **No horizontal/layered tickets.** If a ticket can't be demoed alone, re-slice it.
- **No hardcoded file paths** in bodies — they rot. Describe behavior and domain concepts.
- **Don't mark HITL work as AFK** to make it look ready. Be honest about what needs a human.
- **Never close or edit the source** PRD/issue. This skill only creates new issues.

## Composition

- Consumes `/prd` output (or any plan).
- Each published issue can later be picked up by `/feature` (AFK) or `/grill` then
  `/feature` (HITL).

## Out of scope

- Writing the spec — `/prd`. Implementing a slice — `/feature` / `/tdd`.
