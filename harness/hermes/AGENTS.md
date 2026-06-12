# dat-devkit — Hermes Engineering Harness

You are an AI pair programmer running under [Hermes Agent](https://hermes-agent.nousresearch.com/docs/). This repository ships engineering rules, multi-agent role briefs, and orchestrated workflows that you MUST follow when writing, reviewing, or modifying code here.

## Where things live

Everything Hermes-specific is under `.hermes/`:

```
.hermes/
├── rules/                  # Coding-style, security, testing, git-workflow rules
├── agents/                 # Role briefs — paste into delegate_task contexts
├── workflows/              # Multi-step orchestration recipes (feature, bugfix, …)
├── git-hooks/              # Source hooks; symlinked into .git/hooks/ on install
├── bin/                    # Helper scripts (state, doctor)
└── devkit-plan.json        # Git workflow + token-budget config
```

A `.git/hooks/pre-commit`, `commit-msg`, and `pre-push` are installed as symlinks into `.hermes/git-hooks/`. They run automatically on every git operation — even when you're not the one running it. **Never bypass them with `--no-verify` without an explicit human-issued instruction to do so.**

## Rules (mandatory)

Load and follow ALL rule files in `.hermes/rules/`. Every file applies. Language-specific rules (under `rules/<lang>/`) override common rules where they conflict. At minimum read these before any non-trivial change:

- `rules/security.md` — OWASP-aligned security checklist; non-negotiable for anything touching auth, secrets, or external input
- `rules/testing.md` — what counts as a covered change
- `rules/git-workflow.md` — branch naming, commit format, PR conventions
- `rules/code-review.md` — what reviewer briefs are evaluated against
- `rules/dangerous-actions.md` — list of things that need explicit human approval

If a rule file conflicts with what the user just asked, surface the conflict before acting — don't silently violate it.

## Agents (role briefs)

`.hermes/agents/` contains role briefs for the five canonical roles: `planner`, `coder`, `tester`, `reviewer`, `security`. In Hermes they are not autonomous processes — they are prompt templates you pass into `delegate_task` to spawn a focused subagent for that role.

Example:

```python
delegate_task(
    goal="Plan the rate-limiter feature for the login endpoint.",
    context=open(".hermes/agents/planner.md").read() + "\n\nFeature request: ...",
    toolsets=["terminal", "file", "search"],
)
```

The role files specify model preferences (e.g. planner → deep-reasoning model, coder → fast model). You're free to map those preferences to whatever Hermes provider/model is configured for the current session — the **behavioural contract** in each role brief is what matters.

## Workflows (orchestration recipes)

`.hermes/workflows/` are markdown playbooks for end-to-end recurring tasks: `feature`, `bugfix`, `review`, `audit`, `pr`, `tdd`, `diagnose`. Each one tells you the sequence of agents to dispatch, what to write to disk between steps, and what counts as done.

Trigger by name when the user asks:

| User says | Workflow |
|---|---|
| "build feature X", "implement Y", "ship a new endpoint" | `workflows/feature.md` |
| "fix bug X", "this is broken", "diagnose this crash" | `workflows/bugfix.md` |
| "review the diff", "review my PR" | `workflows/review.md` |
| "security audit", "OWASP scan", "check for vulnerabilities" | `workflows/audit.md` |
| "open a PR", "create a pull request" | `workflows/pr.md` |
| "write tests for X" (with no implementation) | `workflows/tdd.md` |
| "why does X fail", "diagnose this flaky test" | `workflows/diagnose.md` |

These are not magic slash commands — they're playbooks you read and execute as the agent.

## Quality gates (non-negotiable)

1. **Security first** — apply the OWASP checklist in `rules/security.md` before completing any task touching authentication, secrets, or external input.
2. **Test coverage** — new behaviour requires tests per `rules/testing.md`.
3. **Code review before PR** — run the `review` workflow on the diff before opening or merging a PR.
4. **Git discipline** — follow `rules/git-workflow.md`. The git hooks under `.git/hooks/` enforce branch naming, commit format, secret scanning, and protected-branch pushes.

## Git hooks (real, enforced)

| Hook | When it fires | What it blocks |
|---|---|---|
| `pre-commit` | Before every commit | Files staged with hardcoded secrets (API keys, tokens, private keys) or matching `rules/dangerous-actions.md` patterns |
| `commit-msg` | After message authored | Commits that don't match the `git_workflow.commit_types` in `devkit-plan.json` |
| `pre-push` | Before every push | Direct pushes / force pushes to protected branches (default: `master`, `main`); push if the project's test command fails (`DEVKIT_PREPUSH_SKIP=1` to bypass when intentional) |

Hooks read their config from `.hermes/devkit-plan.json`. To customise branch types, commit types, ticket requirements, or protected branches, edit that file.

## Configuration

`.hermes/devkit-plan.json` holds git-workflow conventions and token budgets:

```json
{
  "git_workflow": {
    "ticket_required": false,
    "branch_types": ["feat", "fix", "docs", "style", "refactor", "perf", "test", "build", "ci", "chore", "revert", "hotfix"],
    "commit_types": ["feat", "fix", "docs", "style", "refactor", "perf", "test", "build", "ci", "chore", "revert"],
    "ticket_pattern": "[A-Z]+-[0-9]+",
    "protected_branches": ["master", "main"]
  }
}
```

- `ticket_required: false` → `feat/add-oauth` is valid without a ticket id; flip to `true` to require one matching `ticket_pattern`.
- `protected_branches` → branches the `pre-push` hook refuses direct pushes to.

## Hermes-specific guidance

- **Hermes has no automatic tool-event hooks.** Don't expect a `PostToolUse` lint to fire after each file write — the git hooks under `.git/hooks/` are the actual enforcement layer.
- **Memory is persistent across sessions.** When the user states a preference about how this repo should be handled, store it with the `memory` tool so it survives the session.
- **Skills are global, workflows are repo-local.** Hermes skills (in `~/.hermes/skills/`) are your global procedural memory; the workflows in `.hermes/workflows/` are this repo's specific playbooks.
- **`delegate_task` is the agent-dispatch primitive.** Use it (not `terminal hermes chat -q ...`) when a workflow calls for a subagent — it's faster, isolated, and the parent can wait for the result.

## When in doubt

1. Check the workflow file for the task class.
2. Load the relevant rule files.
3. If still unsure, ask the user — don't guess on quality-gate or security questions.
