# Getting Started: New Project Setup

This guide walks you through setting up a new project using the engineering playbook. Total setup time: ~2-3 hours before you write your first line of product code.

## Prerequisites
- This `eng-playbook` repo cloned or accessible
- A rough idea of what you're building (even just a paragraph)
- Your tech stack chosen (monorepo tooling, backend framework, frontend framework, database)

---

## Step 1: Scaffold the Project

Set up your monorepo, install dependencies, get a hello-world running. Use your template repo or start fresh. The key output is:

```
my-project/
├── apps/
│   ├── api/          # Backend
│   └── web/          # Frontend
├── libs/
│   ├── contexts/     # Empty — bounded contexts go here
│   └── shared/       # Shared utilities (errors, IDs, etc.)
├── .env.example
├── package.json
└── pnpm-workspace.yaml
```

---

## Step 2: Set Up the AI Dev Kit (~5 minutes)

Copy files from the playbook into your project:

```bash
# Agent instructions
mkdir -p .claude
cp eng-playbook/templates/CLAUDE.md.template .claude/CLAUDE.md
cp eng-playbook/agents/AGENTS.md ./AGENTS.md
cp eng-playbook/agents/.cursorrules ./.cursorrules
mkdir -p .github
cp eng-playbook/agents/copilot-instructions.md .github/copilot-instructions.md

# Project tracking
mkdir -p ai
cp eng-playbook/templates/LEDGER.md.template ai/LEDGER.md
touch ai/CHANGELOG.md

# Specs
mkdir -p spec/contexts spec/features
cp eng-playbook/templates/plan.md.template spec/plan.md
touch spec/SPEC_DRIFT.md
touch spec/STANDARDS.md
```

---

## Step 3: Write the Product Brief (~30 minutes)

Create `spec/product.md` in plain language. This doesn't need to be perfect — it's the seed everything else grows from.

```markdown
# Product: [Name]

## What Is It?
[2-3 sentences. What does the product do? Who is it for?]

## Core User Stories
1. As a [user], I can [action] so that [outcome]
2. As a [user], I can [action] so that [outcome]
3. As a [user], I can [action] so that [outcome]

## Key Decisions
- Auth strategy: [email/password, OAuth, magic link?]
- Data sources: [where does data come from?]
- Real-time needs: [WebSocket, polling, none?]
- Deployment: [where will this run?]
```

---

## Step 4: Identify Bounded Contexts (~15 minutes)

From your product brief, identify 3-6 contexts. Ask: **"What are the separate areas of responsibility?"**

Examples by project type:

**SaaS Product:**
- Identity (auth, users, sessions)
- Billing (subscriptions, payments)
- Projects (core domain)
- Notification (emails, push)

**E-commerce:**
- Identity (auth, users)
- Catalog (products, categories)
- Orders (cart, checkout, fulfillment)
- Notification (order confirmations, shipping updates)

**Content Platform:**
- Identity (auth, users, profiles)
- Content (posts, media, moderation)
- Social (follows, likes, comments)
- Notification (activity feed, emails)

Write these into your `ai/LEDGER.md` Bounded Contexts table:

```markdown
## Bounded Contexts
| Context | Status | Description |
|---------|--------|-------------|
| Identity | Not started | User auth, profiles, sessions |
| [Context] | Not started | [Description] |
| [Context] | Not started | [Description] |
```

---

## Step 5: Create Context Spec Files (~1 hour total)

For each context, create the three spec files:

```bash
# Repeat for each context
CONTEXT=identity  # change this per context
mkdir -p spec/contexts/$CONTEXT
cp eng-playbook/templates/context-spec.md.template spec/contexts/$CONTEXT/SPEC.md
cp eng-playbook/templates/domain-model.md.template spec/contexts/$CONTEXT/domain-model.md
cp eng-playbook/templates/api-contract.md.template spec/contexts/$CONTEXT/api-contract.md
```

**You don't need to fill these out completely yet.** For each context, fill in:
- The **Purpose** section (1-2 sentences)
- The **entity names** and their **key rules** (rough bullet points are fine)
- The **Boundaries** section (what this context does NOT do)

The specs will get detailed as you build each increment. The goal here is to establish ownership — which context owns what.

Use `eng-playbook/examples/scoring/` as your reference for quality and format.

---

## Step 6: Write the Build Plan (~1 hour)

Open `spec/plan.md` and plan your increments. Rules:

1. **Start with auth** — it's always increment 1
2. **Each increment is 1-2 sessions of work** — not bigger
3. **Each increment has testable acceptance criteria** — not vague
4. **Front-load risk** — hardest/riskiest work comes first
5. **Include spec updates in every increment's acceptance criteria**
6. **Include "pnpm verify passes" in every increment's criteria**

Example:

```markdown
## Phase 1: Foundation

### Increment 1.1 — Project Setup
**Owner**: Full-stack
**Tasks**:
- [ ] Monorepo builds and runs
- [ ] Health check endpoint returns 200
- [ ] Frontend displays homepage

**Acceptance Criteria**:
- Both API and web apps start successfully
- `pnpm verify` passes
- README.md updated with setup steps

### Increment 1.2 — Auth Setup
**Owner**: Backend
**Tasks**:
- [ ] Install and configure auth library
- [ ] Email/password sign-up and sign-in
- [ ] Session guard on protected routes
- [ ] OAuth setup (if applicable)

**Acceptance Criteria**:
- Sign-up, sign-in, sign-out work via API
- Protected routes return 401 without session
- `spec/contexts/identity/SPEC.md` filled out
- `pnpm verify` passes
```

---

## Step 7: Fill In CLAUDE.md (~15 minutes)

Open `.claude/CLAUDE.md` and customize:
- **Project name and description**
- **Your actual tech stack** (frameworks, database, auth solution)
- **Your actual commands** (`pnpm dev`, `pnpm verify`, etc.)
- **Project-specific gotchas** you already know about
- **Reference to playbook**: "Follows eng-playbook standards"

---

## Step 8: Set Initial State in LEDGER.md (~5 minutes)

```markdown
## Current Status
- **Project**: My Project — [one-liner]
- **Last Completed Increment**: None
- **Next Increment**: 1.1 (Project Setup)
- **Remaining Increments** (in order):
  1. 1.1 — Project Setup
  2. 1.2 — Auth Setup
  3. 2.1 — [First domain context] API
  4. 2.2 — [First domain context] Frontend
  ...
- **State**: Project scaffolded, ready to begin development
- **Timeline**: [your target]
```

---

## Step 9: Initialize the Changelog (~1 minute)

Write `ai/CHANGELOG.md`:

```markdown
# [Project Name] — Change Log

Summary history of all completed increments. Newest first.

---

<!-- Entries will be added here as increments are completed -->
```

---

## Step 10: First Commit, Then Start Building

```bash
git init
git add .
git commit -m "chore: initial project setup with AI dev kit"
git checkout -b feat/increment-1.1-project-setup
```

Now you're ready to build. Open a Claude session (or any AI agent) — it reads `CLAUDE.md`, checks `LEDGER.md`, sees "Next Increment: 1.1", reads the plan, and starts working.

---

## Quick Reference Checklist

```
□ Step 1:  Scaffold project (monorepo, apps, libs)
□ Step 2:  Copy AI dev kit files from playbook
□ Step 3:  Write spec/product.md (plain language brief)
□ Step 4:  Identify bounded contexts → LEDGER.md
□ Step 5:  Create context spec files (Purpose + Boundaries)
□ Step 6:  Write spec/plan.md with increments
□ Step 7:  Fill in .claude/CLAUDE.md with project specifics
□ Step 8:  Set initial state in ai/LEDGER.md
□ Step 9:  Initialize ai/CHANGELOG.md
□ Step 10: First commit → feature branch → start building
```

---

## What Happens After Setup

Each increment follows the same cycle:

```
Check LEDGER.md → Read plan.md → Create branch → Build + Test
    → Update context specs → Update LEDGER + CHANGELOG
    → Commit → PR → Merge → Repeat
```

The specs evolve with the code. By the time you've finished your project, every context has a complete, current specification that could regenerate the code from scratch.
