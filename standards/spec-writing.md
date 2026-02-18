# Spec Writing Standards

## Purpose

Specs are the **regeneration blueprint**. If the code disappears, the spec + tests must contain enough information to rebuild it. A spec describes *what the system does*, not *how the code is structured*.

## The Regeneration Test

A spec is complete when:
1. An AI agent can read the spec and produce working code
2. The existing tests pass against that generated code
3. No domain knowledge is required beyond what's in the spec

Run this test periodically: delete an implementation, hand the spec + tests to an AI, and verify the output works.

## Spec Types

### Context Spec (`SPEC.md`)
Describes the behavioral rules of a bounded context. This is the most important artifact.

### Domain Model (`domain-model.md`)
Defines every entity, value object, repository interface, and domain service. Structural, not behavioral.

### API Contract (`api-contract.md`)
Documents every endpoint with request/response shapes and error cases. The external interface.

### Feature Spec (`FEATURE.md`)
Temporary document for in-flight work. Describes what's being built and which context specs will change. Deleted on merge.

## Required Sections

### SPEC.md Must Include
- [ ] **Purpose** — 1-2 sentences: what this context owns
- [ ] **Domain Rules** — every business invariant, stated as testable facts
- [ ] **Entity Lifecycles** — state machines with valid transitions and triggers
- [ ] **Cross-Context Events** — events consumed and produced, with payloads
- [ ] **Edge Cases** — what happens when things go wrong
- [ ] **Boundaries** — what this context explicitly does NOT do

### domain-model.md Must Include
- [ ] Every entity with all fields, types, and constraints
- [ ] Value objects with validation rules
- [ ] Factory methods (`create` vs `rehydrate` and their parameters)
- [ ] Repository interface (methods + return types)
- [ ] Domain services (if any) with their rules

### api-contract.md Must Include
- [ ] Every endpoint: method, path, auth requirement
- [ ] Request shape (with required/optional fields and types)
- [ ] Success response shape (with example)
- [ ] Error responses (status code + when each occurs)
- [ ] Query parameters and pagination behavior

## Writing Style

### Do
- **State rules as testable facts**: "A league has exactly one commissioner"
- **Include specific numbers**: "Max capacity: 2-16 members"
- **Specify defaults**: "pickTimerSeconds defaults to 90"
- **Document the negative**: "PENDING members do NOT count toward capacity"
- **Use tables** for structured data (entity fields, events, endpoints)
- **Define terms** the first time they appear
- **Document state transitions** with what triggers them

### Don't
- **Don't describe implementation**: ~~"Uses a Map to cache results"~~
- **Don't reference source files**: ~~"See LeagueFacade.ts for details"~~
- **Don't use vague language**: ~~"Members can be managed appropriately"~~
- **Don't skip edge cases**: ~~(leaving out what happens at capacity)~~
- **Don't embed code** in SPEC.md — code belongs in domain-model.md
- **Don't duplicate** — if a rule exists in one place, reference it, don't rewrite it

## Connecting Tests to Specs

Every test should reference which spec rule it validates:

```typescript
/**
 * SPEC: League → Join Flow
 * "Rejection deletes the member record (allows re-request)"
 */
it("allows re-request after rejection", async () => {
  // ...
});
```

### Finding Tests for a Spec Rule

When a spec rule changes, find affected tests:
```bash
grep -r "SPEC: League → Join Flow" libs/contexts/league/
```

### Coverage Verification

For each rule in your SPEC.md, there should be at least one test with a matching `SPEC:` comment. If a rule has no test, either:
1. Write the test, or
2. Document why the rule is untestable (this is rare — usually means the rule is too vague)

## Keeping Specs Current

### During Feature Development
1. Create feature spec in `spec/features/<name>/FEATURE.md`
2. List which context specs will be modified
3. As you write code, update context SPEC.md **in the same commit**
4. On merge to main, delete the feature spec directory

### The Spec Update Rule
**Every commit that changes domain behavior must update the corresponding spec file.** This is enforced by:
- PR review checklist
- CLAUDE.md instructions (AI agents update specs automatically)
- Code review culture (if the spec doesn't match the code, the PR is not ready)

### Spec Review Checklist (Part of PR Review)
- [ ] New domain rules added to SPEC.md?
- [ ] New endpoints added to api-contract.md?
- [ ] New entities/fields added to domain-model.md?
- [ ] Changed behavior updated in all three files?
- [ ] `SPEC:` test references added for new tests?
- [ ] Feature spec cleaned up (deleted or merged into context specs)?

## Anti-Patterns

### The Stale Spec
A spec that was written once and never updated. Symptoms: the code does things not described in the spec, or the spec describes things the code no longer does.
**Fix**: Make spec updates part of the definition of done for every increment.

### The Implementation Spec
A spec that describes code structure instead of behavior. Symptoms: mentions of class names, file paths, design patterns.
**Fix**: Rewrite using "the system does X when Y happens" language.

### The Incomplete Spec
A spec that only covers the happy path. Symptoms: no error cases, no edge cases, no lifecycle documentation.
**Fix**: For every rule, ask "what happens when this fails?" and document the answer.

### The Duplicate Spec
The same rule documented in multiple places. Symptoms: inconsistencies between documents, confusion about which is authoritative.
**Fix**: Each rule lives in exactly one spec file. Other documents reference it.
