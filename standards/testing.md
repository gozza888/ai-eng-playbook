# Testing Standards

## Test Categories

| Type | File Pattern | Scope | Speed | When to Run |
|------|-------------|-------|-------|-------------|
| Unit | `*.spec.ts` | Single class/function | Fast (<100ms) | Every commit |
| Integration | `*.int.spec.ts` | DB + services | Medium (<5s) | Before PR |
| E2E | `*.e2e.spec.ts` | Full stack | Slow (<30s) | Before merge |

## Test Structure

### Arrange-Act-Assert
Every test follows the AAA pattern:

```typescript
describe('LeagueFacade', () => {
  describe('createLeague', () => {
    it('creates a league with valid data', async () => {
      // Arrange
      const dto = { name: 'My League', maxMembers: 8 };

      // Act
      const result = await facade.createLeague(dto, userId);

      // Assert
      expect(result.name).toBe('My League');
      expect(result.commissionerId).toBe(userId);
    });

    it('throws ValidationError for invalid member count', async () => {
      // Arrange
      const dto = { name: 'Bad League', maxMembers: 100 };

      // Act & Assert
      await expect(facade.createLeague(dto, userId))
        .rejects.toThrow(ValidationError);
    });
  });
});
```

### Spec References
Every test should reference the spec rule it validates:

```typescript
/**
 * SPEC: League → Member
 * "PENDING members do NOT count toward capacity"
 */
it('excludes pending members from capacity check', async () => {
  // ...
});
```

## Coverage Thresholds

### Ratcheting Rule
Coverage thresholds can only move in ONE direction: **UP**.

- Allowed: Increasing thresholds as coverage improves
- **NEVER**: Lowering thresholds to make tests pass
- If coverage falls below thresholds: add tests or exclude legitimately untestable code (with justification)

### Minimum Standards
- Domain layer: 90%+ (pure logic, easily testable)
- Application layer: 80%+ (orchestration, mock dependencies)
- Infrastructure layer: 60%+ (adapters, harder to unit test)
- API layer: 70%+ (controllers, event handlers)

## Mocking Strategy

### What to Mock
- External APIs (ESPN, payment providers, etc.)
- Database repositories (in unit tests)
- Email/notification services
- Time-dependent operations (use `jest.useFakeTimers()`)

### What NOT to Mock
- Domain entities and value objects (test the real thing)
- Pure functions (no side effects to mock)
- Simple utility functions

### Mock Pattern
```typescript
const mockRepo: jest.Mocked<LeagueRepository> = {
  findById: jest.fn(),
  save: jest.fn(),
  delete: jest.fn(),
};

const facade = new LeagueFacade(mockRepo, mockLogger);
```

### Logger Mocking
Use optional injection so tests work without providing a logger:

```typescript
// In production code
constructor(
  @Optional() @Inject(LOGGER_TOKEN) private readonly logger?: LoggerPort,
) {}

// In tests — just don't provide it
const facade = new LeagueFacade(mockRepo);  // logger is undefined, that's fine
```

## Test Data

### Factory Helpers
Create helper functions for test data, not raw object literals:

```typescript
function makeLeague(overrides: Partial<LeagueProps> = {}): League {
  return League.rehydrate({
    id: generateId('lea'),
    name: 'Test League',
    commissionerId: generateId('usr'),
    maxMembers: 8,
    createdAt: new Date(),
    ...overrides,
  });
}

function makeMember(overrides: Partial<MemberProps> = {}): Member {
  return Member.rehydrate({
    id: generateId('mem'),
    userId: generateId('usr'),
    status: 'ACTIVE',
    ...overrides,
  });
}
```

### Use `rehydrate()` in Tests
Use `Entity.rehydrate()` (not `Entity.create()`) in test helpers so you can set any field including status:

```typescript
// Good — can set status to anything
const game = Game.rehydrate({ ...defaults, status: 'LIVE' });

// Bad — create() may hardcode status
const game = Game.create({ ...defaults, status: 'LIVE' }); // status might be ignored!
```

## Integration Tests

### Database Setup
```typescript
describe('UserRepository (integration)', () => {
  let container: StartedTestContainer;
  let repo: UserRepository;

  beforeAll(async () => {
    container = await new GenericContainer('postgres:16')
      .withEnvironment({
        POSTGRES_USER: 'test',
        POSTGRES_PASSWORD: 'test',
        POSTGRES_DB: 'test',
      })
      .withExposedPorts(5432)
      .start();

    // Run migrations, create repo...
  });

  afterAll(async () => {
    await repo.disconnect();
    await container.stop();
  });

  afterEach(async () => {
    // Clean up test data between tests
  });
});
```

## Event Handler Tests

Event handlers should be tested for:
1. Correct event payload passed to facade
2. Logging on receipt
3. Error handling (logs without throwing for async events)
4. Retry logic if applicable

```typescript
describe('GameCompletedHandler', () => {
  it('passes event to facade', async () => {
    const event = makeGameCompletedEvent();
    await handler.handle(event);
    expect(mockFacade.processGameCompleted).toHaveBeenCalledWith(event);
  });

  it('logs error without throwing on failure', async () => {
    mockFacade.processGameCompleted.mockRejectedValue(new Error('DB down'));
    await expect(handler.handle(event)).resolves.not.toThrow();
    expect(mockLogger.error).toHaveBeenCalled();
  });
});
```

## Naming Tests

Use descriptive, behavior-focused names:

```typescript
// Good
it('auto-approves member when invite email matches account email')
it('throws ForbiddenError when non-commissioner tries to approve')
it('excludes play-in games from point calculation')

// Bad
it('should work correctly')
it('test case 1')
it('handles the error')
```
