# Scoring Context — Specification

## Purpose
Calculates tournament draft scores based on game results, manages standings rankings, and provides detailed per-member scoring breakdowns. This is a **read-only aggregate** — it consumes game completion events and computes points deterministically from a fixed formula.

## Domain Rules

### Scoring Formula
- Formula: `points = 32 - (2 x loserSeed) + winnerSeed`
- This formula rewards upset victories:
  - #1 beats #16 = 32 - 32 + 1 = **1 point** (expected outcome, minimal reward)
  - #16 beats #1 = 32 - 2 + 16 = **46 points** (major upset, maximum reward)
  - #8 beats #9 = 32 - 18 + 8 = **22 points** (slight upset)
- Points are calculated per game, per team, multiplied by the number of copies a member drafted
- Play-in round games do NOT award points (excluded from completed games)
- Teams that win play-in games CAN score points in subsequent rounds

### Standings
- Standings are computed on-the-fly from game results + rosters (no stored score events)
- Standings are cached in-memory until invalidated by a game completion event
- Cache key: `${leagueSeasonId}:${tournamentId}`

### Ranking Rules
Members are ranked by:
1. **Total points** (descending) — primary sort
2. **Picks remaining** (descending) — tiebreaker 1: more active teams = advantage
3. **Draft position** (ascending) — tiebreaker 2: earlier draft position wins ties

### Pick Counting
- Each team on a member's roster counts as one "pick"
- Multiple copies of the same team count as ONE pick (not N picks)
- Play-in groups (multiple teams competing for one tournament slot) count as ONE pick
- A pick is "remaining" if the team is still in the tournament
- A play-in group pick is "remaining" if ANY team in the group is still alive
- A play-in group pick is "eliminated" only when ALL teams in the group are eliminated

### Points Multiplication
- If a member drafted the same team multiple times (allowed by league settings), points for that team's wins are multiplied by the copy count
- Example: Member drafted Team A twice. Team A wins a game worth 25 points. Member receives 50 points.

## Lifecycles

### Standings Cache
```
EMPTY → COMPUTED → INVALIDATED → COMPUTED → ...

EMPTY → COMPUTED: First request triggers computation
COMPUTED → INVALIDATED: game.completed event received
INVALIDATED → COMPUTED: Next request triggers recomputation
```

No TTL — cache is only invalidated by events, never by time.

## Cross-Context Dependencies

### Events Consumed
| Event | Source Context | What Happens |
|-------|---------------|--------------|
| `game.completed` | Tournament | Clears standings cache for affected tournament. Play-in games are skipped (no cache invalidation needed). Handler retries 3x with exponential backoff on failure. |

### Queries to Other Contexts
| What | Source Context | Why |
|------|---------------|-----|
| Roster entries for season | League | Map members to their drafted teams |
| In-progress seasons | League | Cache warming — find all active seasons |
| League membership check | League | Authorization gate for API endpoints |
| Draft positions | League | Tiebreaker calculation (derived from lowest pick number) |
| Completed games | Tournament | Game results for point calculation |
| Eliminated team IDs | Tournament | Determine which picks are still alive |
| Play-in groups | Tournament | Collapse play-in teams into single picks |

### Events Produced
None — Scoring is a read-only aggregate.

## Edge Cases
- **No completed games**: Standings returned with all members at 0 points, all picks remaining
- **Member not found in roster**: Member appears in standings with 0 points, 0 picks
- **Tournament has no games yet**: Valid response with empty standings
- **User not a league member**: ForbiddenError (403) before any computation
- **External context unavailable**: Error propagates — no degraded mode for scoring
- **Concurrent game completions**: Cache invalidated on each event, last computation wins (safe because computation is deterministic)
- **Play-in game completion**: Event received but skipped — no cache invalidation, no point calculation

## Boundaries
- Does NOT manage user authentication (owned by Identity context)
- Does NOT store historical scores — computed on-the-fly from game results + rosters
- Does NOT own roster data — reads from League context via port
- Does NOT own game results — reads from Tournament context via port
- Does NOT send notifications on standings changes
- Does NOT persist standings to database — in-memory cache only
