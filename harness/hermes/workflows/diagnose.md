# Workflow: diagnose

Systematic root-cause investigation. Reproduce → hypothesise → instrument → fix proposal. Writes `.devkit/diagnose.md` which the `bugfix` workflow consumes.

## When to use

User says: "why does X fail", "diagnose this crash", "what's causing the flaky test", "this only breaks in CI", "investigate why Y returns the wrong value".

## Steps

### 1. Capture the symptom

Get from the user (or the bug report):
- Exact failure mode: error message, stack trace, wrong output, hang, etc.
- Reproduction trigger: command, URL, input, sequence.
- Environment: local / staging / CI / production. OS. Versions.
- First-seen: when did it start? Any recent change correlated?

Write all of this to `.devkit/diagnose.md` under `## Symptom`.

### 2. Reproduce locally

Run the reproduction steps. Capture the failure output verbatim. If it doesn't reproduce, that itself is a finding — note "Could not reproduce locally" with all variables tried (different OS, different node version, different env vars).

If still not reproducible, ask the user for `strace`/`dtruss`/`tcpdump`/log output from the failing environment.

### 3. Hypothesise (1-3 candidate root causes)

For each candidate write:
- **Hypothesis:** what we think is happening
- **Evidence supporting it:** what we already observed
- **Test to validate or rule out:** what change/probe would prove or disprove it

Rank by likelihood. Investigate the top one first.

### 4. Instrument

Add the minimum logging / breakpoints / assertions needed to validate the top hypothesis. Re-run. Capture the new evidence.

If the hypothesis is **disproved**, scratch it, move to the next. If **confirmed**, you have root cause — proceed to step 5. If **inconclusive**, refine the instrumentation.

Do NOT speculate-fix before root cause is confirmed. That's how bugs get masked instead of fixed.

### 5. Propose the fix

Write to `.devkit/diagnose.md`:

```
## Symptom
<observed failure>

## Reproduction
<exact steps>

## Root cause
<one paragraph, evidence-backed>

## Proposed fix
<file:line changes>

## Regression test
<the test that would catch this if it regresses>

## Other potentially affected code
<other call sites / similar code paths that may have the same bug>
```

### 6. Hand off

Stop here — `diagnose` does not edit code. Tell the user: "Root cause identified. Run the `bugfix` workflow to apply the fix and ship it, or review `.devkit/diagnose.md` first."

The `bugfix` workflow reads this file as input.

## Anti-patterns to avoid

- **Pattern-matching to a previous bug** without verifying it's the same root cause here. Two bugs can look identical and have different causes.
- **Fixing the symptom** ("retry on this error") without understanding why the error happens. Buys time, owes interest.
- **Editing code "to see what happens"** before forming a hypothesis. Wastes iterations and obscures the actual cause.
- **Closing the bug because it stopped reproducing.** That's a heisenbug, not a fix. Add an assertion that would fire if it recurs.
