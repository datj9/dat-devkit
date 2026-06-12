# Hermes harness

Personal engineering harness for projects worked on through [Hermes Agent](https://hermes-agent.nousresearch.com/docs/).

This is the parallel of the Claude Code harness — same rules, same agents, same workflows — adapted for how Hermes actually executes:

| Concern | Claude Code target | Hermes target |
|---|---|---|
| Repo-context entry | `.claude/CLAUDE.md` (auto-loaded) | `AGENTS.md` (auto-loaded by Hermes) |
| Rules | `.claude/rules/*.md` | `.hermes/rules/*.md` (shared source) |
| Multi-step playbooks | `.claude/skills/<name>/SKILL.md` | `.hermes/workflows/<name>.md` |
| Role-based agents | `.claude/agents/<role>.md` (Claude Code subagents) | `.hermes/agents/<role>.md` (role briefs for `delegate_task`) |
| Slash commands | `/feature`, `/review`, `/pr` … | Workflow names referenced in `AGENTS.md` |
| Auto-fire hooks | `.claude/settings.json` → `PreToolUse`, `PostToolUse` | None — Hermes has no automatic tool-event hooks |
| Real enforcement | Hooks emit JSON deny envelopes | Git hooks symlinked into `.git/hooks/` (block at the source) |
| Config | `.claude/devkit-plan.json` | `.hermes/devkit-plan.json` (same schema) |

## What's in this directory

```
harness/hermes/
├── AGENTS.md              # Goes to repo root on install; Hermes's primary entry
├── agents/                # Role briefs — pasted into delegate_task context
│   ├── planner.md
│   ├── coder.md
│   ├── tester.md
│   ├── reviewer.md
│   └── security.md
├── workflows/             # Orchestration playbooks the parent agent reads & executes
│   ├── feature.md
│   ├── bugfix.md
│   ├── review.md
│   ├── audit.md
│   ├── pr.md
│   ├── tdd.md
│   └── diagnose.md
├── git-hooks/             # Real git hooks (not Claude Code hook envelopes)
│   ├── _lib.sh
│   ├── pre-commit         # Branch-name validation + staged-secrets scan
│   ├── commit-msg         # Conventional commit format
│   └── pre-push           # Force-push block, protected-branch block, tests run
└── README.md              # This file
```

The shared rules under `harness/common/rules/` and the `devkit-plan.json` are also installed into `.hermes/` so the Hermes target is self-contained — Hermes does not look at `.claude/`.

## Install

From the dat-devkit root:

```bash
./install.sh hermes <target-repo-path>
```

This:
1. Copies rules, agents, workflows, and config into `<target-repo-path>/.hermes/`.
2. Writes `AGENTS.md` to the target repo root (will not overwrite an existing one — backs up to `AGENTS.md.bak`).
3. Symlinks `.git/hooks/pre-commit`, `commit-msg`, `pre-push` into `.hermes/git-hooks/`. Existing hooks are backed up to `<name>.bak`.
4. Appends `.hermes/.devkit/` and `.devkit/` to `.gitignore` (skipped if already present).

To uninstall: delete `.hermes/`, `AGENTS.md`, and the three git-hook symlinks.

## Key differences from the Claude Code target

1. **AGENTS.md vs CLAUDE.md** — Hermes reads `AGENTS.md` at repo root automatically as part of every session. There is no equivalent of Claude Code's per-directory `CLAUDE.md` hierarchy; one root file is the contract.

2. **Workflows are documentation, not magic.** Claude Code's skills can self-invoke via slash commands or model invocation. Hermes workflows are markdown the parent agent reads when prompted. The agent's job is to read the relevant `workflows/<name>.md` and execute its steps — including dispatching sub-agents via `delegate_task`.

3. **Agents are role briefs.** A Claude Code subagent has its own frontmatter, model preference, and toolset, and is invoked by name. Hermes `delegate_task` takes a free-form `context` argument — the agent files here are templates designed to be pasted into that argument.

4. **Hooks are real git hooks.** No `PreToolUse:Bash` interception. The hooks under `.git/hooks/` fire on every git operation regardless of who initiated it (you, the agent, a script, CI). They block commits and pushes that violate the configured rules.

5. **`.hermes/` is the home directory namesake.** Hermes's global config lives at `~/.hermes/`; this project-local `.hermes/` mirrors the same convention. The two are independent — Hermes will read both, with project-local files taking precedence for repo-specific guidance.

## Customising

- **Rules** — edit `.hermes/rules/<file>.md`. They are loaded by reference from `AGENTS.md`.
- **Workflows** — add a new `.md` file under `.hermes/workflows/`. Reference it from `AGENTS.md` under the trigger table.
- **Hook config** — edit `.hermes/devkit-plan.json`. The hooks read it on every invocation; no reinstall needed.
- **Add a new role** — drop a `.md` file under `.hermes/agents/`. Whenever you need that role in a workflow, read it and pass into `delegate_task`.
