---
name: handoff
description: Compacts the current session into a single self-contained handoff document a fresh agent can pick up from cold — context, decisions made, open questions, references to existing artifacts (by path/URL, not duplicated), suggested next skills — with secrets and PII redacted. Written to the OS temp dir, tailored to the next session's stated focus. Use when the user says "hand this off", "write a handoff", "I'm running low on context", "summarize for a new session", "pause and save state", or before a context reset.
version: 1.0.0
author: Dat
---

# Handoff

Compress everything a *fresh* agent needs to continue this work into one document.
Optimized for a cold start: a new session reading only this file should know where things
stand and what to do next.

## Workflow

1. **Take the next-session focus.** The user's argument describes what the next session
   will work on (e.g. "finish the auth refactor", "address review comments"). Tailor the
   whole document to that focus — emphasize what's relevant, prune what isn't.

2. **Read the conversation.** Understand what was discussed, decided, built, and left open.

3. **Inventory existing artifacts.** Find what's already captured — `.devkit/prd.md`,
   `.devkit/plan.md`, `.devkit/diagnose.md`, `.devkit/review.md`, `docs/adr/`, open issues,
   commits, the working diff. **Reference these by path/URL; never paste their contents.**
   Duplicated content drifts and bloats the handoff.

4. **Redact sensitive data.** Scan for API keys, tokens, passwords, PII. Redact them.
   The handoff is a plain file — treat it as shareable.

5. **Write the document** (structure below) to the **OS temp directory**, not the
   workspace — it's ephemeral and shouldn't be committed:
   - macOS/Linux: `"${TMPDIR:-/tmp}/handoff-<slug>.md"`
   - Print the absolute path so the user can hand it to the next session.

## Document structure

```
# Handoff — <slug>

## Next session focus
What the next agent should work on (from the user's argument).

## Context / background
Where the project / task stands right now, in a few sentences.

## Decisions made
The key conclusions reached this session, each with its one-line rationale.

## Open questions
Unresolved items the next agent must settle — ideally pointing at who/what can answer.

## State of the work
What's done, what's in progress, what hasn't started. Reference the diff/commits/branch.

## References
Paths/URLs to existing artifacts (PRD, plan, ADRs, issues, commits). Links only.

## Suggested skills
Which kit skills the next agent should run next, in order — e.g. "resume with /grill on
the open question, then /feature". (Always include this section.)

## Sensitive data
Confirmation that secrets/PII were scanned for and redacted.
```

## Rules

- **Save to temp, not the repo.** A handoff is not a project artifact.
- **Reference, don't duplicate.** Link `.devkit/*` and `docs/adr/*` by path.
- **Always redact** secrets/PII, and always include the **Suggested skills** section.

## Composition

- Pairs with the kit's workflow-state files: if a `/feature` or `/bugfix` run is mid-flight
  (`.devkit/` state present), point the next session at the current step.

## Out of scope

- Continuing the work itself. This skill only packages context for the next agent.
