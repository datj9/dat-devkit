---
name: prd-authoring
description: Authors and updates product requirement documents (PRDs) as Notion pages via the Notion MCP server. Use when the user says "write a PRD", "draft a product spec in Notion", "create a requirements doc", or "update the PRD page". Optional plugin — requires a Notion MCP server.
version: 1.0.0
author: dat-devkit (optional plugin)
---

# PRD Authoring (Notion)

> **Optional plugin.** This skill is only available when the `notion-prd` plugin
> is installed (`install.sh --with notion-prd`). It requires a configured
> **Notion MCP server** with an integration token that has access to the target
> workspace/parent page. Without it, the Notion tools are unavailable and this
> skill is inert.

## Workflow

1. **Confirm the Notion MCP is connected.** If the Notion tools aren't
   available, tell the user to configure the Notion MCP server and share the
   target parent page/database with the integration.

2. **Gather PRD inputs** by asking the user (or reading from context):
   - Problem statement and target users
   - Goals and non-goals
   - Proposed solution / scope
   - Success metrics
   - Risks, dependencies, open questions

3. **Locate the destination** — ask for the parent page or database where the
   PRD should live; search Notion by title if the user names an existing page.

4. **Create or update the PRD page** via the Notion MCP tools with a standard
   structure:
   - Title
   - Overview / Problem
   - Goals & Non-Goals
   - Requirements (functional + non-functional)
   - Out of Scope
   - Metrics
   - Risks & Open Questions

5. **Return the page URL** so the user can review and share it.

## Notes

- This skill writes the PRD; it does not run engineering planning. After the PRD
  is approved, hand off to your normal planning/feature workflow.
- Keep the document concise and skimmable — headings, bullets, and tables over
  long prose.
- Don't invent requirements: flag anything you inferred as an open question for
  the author to confirm.
