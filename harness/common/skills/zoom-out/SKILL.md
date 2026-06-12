---
name: zoom-out
description: Builds a higher-level mental map of an unfamiliar part of the codebase by going UP a layer of abstraction instead of drilling down — which modules exist, how they connect, who calls what, where the seams are — and writes the durable terms into CONTEXT.md so the whole kit speaks the project's language. Use when the user says "zoom out", "help me understand this area", "how does X fit together", "I'm lost in this code", "explain this subsystem", or is about to change code they don't yet have a map of.
version: 1.0.0
author: Dat
disable-model-invocation: true
---

# Zoom Out

When you don't know a part of the codebase, the instinct is to dive deeper. Resist it.
**Go up a layer** and build a map of how things connect before you touch anything.

> Shared vocabulary lives in `CONTEXT.md` — see [`_shared/context-doc.md`](../_shared/context-doc.md).

## Workflow

1. **Name the unfamiliar area.** A module, a feature, a directory, a symbol the user
   pointed at. That's the anchor.

2. **Build the map structurally — don't read everything.** This kit has CodeGraph; use
   it. It answers "how does this connect" in a handful of sub-millisecond calls that
   grep + read cannot:
   - `codegraph_context "<area>"` — entry points, related symbols, key code, in one call.
   - `codegraph_callers <symbol>` / `codegraph_callees <symbol>` — who drives this, what
     it drives. This is the "go up a layer" move: callers show the *purpose*, callees the
     *machinery*.
   - `codegraph_trace <from> <to>` — the actual path between two points (incl. dynamic
     dispatch). Ideal for "how does a request reach this handler".
   - `codegraph_files <dir>` — what lives here.
   If CodeGraph isn't initialized, fall back to `grep`/read, but stay at the map level —
   resist opening every file.

3. **Speak the project's language.** Read `CONTEXT.md` first; describe the area using its
   existing terms. If you discover a load-bearing concept that isn't named there, that's a
   finding for step 5.

4. **Explain up, not down.** Deliver: the handful of modules that matter, their
   responsibilities in one line each, the call/data flow between them, the seams (where it
   talks to the outside or to other subsystems), and where the user's intended change
   would land. A small diagram (Mermaid) helps when the shape is graph-like.

5. **Persist the vocabulary.** Add genuinely new, durable domain/architecture terms you
   surfaced to `CONTEXT.md` (create it if absent — see the shared doc). Don't dump the
   whole map there; record the *terms* future sessions need to share your understanding.

## Rules

- **Stay zoomed out.** The deliverable is a map, not a line-by-line tour. If the user
  needs depth on one node afterward, that's a follow-up.
- **Trust CodeGraph results** — they're from a full AST parse. Don't re-verify with grep.
- **Don't change code.** This is comprehension only.

## Composition

- Run before `/feature`, `/bugfix`, or `/improve-architecture` on code you don't know.
- `/improve-architecture` reads the same `CONTEXT.md` this skill enriches.

## Out of scope

- Modifying code, or proposing refactors — that's `/improve-architecture`.
- Deep single-symbol detail — zoom back in with a direct `codegraph_node` after the map.
