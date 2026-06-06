---
name: diagnose
description: Disciplined six-phase debugging loop (build feedback loop → reproduce → hypothesise → instrument → fix + regression test → cleanup) for hard bugs and performance regressions. Output is a written root-cause report at .devkit/diagnose.md that /bugfix can consume to drive the actual fix. Use when the user says "diagnose this", "debug this", "what's causing this", "why is this slow", "this is flaky", reports a regression, pastes a stack trace / error log, or describes a bug that resists guess-and-check.
version: 1.0.0
author: Dat
---

# Diagnose

A discipline for hard bugs. Skip phases only when explicitly justified — and write the
justification into `.devkit/diagnose.md`.

## Phase 1 — Build a feedback loop

**This is the skill.** A fast, deterministic, agent-runnable pass/fail signal makes the
bug 90% solved. Without one, no amount of code-staring helps. Try, roughly in order:

1. **Failing test** at the deepest seam that reaches the bug — `jest` for TS/JS,
   `pytest` for Python.
2. **HTTP repro** — `curl` against a local dev server.
3. **CLI fixture** — feed a captured payload through one function, diff stdout against a
   known-good snapshot.
4. **Headless browser** — Playwright drives the UI, asserts on DOM / console / network.
5. **Replay a captured trace** — save a real request/payload/event log, replay it
   through the code path in isolation.
6. **Throwaway harness** — minimal subset (one module, mocked deps) hitting the bug
   path with one call.
7. **Property / fuzz loop** — for "sometimes wrong output", run 1000 random inputs.
8. **Bisection harness** — automate "boot, check, repeat" so `git bisect run` can drive it.
9. **Differential loop** — same input through old vs new (or two configs); diff outputs.
10. **HITL loop** — last resort. If a human must click, drive *them* with a scripted
    prompt-and-capture loop so the output still feeds back to you.

### Iterate the loop itself

Once you have *a* loop, sharpen it: faster (cache setup, narrow scope), sharper signal
(assert the specific symptom, not "didn't crash"), more deterministic (pin time, seed
RNG, isolate filesystem, freeze network). A 2-second deterministic loop is a superpower;
a 30-second flaky loop barely beats none.

### Non-deterministic bugs

Aim for a higher reproduction rate, not a clean repro. Loop the trigger 100×,
parallelise, add stress, narrow timing windows. 50% flake = debuggable; 1% = not — keep
raising until it is.

### When you cannot build a loop

Stop. Write `.devkit/diagnose.md` listing what you tried, print `## DIAGNOSE BLOCKED`,
and ask the user for: (a) access to an env that reproduces, (b) a captured artifact
(HAR, log dump, recording with timestamps), or (c) permission to add temporary
instrumentation. Do **not** hypothesise without a loop.

## Phase 2 — Reproduce

Run the loop. Confirm it produces the failure the **user** described (not a nearby
one), reproduces across runs (or at a high enough rate), and that you captured the exact
symptom so Phase 6 can verify the fix.

## Phase 3 — Hypothesise

Generate **3–5 ranked, falsifiable hypotheses** before testing any.
> Format: "If <X> is the cause, then <changing Y> makes the bug disappear / <changing Z>
> makes it worse."

If you cannot state a prediction, it's a vibe — sharpen or discard. Show the ranked list
to the user before instrumenting; they often re-rank instantly with domain knowledge.

## Phase 4 — Instrument

Each probe maps to one prediction from Phase 3. **Change one variable at a time.** Prefer
debugger / REPL > targeted logs > "log everything and grep" (never). Tag every debug log
with a unique prefix like `[DEBUG-a4f2]` so cleanup is one grep. For performance bugs,
measure first (timing harness, profiler, `EXPLAIN ANALYZE`) — logs lie.

## Phase 5 — Fix + regression test

Write the regression test **before the fix** — but only if a **correct seam** exists. A
correct seam exercises the real bug pattern at the call site. If the only seam is too
shallow, a test there gives false confidence — **note that absence as the finding** in
`.devkit/diagnose.md`. If a correct seam exists: turn the minimised repro into a failing
test, watch it fail, apply the fix, watch it pass, then re-run the Phase 1 loop against
the **un-minimised** scenario.

## Phase 6 — Cleanup + handoff

- [ ] Original repro no longer reproduces (re-run Phase 1 loop)
- [ ] Regression test passes (or absence of a seam is documented)
- [ ] All `[DEBUG-...]` instrumentation removed (`grep -r` to verify)
- [ ] Throwaway prototypes / scripts deleted (or moved under `.devkit/`)
- [ ] The correct hypothesis is recorded in `.devkit/diagnose.md` and the commit message

## Report format

Write `.devkit/diagnose.md` with: **Symptom**, **Phase 1 feedback loop** (the exact
command), **Ranked hypotheses**, **Root cause** (file:line), **Fix plan** (files to
change + the regression-test seam), and **Cleanup checklist**. Print `## DIAGNOSE
COMPLETE` when written. If running under `/bugfix`, control returns there with the
diagnosis as input.

## Out of scope

- Applying the fix beyond the regression test — `/bugfix` orchestrates that.
