# Pattern: NestJS Authentication with Better Auth

## Problem
Setting up authentication in a NestJS + Express application using Better Auth, including session management, route protection, and Google OAuth.

## Solution

### 1. Mount Auth Handler in main.ts (Not in Module)
Better Auth's `configure()` method doesn't reliably mount routes with Express 5. Mount the handler directly:

```typescript
// apps/api/src/main.ts
const expressApp = app.getHttpAdapter().getInstance();

// Mount BEFORE NestJS middleware
expressApp.all("/api/auth/*path", toNodeHandler(auth));
```

### 2. Disable Body Parsing for Auth Routes
Better Auth needs raw request bodies. Disable NestJS body parsing globally and re-enable selectively:

```typescript
// main.ts
const app = await NestFactory.create(AppModule, { bodyParser: false });

// Re-enable for non-auth routes
app.use((req, res, next) => {
  if (req.path.startsWith('/api/auth')) return next();
  express.json()(req, res, next);
});
```

### 3. Session Guard
Create a guard that validates sessions and attaches user data:

```typescript
@Injectable()
export class SessionGuard implements CanActivate {
  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const session = await auth.api.getSession({ headers: request.headers });
    if (!session) throw new UnauthorizedException();
    request.session = session;
    return true;
  }
}
```

### 4. Public Route Decorator
Mark unauthenticated endpoints:

```typescript
export const IS_PUBLIC_KEY = 'isPublic';
export const Public = () => SetMetadata(IS_PUBLIC_KEY, true);

// Usage
@Public()
@Get('/health')
health() { return { status: 'ok' }; }
```

### 5. Session Decorator
Extract session data in controllers:

```typescript
export const Session = createParamDecorator(
  (data: unknown, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest();
    return request.session;
  },
);

// Usage
@Get('/me')
getMe(@Session() session: UserSession) {
  return session.user;
}
```

## Gotchas

1. **dotenv in monorepo**: `process.cwd()` in `apps/api/` is not the project root. Load `.env` from both paths.
2. **Google OAuth callback**: Must match exactly what's configured in Google Cloud Console, including port.
3. **CORS**: Configure to allow credentials from frontend origin.
4. **Session cookies**: Set `sameSite: 'lax'` for OAuth redirects to work.

## Related Standards
- See `standards/ddd.md` for where auth logic lives (API layer, not domain)
- See `standards/typescript.md` for session type definitions
