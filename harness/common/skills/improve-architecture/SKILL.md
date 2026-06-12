---
name: improve-architecture
description: Surfaces architectural friction and proposes deepening opportunities — turning shallow modules (interface nearly as complex as implementation) into deep ones, consolidating scattered concepts, and sealing leaky seams — optimizing for testability and navigability. Explores with the codebase map, presents ranked candidates, then grills the chosen one into a concrete design and optionally records an ADR. Use when the user says "improve the architecture", "this code is a mess", "reduce complexity", "find refactor opportunities", "deepen the modules", or wants periodic design hygiene.
version: 1.0.0
author: Dat
disable-model-invocation: true
---

# Improve Architecture

Find where the codebase fights you, and propose refactors that make modules **deeper** —
a small interface hiding significant behavior — so the code is easier to test and easier
for both humans and agents to navigate. Run it every few days as hygiene, not just in crisis.

> Architecture vocabulary (module, interface, seam, adapter, depth): [`LANGUAGE.md`](./LANGUAGE.md).
> Domain vocabulary: [`_shared/context-doc.md`](../_shared/context-doc.md).

## Phase 1 — Explore for friction

Read `CONTEXT.md` and `docs/adr/` first (vocabulary + prior decisions). Then walk the
codebase looking for friction — use `codegraph_context` / `codegraph_impact` to see how
concepts spread and what depends on what:

- **Shallow modules** — the interface is nearly as complex as the implementation (thin
  wrappers, pass-through classes, getters/setters with no behavior).
- **Scattered concepts** — one idea smeared across many tiny files with no locality.
- **Leaky seams** — a module's internals bleed across its boundary; callers reach inside.
- **Testability pain** — code that's hard to test, or pure functions extracted *only* for
  testability with no natural home.

**Apply the deletion test** to a suspected-shallow module: imagine deleting it and
inlining its callers. If complexity *concentrates* badly elsewhere, the module was earning
its keep — not shallow. If nothing much is lost, it's a candidate.

## Phase 2 — Present ranked candidates

Show the candidates as a list (or, if the user wants something shareable, a self-contained
HTML report in the temp dir). Each candidate card:

- **Files / area** involved.
- **Problem** — why today's shape causes friction.
- **Solution** — the change, in plain English.
- **Benefits** — framed as locality, leverage, testability.
- **Before → After** — a small sketch or Mermaid diagram of the shallow→deep shift.
- **Strength** — `Strong` / `Worth exploring` / `Speculative`.

Use `CONTEXT.md` terms for the domain and `LANGUAGE.md` terms for the architecture.
Surface ADR conflicts **only when the friction is real**. End with a single top
recommendation, then ask which candidate to explore. **Propose no concrete interfaces yet.**

## Phase 3 — Grill the chosen candidate

Once the user picks one, run the `/grill` loop on the design: constraints, dependencies,
the deepened module's shape, what sits behind the seam, which tests survive the change.
Decisions crystallize inline:

- Naming a new deepened module → add the term to `CONTEXT.md`.
- The user rejects a candidate **with a load-bearing reason** → offer to record an ADR in
  `docs/adr/` so future runs don't re-suggest the same refactor.

Guiding principles: *the interface is the test surface*; *one adapter is a hypothetical
seam, two adapters confirm a real one*; *depth = leverage at the interface*.

## Rules

- **Don't refactor in this skill.** It produces a design + (optionally) an ADR. Execution
  is a separate `/feature` or `/tdd` run against the agreed design.
- **No speculative interfaces** before the user picks a candidate.
- **Real friction only** — don't invent problems to justify a rewrite.

## Composition

- Reuses `/grill` in Phase 3; reads/writes the same `CONTEXT.md` as `/zoom-out`.
- Hand the agreed design to `/feature` or `/tdd` to execute, then `/review`.

## Out of scope

- Applying the refactor. Recording unrelated decisions (just use an ADR directly).
