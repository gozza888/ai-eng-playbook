# Pattern: Prisma Multi-Context (Multi-Schema) Setup

## Problem
When using DDD bounded contexts, each context needs its own Prisma schema and generated client, but they share one PostgreSQL database. Prisma's `migrate dev` fails when multiple contexts use the shared `_prisma_migrations` table.

## Solution

### 1. Separate Prisma Config Per Context
Each bounded context gets its own `prisma.config.ts`:

```typescript
// libs/contexts/league/prisma.config.ts
import path from "node:path";
import { defineConfig } from "prisma/config";

export default defineConfig({
  earlyAccess: true,
  schema: path.join(__dirname, "infrastructure", "prisma", "schema.prisma"),
});
```

### 2. PostgreSQL Schemas (Not Separate Databases)
Each context uses a dedicated PostgreSQL schema:

```prisma
// libs/contexts/league/infrastructure/prisma/schema.prisma
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
  schemas  = ["league"]
}

generator client {
  provider      = "prisma-client"
  output        = "../generated"
  moduleFormat  = "cjs"
  previewFeatures = ["multiSchema"]
}

model League {
  id   String @id
  name String
  @@schema("league")
}
```

### 3. Migration Strategy (Critical)
`prisma migrate dev` fails with multiple contexts sharing one `_prisma_migrations` table. Use this workflow instead:

```bash
# Generate migration SQL (don't apply)
prisma migrate diff \
  --from-empty \
  --to-schema libs/contexts/league/infrastructure/prisma/schema.prisma \
  --script > migration.sql

# Create migration directory manually
mkdir -p libs/contexts/league/infrastructure/prisma/migrations/20260101000000_init

# Move SQL file
mv migration.sql libs/contexts/league/infrastructure/prisma/migrations/20260101000000_init/migration.sql

# Apply with deploy (not dev)
prisma migrate deploy --config libs/contexts/league/prisma.config.ts
```

### 4. Always Use --config Flag
Every Prisma command must specify which context:

```bash
# Generate client
prisma generate --config libs/contexts/league/prisma.config.ts

# Apply migrations
prisma migrate deploy --config libs/contexts/league/prisma.config.ts

# Open studio
prisma studio --config libs/contexts/league/prisma.config.ts
```

### 5. Package.json Scripts
Automate multi-context operations:

```json
{
  "db:generate": "pnpm db:generate:identity && pnpm db:generate:league && ...",
  "db:generate:league": "prisma generate --config libs/contexts/league/prisma.config.ts",
  "db:migrate:deploy": "pnpm db:migrate:identity:deploy && pnpm db:migrate:league:deploy && ...",
  "db:migrate:league:deploy": "prisma migrate deploy --config libs/contexts/league/prisma.config.ts"
}
```

## Gotchas

1. **moduleFormat must be "cjs"**: Prisma v7 generated TypeScript files need CJS format to work with NestJS.
2. **No auto .env loading**: Prisma v7 with `prisma.config.ts` doesn't auto-load `.env`. Load it manually in your app's entry point.
3. **Generated client output**: Each context generates to its own `infrastructure/prisma/generated/` directory. Never commit these.
4. **Driver adapters**: Use `@prisma/adapter-pg` with the `PrismaPg` adapter for connection pooling.
5. **Schema creation**: PostgreSQL schemas (`CREATE SCHEMA league`) must exist before migrations run. Include in your first migration or DB setup script.

## Related Standards
- See `standards/ddd.md` for layer rules (Prisma stays in infrastructure)
- See `AGENTS.md` for the rule about never importing Prisma outside infrastructure
