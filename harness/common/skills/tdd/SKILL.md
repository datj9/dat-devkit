---
name: tdd
description: Red-green-refactor test-driven development with tracer-bullet vertical slicing. Enforces one test → one implementation cycles, behavior-over-implementation tests, deep modules, and refactor only while GREEN. Use when the user says "TDD this", "red-green-refactor", "write tests first", "drive this with tests", or is implementing a new behavior (endpoint, component, calculator, validator) and wants test-first discipline rather than test-after.
version: 1.0.0
author: Dat
---

# Test-Driven Development

Red → Green → Refactor, one vertical slice at a time. Tests verify **behavior through
public interfaces**, never implementation details. Respect
[testing.md](../../rules/testing.md) for framework, location, and coverage (≥80%).

## Anti-pattern: horizontal slicing

**NEVER write all tests first, then all implementation.** Bulk-written tests describe
imagined behavior, test data shapes instead of user-visible outcomes, and pass while
real behavior breaks.

```
WRONG (horizontal):
  RED:   test1, test2, test3, test4
  GREEN: impl1, impl2, impl3, impl4

RIGHT (vertical / tracer-bullet):
  RED→GREEN: test1 → impl1
  RED→GREEN: test2 → impl2
```

Each test responds to what the previous cycle taught you.

## Workflow

### 1. Plan (with the user)

Before any code is written:
- [ ] Confirm the public interface shape (params, return type, errors raised)
- [ ] List the behaviors to test — by **what the system does**, not internal steps
- [ ] Rank: critical paths? complex logic? edge cases?
- [ ] Prefer deep modules — small interface, deep implementation
- [ ] Name tests by observable behavior ("rejects an order with a negative total",
      not "calls service.foo")
- [ ] Get user approval

Ask: *"What should the public interface look like, and which behaviors matter most?"*
You can't test everything — focus on critical paths and complex logic.

### 2. Tracer bullet

ONE test for ONE behavior end-to-end: `RED` (write test → it fails) then `GREEN`
(minimal code → it passes). Proves the full path works.

TypeScript (Jest):
```typescript
it('returns 50_000 interest for a standard 10-year loan', () => {
  expect(calculateInterest({ principal: 100_000, rate: 0.05, years: 10 })).toBe(50_000)
})
```

Python (pytest):
```python
@pytest.mark.unit
def test_calculate_interest_standard_loan_returns_expected() -> None:
    assert calculate_interest(principal=100_000, rate=0.05, years=10) == 50_000
```

### 3. Incremental loop

For each remaining behavior, repeat `RED → GREEN`. One test at a time; only enough
code to pass the current test; don't anticipate future tests.

### 4. Refactor (only while GREEN)

After tests pass: extract duplication, deepen modules, apply SOLID where natural (not
preemptively), and re-run the suite after **each** refactor step.
**Never refactor while RED** — reach GREEN first.

## Per-cycle checklist

```
[ ] Test describes behavior, not implementation
[ ] Test uses the public interface only (no private probes, no DB queries to verify)
[ ] Test would survive an internal refactor
[ ] Implementation is minimal for this test
[ ] No speculative features added
[ ] Mocks limited to system boundaries (network, clock, filesystem) — not internals
```

## Composition

- `/feature` orchestrates plan → code → test → review → security. Inside its **code**
  and **test** steps, drive the work with this skill rather than batching tests.
- `/bugfix` consumes `.devkit/diagnose.md` and adds a regression test before the fix —
  that regression test is the RED in cycle 1.
- After all cycles pass, run `/review` to catch missed edge cases or test smells.

## Coverage gate

Minimum **80% lines, functions, branches**. Run the project's coverage command
(`jest --coverage`, `pytest --cov`) before declaring done.
