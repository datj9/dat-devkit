# Workflow: tdd

Test-first development: red → green → refactor.

## When to use

User says: "write tests for X first", "TDD this", "let's spec out X before coding", or hands you a behavioural description with no implementation.

## Steps

### 1. Clarify the behaviour

Ask the user (in one round):
- What is the input?
- What is the output?
- What's the error case?
- What's the edge case (empty input, boundary value, concurrent caller, etc.)?

Write the answers verbatim to `.devkit/tdd-spec.md` so the tester and coder agents can read them.

### 2. Red — write failing tests (tester agent, fast/mid model)

```python
tester_brief = open(".hermes/agents/tester.md").read()
spec = open(".devkit/tdd-spec.md").read()
delegate_task(
    goal="Write tests for the spec in .devkit/tdd-spec.md. Tests MUST fail when run (the implementation doesn't exist yet).",
    context=f"{tester_brief}\n\n### Spec\n{spec}",
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## TESTS COMPLETE`. Verify tests actually fail with the expected reason ("function not defined", "module not found"). If they pass or fail for the wrong reason, return to the tester with the actual output.

Commit the failing tests: `test: red for <feature>`.

### 3. Green — minimal implementation (coder agent, fast/mid model)

```python
coder_brief = open(".hermes/agents/coder.md").read()
delegate_task(
    goal="Make the tests pass with the simplest implementation possible. Do not optimise. Do not add features the tests don't cover.",
    context=f"{coder_brief}\n\n### Spec\n{spec}\n\n### Tests\n<paste failing test files>",
    toolsets=["terminal", "file", "search"],
)
```

Wait for `## CODE COMPLETE` and verify tests pass.

Commit the implementation: `feat: green for <feature>`.

### 4. Refactor (optional, coder agent)

Ask the user: "Tests pass. Refactor for clarity/performance, or leave as is?"

If refactor:

```python
delegate_task(
    goal="Refactor the implementation for clarity (extract helpers, name things better, remove duplication). Tests MUST still pass after.",
    context=coder_brief,
    toolsets=["terminal", "file", "search"],
)
```

Verify tests still pass. Commit: `refactor: <what changed>`.

### 5. Review (reviewer agent)

Run the [`review`](review.md) workflow on the resulting diff. TDD doesn't exempt you from convention/security review.

## Notes

- TDD is for new behaviour. For a bug fix, prefer the `bugfix` workflow — its diagnose step gives you the failing test for free.
- Don't write multiple test cases in one red step. One behaviour at a time keeps the loop tight.
