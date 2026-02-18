# New Project Kickoff Prompt

Copy and paste the prompt below into a new Claude Code session (or any AI agent) from a blank project folder. Update the path to your eng-playbook location before running.

---

## The Prompt

```
I'm starting a brand new project from scratch. I use an engineering playbook
that defines my standards, templates, and workflow for AI-assisted development.

The playbook is located at: ../eng-playbook
(adjust this path to wherever your eng-playbook repo lives)

Please do the following:

1. Read `../eng-playbook/getting-started.md` to understand the full setup process
2. Read `../eng-playbook/AGENTS.md` for the architecture rules and guardrails
3. Read `../eng-playbook/standards/spec-writing.md` for how specs should be written
4. Skim the templates in `../eng-playbook/templates/` so you know what's available
5. Read the worked example in `../eng-playbook/examples/scoring/` to understand
   what a complete context spec looks like

Then interview me to gather everything you need to set up this project. Ask me about:

- **Product brief**: What am I building? Who is it for? What are the core user stories?
- **Tech stack**: What frameworks, database, auth strategy, and deployment targets do I want?
- **Bounded contexts**: Based on my product description, propose 3-6 contexts and ask me to confirm
- **Timeline**: How long do I have? How many increments should we plan for?
- **Special requirements**: Any legal, compliance, real-time, or third-party integration needs?
- **Gotchas**: Any known technical constraints or preferences I want to enforce?

After the interview, execute the getting-started.md steps:

1. Scaffold the directory structure (monorepo with apps/ and libs/)
2. Copy and customize AGENTS.md from the playbook, run sync-agent-rules.sh
3. Write spec/product.md based on my answers
4. Set up context spec files (SPEC.md, domain-model.md, api-contract.md) for each context
   with Purpose and Boundaries filled in
5. Write spec/plan.md with phased increments and acceptance criteria
6. Customize .claude/CLAUDE.md with project-specific rules
7. Set initial state in ai/LEDGER.md and ai/CHANGELOG.md
8. Create the initial git commit on main, then create the first feature branch

Don't start writing any code yet — just set up the project structure, specs,
and plan. We'll start building after I approve the plan.
```

---

## Notes

- **Adjust the playbook path** (`../eng-playbook`) to match your actual setup.
  If the playbook is on GitHub, you can replace file reads with web fetches.
- The prompt asks the agent to **interview you first** before doing anything.
  This ensures the project setup reflects your actual needs, not assumptions.
- The agent will **not write code** — it only sets up the spec/plan/tracking files.
  You approve the plan, then start the first increment in a follow-up session.
- Works with **any AI agent** that can read files (Claude Code, Cursor, etc.).
