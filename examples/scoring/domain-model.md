# Scoring Context — Domain Model

## Entities

This context has **no entities of its own**. It is a read-only aggregate that computes results from data owned by other contexts (League rosters, Tournament games).

## Domain Services

### PointsCalculator
A pure, stateless function with no dependencies.

**Method**: `calculatePoints(winnerSeed: number, loserSeed: number): number`

**Formula**: `32 - (2 x loserSeed) + winnerSeed`

**Rules**:
- Both seeds must be positive integers
- Returns a positive integer (minimum 1 point for any win)
- No state, no side effects — pure math

## Domain Ports

### RosterLookupPort
```typescript
interface RosterLookupPort {
  getRosterForSeason(leagueSeasonId: string): Promise<RosterEntry[]>;
}
```
- Returns: `{ memberId: string; teamId: string }[]`
- A team can appear multiple times for the same member (duplicate drafting allowed)
- Implemented by: adapter that calls League context's facade

### GameResultsLookupPort
```typescript
interface GameResultsLookupPort {
  getCompletedGames(tournamentId: string): Promise<CompletedGameResult[]>;
  getEliminatedTeamIds(tournamentId: string): Promise<Set<string>>;
  getPlayInGroups(tournamentId: string): Promise<Map<string, string[]>>;
}
```

**`getCompletedGames`**:
- Returns only FINAL status games
- Excludes PLAY_IN round games
- Each result: `{ gameId, round, winnerId, loserId, winnerSeed, loserSeed, winnerScore, loserScore, completedAt }`

**`getEliminatedTeamIds`**:
- Returns Set of team IDs that have been eliminated from the tournament

**`getPlayInGroups`**:
- Returns Map: `playInGameId → [teamId, teamId, ...]`
- Groups teams that share a play-in slot

### DraftOrderLookupPort
```typescript
interface DraftOrderLookupPort {
  getDraftPositions(leagueSeasonId: string): Promise<Map<string, number>>;
}
```
- Returns: `memberId → draftPosition` (1-based)
- Derived from: lowest pick number each member received
- Used as: tiebreaker in standings ranking

### LeagueSeasonLookupPort
```typescript
interface LeagueSeasonLookupPort {
  getInProgressSeasons(): Promise<LeagueSeasonInfo[]>;
}
```
- Returns: `{ id: string; year: number }[]`
- Used for: cache warming (pre-compute standings for all active seasons)

### MembershipLookupPort
```typescript
interface MembershipLookupPort {
  isMemberOfSeason(leagueSeasonId: string, userId: string): Promise<boolean>;
}
```
- Returns: `true` if user is an active member of the league season
- Authorization errors (ForbiddenError, NotFoundError) treated as `false`
- Other errors (DB failures) propagate

## Data Transfer Objects

### StandingsDTO
```typescript
interface StandingsDTO {
  leagueSeasonId: string;
  standings: MemberStandingDTO[];
  lastUpdatedAt: string | null;  // ISO timestamp of most recent completed game
}
```

### MemberStandingDTO
```typescript
interface MemberStandingDTO {
  memberId: string;
  rank: number;              // 1 = highest points
  totalPoints: number;
  picksRemaining: number;    // Teams/groups still alive
  picksEliminated: number;   // Teams/groups eliminated
  draftPosition: number;     // Tiebreaker value
}
```

### MemberBreakdownDTO
```typescript
interface MemberBreakdownDTO {
  memberId: string;
  totalPoints: number;
  teams: TeamScoreDTO[];
}
```

### TeamScoreDTO
```typescript
interface TeamScoreDTO {
  teamId: string;
  copies: number;            // How many times member drafted this team
  pointsEarned: number;      // Total points from this team's wins
  games: GameResultDTO[];
}
```

### GameResultDTO
```typescript
interface GameResultDTO {
  gameId: string;
  round: string;
  opponentSeed: number;
  won: boolean;
  pointsAwarded: number;     // 0 if loss
  yourScore: number;
  opponentScore: number;
  completedAt: string;        // ISO timestamp
}
```

## Application Service

### ScoringFacade

**`getStandings(leagueSeasonId, tournamentId)`** → `StandingsDTO`
1. Check cache → return if hit
2. Fetch in parallel: roster, completed games, eliminated teams, draft positions, play-in groups
3. Build team → wins map
4. Build member → roster map (with copy counts)
5. For each member: sum points (× copies), count remaining/eliminated picks
6. Sort by: points desc → picks remaining desc → draft position asc
7. Assign ranks (1-based)
8. Cache and return

**`getMemberBreakdown(leagueSeasonId, memberId, tournamentId)`** → `MemberBreakdownDTO`
1. Fetch roster and completed games
2. Filter to this member's entries
3. For each team: find all games, calculate points for wins (× copies)
4. Return per-team breakdown with game-level detail

**`processGameCompleted(event)`** → `void`
1. Skip play-in games (no scoring impact)
2. Clear standings cache for the tournament

**`warmCache(tournamentId)`** → `void`
1. Fetch all in-progress seasons
2. Call `getStandings()` for each (pre-populates cache)
