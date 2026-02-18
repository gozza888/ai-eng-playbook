# Engineering Playbook

Shared standards, templates, and patterns for AI-assisted software development.

## Purpose

This playbook defines **how we build software** across all projects. It provides:

- **Standards** — Rules every project follows
- **Templates** — Starting points for new projects and specs
- **Examples** — Fully worked reference implementations
- **Patterns** — Reusable solutions to common problems
- **Agent rules** — Single-source agent instructions synced to all AI tools

## Quick Start

### Starting a New Project

See **[getting-started.md](getting-started.md)** for the full step-by-step guide.

Short version:
1. Scaffold your project (monorepo, apps, libs)
2. Copy `AGENTS.md` to your project root
3. Run `scripts/sync-agent-rules.sh` to populate all agent configs
4. Copy templates for `LEDGER.md`, `plan.md`, and context specs
5. Write your product brief and build plan
6. Start building

### Adding a New Bounded Context

1. Copy `templates/context-spec.md.template` to `spec/contexts/<name>/SPEC.md`
2. Copy `templates/domain-model.md.template` to `spec/contexts/<name>/domain-model.md`
3. Copy `templates/api-contract.md.template` to `spec/contexts/<name>/api-contract.md`
4. Fill in the templates following the example in `examples/scoring/`

### Starting a New Feature

1. Copy `templates/feature-spec.md.template` to `spec/features/<name>/FEATURE.md`
2. Fill in what changes and acceptance criteria
3. During development, update context specs alongside code
4. On merge, delete the feature spec directory

## Agent Rules: Single Source, Multiple Targets

`AGENTS.md` at the playbook root is the **single source of truth** for all AI agent instructions. The sync script copies it to every agent-specific location:

```bash
# After updating AGENTS.md, run:
./scripts/sync-agent-rules.sh
```

This creates/updates:
| Target File | Agent |
|-------------|-------|
| `AGENTS.md` | Generic (any agent) |
| `.claude/CLAUDE.md` | Claude Code (only if it doesn't exist — won't overwrite custom rules) |
| `.cursorrules` | Cursor AI |
| `.github/copilot-instructions.md` | GitHub Copilot |

**Note**: `.claude/CLAUDE.md` is special — it should contain project-specific rules that go beyond the generic `AGENTS.md`. The sync script creates it from `AGENTS.md` as a starting point but won't overwrite it once customized.

## Directory Structure

```
eng-playbook/
├── README.md                          ← You are here
├── getting-started.md                 ← Step-by-step new project setup
├── AGENTS.md                          ← Single source of truth for agent rules
├── scripts/
│   └── sync-agent-rules.sh           ← Copies AGENTS.md to all agent configs
├── standards/
│   ├── spec-writing.md                ← How to write specs (the meta-standard)
│   ├── typescript.md                  ← TypeScript conventions
│   ├── testing.md                     ← Test patterns and requirements
│   ├── git-workflow.md                ← Branching, commits, PRs
│   └── ddd.md                         ← Domain-Driven Design architecture
├── templates/
│   ├── CLAUDE.md.template             ← Starting CLAUDE.md for new projects
│   ├── LEDGER.md.template             ← Project status dashboard
│   ├── plan.md.template               ← Build plan with increments
│   ├── context-spec.md.template       ← Bounded context specification
│   ├── domain-model.md.template       ← Entity/VO definitions
│   ├── api-contract.md.template       ← API endpoint documentation
│   └── feature-spec.md.template       ← In-flight feature specification
├── examples/
│   └── scoring/                       ← Fully worked example
│       ├── SPEC.md
│       ├── domain-model.md
│       └── api-contract.md
└── patterns/
    ├── nestjs-auth.md                 ← Authentication setup patterns
    └── prisma-multi-context.md        ← Multi-schema Prisma configuration
```

## Philosophy

### The Regeneration Principle

Every project should maintain specs detailed enough that if the code disappeared, an AI agent could rebuild it from the specs + tests alone. This means:

1. **Specs describe behavior, not implementation** — "A league has max 16 members" not "Use a length check in the validator"
2. **Tests prove the spec** — Each test references which spec rule it validates
3. **Specs stay current** — Updated in the same commit as the code they describe

### The Six Core Artifacts

Every project maintains these six files:

| File | Purpose | Update Frequency |
|------|---------|-----------------|
| `.claude/CLAUDE.md` | Architecture rules + guardrails | Rarely (setup) |
| `ai/LEDGER.md` | Current status dashboard | Every increment |
| `ai/CHANGELOG.md` | Summary history of work done | Every increment |
| `spec/plan.md` | Build plan with increments | At project start |
| `spec/SPEC_DRIFT.md` | Deviations from plan | When deviations occur |
| `spec/STANDARDS.md` | Project-specific code standards | Rarely |

### Spec Hierarchy

```
Context SPEC.md      ← "What it does" (behavioral rules)
  ↓ validated by
Test files           ← "Proof it works" (executable verification)
  ↓ implemented by
Source code           ← "How it works" (derivation of the spec)
```

The spec is the source of truth. The code is derived from it. The tests prove the derivation is correct.
