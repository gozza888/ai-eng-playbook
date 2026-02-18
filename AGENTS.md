# Agent Instructions

These instructions apply to ALL AI coding agents working in this repository.
This is the **single source of truth** for agent rules — all agent-specific
config files (`.cursorrules`, `.github/copilot-instructions.md`, `.claude/CLAUDE.md`)
are derived from this file. Run `scripts/sync-agent-rules.sh` to propagate changes.

## Quick Start

1. Read this file for project rules and architecture
2. Read `ai/LEDGER.md` for current status and what to work on next
3. Read the increment's scope from `spec/plan.md`
4. Read relevant context specs from `spec/contexts/<name>/`

## Architecture

This project uses **Domain-Driven Design** with bounded contexts.

### Context Structure
```
libs/contexts/<name>/
├── domain/           # Pure business logic — NO framework imports
│   ├── entities/
│   ├── value-objects/
│   ├── services/     # Domain services (stateless logic)
│   └── ports/        # Interfaces for infrastructure
├── application/      # Use cases, orchestration
│   ├── dtos/
│   └── <name>.facade.ts
├── infrastructure/   # Framework adapters, DB, external APIs
│   ├── prisma/
│   └── adapters/
├── api/              # Controllers, event handlers, gateways
└── public/           # Cross-context exports
    └── index.ts
```

### Layer Rules
- **Domain layer must be pure** — no framework imports, no Prisma, no env access
- **Cross-context imports** go through `public/index.ts` only
- **Never** import another context's `domain/`, `application/`, `infrastructure/`, or `api/` directly
- **Never** export Prisma models or types from `public/`
- The API framework (NestJS, Express, etc.) is the **composition root** — it wires infrastructure to domain ports

### Entity Patterns
- `Entity.create()` — for NEW instances (validates invariants, generates ID, sets defaults)
- `Entity.rehydrate()` — for DB reconstruction (trusts all data, no validation)
- All entity IDs use type prefixes: `usr_`, `lea_`, `gam_`, etc.
- Value objects are immutable with validation in `create()` factory

## Code Style
- ESM imports (not CommonJS except where required)
- 2-space indentation
- No `any` types — use proper types or `unknown`
- Prefer `interface` over `type` for object shapes
- Use `readonly` for immutable properties
- Arrange-Act-Assert in tests
- Reference spec rules in test comments: `SPEC: Context → Rule`

## Error Handling
- Use typed domain errors (`NotFoundError`, `ValidationError`, `ForbiddenError`, etc.)
- Map domain errors to HTTP status codes via exception filters
- Zero empty catch blocks — every catch must log or handle
- Best-effort operations (notifications, cleanup): catch → log at `warn` → continue
- Critical operations (business logic, data mutations): let errors propagate

## Logging
- Two-tier pattern: Framework logger in API layer, `LoggerPort` interface in domain/application
- Optional injection for LoggerPort — tests work without providing a logger
- Always log: errors, auth failures, state changes, event receipt
- Never log: passwords, tokens, PII, full request bodies with sensitive data

## Workflow

### Feature Branches
**Never work directly on `main`.** Always:
1. Check current branch: `git branch --show-current`
2. If on `main`: create a feature branch immediately
3. Branch naming: `feat/increment-X.Y-short-description`

### Per-Increment Process
1. Check `ai/LEDGER.md` → **"Remaining Increments"** for what to work on next
   (**Never** guess from phase numbers — increments may have been added mid-phase)
2. Read the increment's scope from `spec/plan.md`
3. Create a feature branch
4. Implement work + write tests
5. **Update context specs alongside code changes** (same commit)
6. Run verification command before committing
7. Update `ai/LEDGER.md` (advance next increment, update remaining list)
8. Append summary to `ai/CHANGELOG.md`
9. Check `spec/SPEC_DRIFT.md` for deviations to document
10. Commit, push, create PR

### Spec Maintenance (Critical)
Every commit that changes domain behavior must update the corresponding spec:
- Domain rules changed → update `spec/contexts/<name>/SPEC.md`
- Endpoints changed → update `spec/contexts/<name>/api-contract.md`
- Entities/fields changed → update `spec/contexts/<name>/domain-model.md`
- PR acceptance criteria: spec files must reflect the current state of the code

## Guardrails

### Always
- Add tests for new behavior
- Update `ai/LEDGER.md` after each increment
- Use prefixed IDs for all entities
- Validate inputs at API boundary, enforce invariants in domain
- Keep infrastructure concerns out of domain layer

### Ask First
- New major dependencies
- Cross-context database joins or foreign keys
- Changing auth strategy or session handling
- Database schema changes after launch

### Never
- Leave catch blocks empty or comment-only
- Import Prisma outside infrastructure layer
- Export Prisma models from `public/`
- Import another context's internals directly
- Store sensitive data in plain text
- Lower test coverage thresholds

## Pause Conditions
Stop and ask for clarification if:
- Tests fail and the cause is unclear
- Spec is ambiguous or contradictory
- A guardrail would be violated
- A new major dependency is needed
- An architectural decision has multiple valid approaches
