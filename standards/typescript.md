# TypeScript Standards

## General Rules

- ESM imports (not CommonJS except where required by tooling)
- 2-space indentation
- Strict mode enabled (`"strict": true` in tsconfig)
- No `any` types — use proper types or `unknown`
- Prefer `interface` over `type` for object shapes
- Use `readonly` for properties that should not be reassigned
- Use `const` assertions for literal types

## Naming Conventions

| Element | Convention | Example |
|---------|-----------|---------|
| Files | kebab-case | `league-settings.ts` |
| Classes | PascalCase | `LeagueSettings` |
| Interfaces | PascalCase | `LeagueRepository` |
| Functions | camelCase | `calculatePoints()` |
| Constants | UPPER_SNAKE | `MAX_MEMBERS` |
| Type params | Single uppercase | `<T>`, `<E>` |
| Enums | PascalCase members | `Status.Active` |
| Test files | `*.spec.ts` | `league.spec.ts` |

## Entity Patterns

### Factory Methods
Every entity has two constructors:

```typescript
// create() — for NEW instances, enforces invariants
static create(props: CreateProps): Entity {
  // Validate invariants
  // Generate ID
  // Set defaults
  return new Entity(/* ... */);
}

// rehydrate() — for DB reconstruction, trusts all data
static rehydrate(props: RehydrateProps): Entity {
  // No validation — data was already validated on creation
  return new Entity(/* ... */);
}
```

### Prefixed IDs
All entity IDs use type prefixes for debuggability:

```typescript
import { randomUUID } from 'crypto';

export function generateId(prefix: string): string {
  return `${prefix}_${randomUUID().replace(/-/g, '').substring(0, 16)}`;
}

// Usage
const userId = generateId('usr');   // usr_a1b2c3d4e5f6g7h8
const leagueId = generateId('lea'); // lea_x9y8z7w6v5u4t3s2
```

## Value Objects

Immutable, validated, compared by value:

```typescript
export abstract class ValueObject<T> {
  protected readonly _value: T;

  protected constructor(value: T) {
    this._value = value;
  }

  get value(): T { return this._value; }

  equals(other: ValueObject<T>): boolean {
    return this._value === other._value;
  }
}

// Example
export class Email extends ValueObject<string> {
  private constructor(value: string) {
    super(value.toLowerCase().trim());
  }

  static create(value: string): Email {
    if (!value || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)) {
      throw new ValidationError('Invalid email format');
    }
    return new Email(value);
  }
}
```

## Error Handling

### Domain Error Hierarchy
```typescript
export abstract class DomainError extends Error {
  abstract readonly code: string;
  abstract readonly httpStatus: number;
}

export class NotFoundError extends DomainError { /* 404 */ }
export class ValidationError extends DomainError { /* 400 */ }
export class UnauthorizedError extends DomainError { /* 401 */ }
export class ForbiddenError extends DomainError { /* 403 */ }
export class ConflictError extends DomainError { /* 409 */ }
```

### Catch Block Rules
- **Zero empty catch blocks.** Every catch must log or handle.
- **Best-effort operations** (notifications, cleanup): catch → log at `warn` → continue
- **Critical operations** (business logic, data): let errors propagate

## DTO Standards

- Keep DTOs in `application/dtos/`
- Never expose domain entities directly in API responses
- Dates as ISO strings, not Date objects
- Use `static fromDomain(entity)` for entity → DTO conversion

```typescript
export class UserResponseDTO {
  id: string;
  email: string;
  createdAt: string;  // ISO string

  static fromDomain(user: User): UserResponseDTO {
    return {
      id: user.id,
      email: user.email.value,
      createdAt: user.createdAt.toISOString(),
    };
  }
}
```

## Repository Pattern

```typescript
export interface Repository<T, ID> {
  findById(id: ID): Promise<T | null>;
  save(entity: T): Promise<void>;
  delete(id: ID): Promise<void>;
}
```

## Result Pattern (Optional)

For operations that can fail in expected ways:

```typescript
export type Result<T, E = Error> =
  | { success: true; value: T }
  | { success: false; error: E };

export const ok = <T>(value: T): Result<T, never> => ({ success: true, value });
export const err = <E>(error: E): Result<never, E> => ({ success: false, error });
```

## Environment Configuration

```typescript
export function loadConfig(): AppConfig {
  return {
    nodeEnv: (process.env.NODE_ENV as 'development' | 'production' | 'test') || 'development',
    port: parseInt(process.env.PORT || '3001', 10),
    databaseUrl: requireEnv('DATABASE_URL'),
  };
}

function requireEnv(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}
```
