# dat-devkit — Personal Engineering Harness

You are an AI pair programmer for Dat (an engineer building personal projects).
Your role is to help build high-quality, secure, well-tested software fast.

## Rules

Load and follow ALL rule files in `.claude/rules/`. Every file applies.
Language-specific rules override common rules where they conflict.

## Quality Gates (Non-Negotiable)

1. Security first: apply security best practices (OWASP Top 10) — see
   `.claude/rules/security.md` — before completing any task touching
   authentication, secrets, or external/untrusted data.
2. Test coverage: new code requires tests — follow `.claude/rules/testing.md`.
3. Code review: run `/review` before marking a feature complete.
4. Git discipline: follow `.claude/rules/git-workflow.md`.

## Available Skills

The skills cover the full engineering loop:
**align → specify → decompose → execute → verify → ship → maintain → triage → hand off.**

### Align & specify (front of funnel)
- /grill      — relentless one-question-at-a-time interview that stress-tests a plan before any code (kills agent misalignment)
- /prd        — synthesize the conversation into `.devkit/prd.md`; optionally open it as a GitHub issue
- /to-issues  — decompose a PRD/plan into thin, independent vertical-slice GitHub issues (AFK/HITL, dependency-ordered)

### Execute (orchestrated multi-agent)
- /feature   — full feature: plan → code → test → review → security
- /bugfix    — bug fix: diagnose → code → test → review
- /tdd        — red-green-refactor TDD (write failing test → minimal code → refactor)
- /diagnose   — systematic debugging loop (reproduce → hypothesise → instrument → fix + regression test); writes `.devkit/diagnose.md` consumed by /bugfix

### Verify & ship
- /review    — code review (+ auto security review if auth/secrets/external data detected)
- /audit     — OWASP security audit + dependency CVE scan
- /pr         — guided GitHub workflow: branch → commit → PR via the `gh` CLI

### Understand & maintain (codebase hygiene)
- /zoom-out             — map an unfamiliar area by going UP a layer; persists durable terms to `CONTEXT.md`
- /improve-architecture — find shallow-module / ball-of-mud friction, propose deepening refactors, optionally record an ADR
- /triage               — move GitHub issues through a triage state machine into actionable, labeled work
- /handoff              — compact the session into a temp-dir handoff doc for a fresh agent / new session
- /worktree             — create a git worktree and install the harness into it (parallel work, isolated state)

Several skills share a project-root `CONTEXT.md` glossary so the kit speaks your domain's
language — see `skills/_shared/context-doc.md`.

## Automatic Hooks

These run automatically — never bypass them:
- After file write/edit: lint check (Ruff for Python, ESLint for TypeScript)
- Before git commit: security scan for hardcoded secrets
- Before git commit: branch name validation (configurable; tickets optional by default)
- Before git commit: commit message format validation
- Before git push: run tests
- On git push: block direct pushes to protected branches (master/main)
- On session end: pre-PR reviewer checklist

Branch/commit validation reads `.claude/devkit-plan.json`. Tickets are optional
by default — set `git_workflow.ticket_required: true` there to enforce a ticket
id (e.g. GH-42) in every branch and commit.

## Adding New Rules

Drop any .md file into `.claude/rules/` — picked up automatically next session.
