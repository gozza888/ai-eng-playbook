# Domain-Driven Design Standards

## Core Principles

1. **Bounded Contexts** — Each context owns its domain, data, and rules. No shared databases, no cross-context joins.
2. **Pure Domain Layer** — No framework imports, no infrastructure concerns. Domain code is portable.
3. **Ports and Adapters** — Domain defines interfaces (ports). Infrastructure implements them (adapters).
4. **Ubiquitous Language** — Code uses the same terms as the domain. If the business says "member", the code says `Member`, not `User` or `Participant`.

## Context Structure

```
libs/contexts/<name>/
├── domain/                    # Pure business logic
│   ├── entities/              # Aggregate roots and entities
│   │   └── <entity>.ts
│   ├── value-objects/         # Immutable validated types
│   │   └── <vo>.ts
│   ├── services/              # Stateless domain logic
│   │   └── <service>.ts
│   └── ports/                 # Interfaces for infrastructure
│       └── <port>.port.ts
├── application/               # Use case orchestration
│   ├── dtos/                  # Data transfer objects
│   │   └── <context>.dtos.ts
│   └── <context>.facade.ts    # Application service (entry point)
├── infrastructure/            # Framework adapters
│   ├── prisma/                # Database schema + generated client
│   │   ├── schema.prisma
│   │   └── migrations/
│   └── adapters/              # Port implementations
│       └── <adapter>.adapter.ts
├── api/                       # HTTP/WebSocket layer
│   ├── <context>.controller.ts
│   ├── <context>.module.ts
│   └── <handler>.handler.ts   # Event handlers
└── public/                    # Cross-context exports
    └── index.ts               # ONLY file other contexts import
```

## Layer Rules

### Domain Layer (Pure)
- **No imports from**: `@nestjs/*`, `@prisma/*`, `express`, `socket.io`, or any framework
- **No access to**: `process.env`, file system, network, database
- **Contains**: entities, value objects, domain services, port interfaces, domain errors
- **Tested with**: plain unit tests, no mocking framework needed for domain logic

### Application Layer (Orchestration)
- **Imports from**: domain layer only (plus shared types)
- **Contains**: facades (application services), DTOs, use case logic
- **Responsibility**: coordinate domain objects with infrastructure ports
- **Tested with**: unit tests with mocked ports

### Infrastructure Layer (Adapters)
- **Implements**: domain ports
- **Contains**: Prisma repositories, external API clients, email adapters
- **Can import**: framework libraries, domain layer
- **Tested with**: integration tests (real DB) or unit tests (mocked clients)

### API Layer (Composition Root)
- **Contains**: controllers, modules, event handlers, gateways
- **Responsibility**: wire everything together, handle HTTP/WebSocket concerns
- **Can import**: all layers within its own context
- **Tested with**: unit tests (mocked facade) or E2E tests

## Cross-Context Communication

### Rule: Import Through `public/index.ts` Only
```typescript
// Good
import { LeagueFacade, type LeagueDetailDTO } from '@league-public';

// Bad — importing internals
import { League } from '../league/domain/entities/league';
import { LeagueRepository } from '../league/infrastructure/prisma/league.repository';
```

### Events (Async, Loose Coupling)
For notifications and side effects that don't need a synchronous response:

```typescript
// Producer (in the context that owns the event)
this.eventEmitter.emit('game.completed', {
  gameId: game.id,
  tournamentId: game.tournamentId,
  winnerId: game.winnerId,
  // ...full payload, no references to internal types
});

// Consumer (in another context's API layer)
@OnEvent('game.completed')
async handle(event: GameCompletedEvent): Promise<void> {
  await this.facade.processGameCompleted(event);
}
```

### Direct Facade Calls (Sync, Tight Coupling)
For queries that need a synchronous response:

```typescript
// Scoring context needs roster data from League context
// Infrastructure adapter implements the domain port
export class LeagueRosterAdapter implements RosterLookupPort {
  constructor(private readonly leagueFacade: LeagueFacade) {}

  async getRosterForSeason(seasonId: string): Promise<RosterEntry[]> {
    const entries = await this.leagueFacade.getRosterEntries(seasonId);
    return entries.map(e => ({ memberId: e.memberId, teamId: e.teamId }));
  }
}
```

**Prefer events over direct calls** when possible. Direct calls create tighter coupling.

## Entity Design

### Factory Methods
```typescript
export class League {
  private constructor(
    readonly id: string,
    readonly name: string,
    readonly commissionerId: string,
    readonly maxMembers: number,
    readonly createdAt: Date,
  ) {}

  // For NEW instances — validates invariants, generates ID
  static create(props: { name: string; commissionerId: string; maxMembers: number }): League {
    if (props.maxMembers < 2 || props.maxMembers > 16) {
      throw new ValidationError('Max members must be 2-16');
    }
    return new League(
      generateId('lea'),
      props.name,
      props.commissionerId,
      props.maxMembers,
      new Date(),
    );
  }

  // For DB reconstruction — trusts all data
  static rehydrate(props: {
    id: string; name: string; commissionerId: string;
    maxMembers: number; createdAt: Date;
  }): League {
    return new League(props.id, props.name, props.commissionerId, props.maxMembers, props.createdAt);
  }
}
```

### State Machines
Entities with lifecycles should enforce valid transitions:

```typescript
export class Season {
  private static readonly VALID_TRANSITIONS: Record<Status, Status[]> = {
    PENDING: ['OPEN'],
    OPEN: ['DRAFT_READY'],
    DRAFT_READY: ['DRAFTING'],
    DRAFTING: ['IN_PROGRESS'],
    IN_PROGRESS: ['COMPLETED'],
    COMPLETED: [],
  };

  transitionTo(newStatus: Status): void {
    const allowed = Season.VALID_TRANSITIONS[this.status];
    if (!allowed.includes(newStatus)) {
      throw new ValidationError(`Cannot transition from ${this.status} to ${newStatus}`);
    }
    this.status = newStatus;
  }
}
```

## Logging

### Two-Tier Pattern

| Layer | Logger | Why |
|-------|--------|-----|
| API layer | Framework logger directly | API layer IS the framework composition root |
| Domain/Application | `LoggerPort` (optional) | Domain must stay pure — no framework imports |

```typescript
// Domain port
export interface LoggerPort {
  log(message: string, context?: string): void;
  warn(message: string, context?: string): void;
  error(message: string, trace?: string, context?: string): void;
}

// Application layer — optional injection
constructor(
  @Optional() @Inject(LOGGER) private readonly logger?: LoggerPort,
) {}

// Usage — safe with optional chaining
this.logger?.log('Processing started', 'FacadeName');
```

## Anti-Patterns

### Anemic Domain Model
Entities that are just data bags with getters/setters, while all logic lives in services.
**Fix**: Put behavior on the entity. `league.addMember()` not `memberService.addToLeague()`.

### Shared Database
Two contexts reading/writing the same tables.
**Fix**: Each context owns its schema. Use events or facade calls for cross-context data.

### Leaking Domain Types
Exposing entity internals (Prisma types, internal IDs) through the public API.
**Fix**: Use DTOs at context boundaries. `public/index.ts` exports DTOs, not entities.

### Framework in Domain
Importing NestJS decorators, Prisma types, or Express types in domain code.
**Fix**: Domain layer has zero framework imports. Use ports for infrastructure needs.
