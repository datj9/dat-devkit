---
name: grill
description: Relentless one-question-at-a-time interview that stress-tests a plan or design before any code is written, walking every branch of the decision tree and resolving dependencies until you and the user share the same mental model. Prefers reading the codebase over asking when a question is answerable from code. Use when the user says "grill me", "stress-test this plan", "interrogate my design", "what am I missing", "poke holes in this", or is about to build something underspecified.
version: 1.0.0
author: Dat
---

# Grill

The fix for **agent misalignment**: before building, force every ambiguity to the
surface by interviewing the user one question at a time. The output is a *shared
understanding* — not a document. When you're done, you could both describe the plan the
same way.

## The one rule that matters

**Ask exactly one question per turn.** Never batch. Never present a numbered list of
five questions. A single question lets the user's answer reshape the next one — batching
freezes the tree before you've walked it.

## Workflow (a loop, not a script)

1. **Take the plan or topic.** A feature idea, a design, a ticket, a vague "I want to
   build X". If a ticket/issue is referenced, fetch it first
   (`gh issue view <n>` — see [`_shared/github-access.md`](../_shared/github-access.md)).

2. **Find the next unresolved branch.** Scan the plan for the decision with the most
   downstream impact that's still ambiguous. Resolve high-leverage branches first —
   they collapse whole subtrees of later questions.

3. **Try the codebase before the user.** If the question is "how does auth work here?"
   or "what's the existing pattern for X?", answer it yourself — `codegraph_context`,
   `codegraph_search`, read the code. Only ask the user what the code *cannot* tell you:
   intent, priorities, constraints, trade-offs, external facts.

4. **Ask one question — with a recommended answer.** Always propose a default and say
   why. *"I'd default to optimistic locking here because writes are rare and you said
   latency matters — agree, or is contention higher than I think?"* A recommendation
   turns a vague interview into a fast yes/no/adjust.

5. **Record the resolution, resolve dependencies, repeat.** Each answer may unlock or
   prune later branches. Carry decisions forward; never re-ask something settled.

## When to stop

Stop when there are **no unresolved branches that would change what gets built** — i.e.
shared understanding. Then summarise the resolved decisions back in 5–10 bullets and ask
the user to confirm. Don't drag the interview past the point of diminishing returns;
trivia the user doesn't care about is noise, not rigor.

## What to grill on

- **Scope edges** — what's explicitly *out*? What's the smallest shippable version?
- **The unhappy paths** — errors, empty states, concurrent access, partial failure.
- **Data shape & lifecycle** — source of truth, validation boundary, migration story.
- **Integration seams** — what it talks to, what talks to it, what breaks if it changes.
- **Non-functionals** — latency, scale, security/PII surface, observability.
- **Definition of done** — how the user will know it works.

## Composition

- Run **before** `/prd` — grilling produces the resolved decisions; `/prd` writes them up.
- Run **before** `/feature` or `/to-issues` when the request is underspecified.
- `/improve-architecture` reuses this grilling loop in its Phase 3 to pin down a refactor.

## Out of scope

- Writing the spec — that's `/prd`. Grill resolves the unknowns; PRD records them.
- Implementing anything. No code is written during a grill.
