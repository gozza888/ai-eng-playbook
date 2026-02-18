# Git Workflow Standards

## Branch Strategy

### Branch Naming
```
feat/increment-<X.Y>-<short-description>
fix/<issue>-<short-description>
chore/<task>-<short-description>

Examples:
feat/increment-2.1-league-context
fix/123-draft-timer-race-condition
chore/update-dependencies
```

### Rules
- **Never work directly on `main`**
- One feature branch per increment
- Branch from `main`, merge back to `main`
- Delete branches after merge

## Commit Messages

### Format
```
<type>(increment-<X.Y>): <subject>

<optional body>

Co-Authored-By: <agent name> <email>

Types: feat, fix, docs, style, refactor, test, chore
```

### Examples
```
feat(increment-2.1): League bounded context with API endpoints
fix(increment-1.3): Address PR review issues for auth frontend
chore(deps): Update dependencies
docs(increment-3.1): Add ESPN sync documentation
```

### Rules
- Subject line: imperative mood, no period, under 72 characters
- Body: explain *why*, not *what* (the diff shows the what)
- Reference increment number for traceability
- Include AI co-author attribution when applicable

## Pull Requests

### Title Format
```
feat(increment-<X.Y>): <Short Description>
```

### PR Body Template
```markdown
## Summary
- [1-3 bullet points describing what changed and why]

## Changes
### Backend
- [file-level changes]

### Frontend
- [file-level changes]

## Spec Updates
- [which spec files were updated to reflect these changes]

## Test Coverage
- [new test count, total test count]

## Decisions Made
- [any spec drift or architectural choices]

## Test Plan
- [ ] `pnpm verify` passes
- [ ] [manual testing steps if applicable]
```

### Rules
- One PR per increment (keeps changes reviewable and rollback-friendly)
- CI must pass before merge
- Spec files must be updated alongside code changes
- PR description should be detailed enough to serve as a changelog entry

## Code Review Standards

### Review Checklist
- [ ] Code matches the spec (SPEC.md, api-contract.md, domain-model.md)
- [ ] Tests cover new behavior (with `SPEC:` references)
- [ ] Spec files updated if behavior changed
- [ ] No guardrail violations
- [ ] Error handling follows standards
- [ ] No hardcoded secrets or sensitive data

### Finding Resolution
All review findings must be addressed before merge:
- **Critical/High**: Fix in the same PR
- **Medium**: Fix in the same PR
- **Low/Info**: Fix in same PR or track as follow-up with reviewer sign-off

No finding should be silently ignored. Disputed findings must be discussed and resolved in the PR.

## Post-Merge Checklist

After merging an increment:
1. Update `ai/LEDGER.md` — advance "Next Increment", remove completed from "Remaining Increments"
2. Append summary to `ai/CHANGELOG.md`
3. Document any spec drift in `spec/SPEC_DRIFT.md`
4. Delete feature spec directory if one existed (`spec/features/<name>/`)
5. Verify context specs reflect current code state
