# Scoring Context — API Contract

## Base Path
`/scores`

## Authentication
All endpoints require session authentication.

## Endpoints

### GET /:leagueSeasonId/standings
Retrieve ranked standings for a league season.

**Auth**: Required
**Access Control**: User must be a member of the league season

**Query Parameters**:
| Param | Type | Required | Description |
|-------|------|----------|-------------|
| `tournamentId` | string | Yes | Tournament to calculate standings for |

**Response 200**:
```json
{
  "leagueSeasonId": "lse_abc123",
  "standings": [
    {
      "memberId": "mem_def456",
      "rank": 1,
      "totalPoints": 142,
      "picksRemaining": 3,
      "picksEliminated": 1,
      "draftPosition": 2
    },
    {
      "memberId": "mem_ghi789",
      "rank": 2,
      "totalPoints": 138,
      "picksRemaining": 2,
      "picksEliminated": 2,
      "draftPosition": 1
    }
  ],
  "lastUpdatedAt": "2026-03-22T20:45:00.000Z"
}
```

**Errors**:
| Status | When |
|--------|------|
| 400 | Missing `tournamentId` query parameter |
| 401 | No session / not authenticated |
| 403 | User is not a member of the league season |

---

### GET /:leagueSeasonId/members/:memberId
Retrieve detailed scoring breakdown for a single member.

**Auth**: Required
**Access Control**: User must be a member of the league season

**Query Parameters**:
| Param | Type | Required | Description |
|-------|------|----------|-------------|
| `tournamentId` | string | Yes | Tournament to calculate breakdown for |

**Response 200**:
```json
{
  "memberId": "mem_def456",
  "totalPoints": 142,
  "teams": [
    {
      "teamId": "tm_aaa111",
      "copies": 1,
      "pointsEarned": 72,
      "games": [
        {
          "gameId": "gam_xxx",
          "round": "ROUND_64",
          "opponentSeed": 16,
          "won": true,
          "pointsAwarded": 1,
          "yourScore": 82,
          "opponentScore": 65,
          "completedAt": "2026-03-21T18:30:00.000Z"
        },
        {
          "gameId": "gam_yyy",
          "round": "ROUND_32",
          "opponentSeed": 9,
          "won": true,
          "pointsAwarded": 15,
          "yourScore": 71,
          "opponentScore": 68,
          "completedAt": "2026-03-23T14:15:00.000Z"
        }
      ]
    },
    {
      "teamId": "tm_bbb222",
      "copies": 2,
      "pointsEarned": 70,
      "games": [
        {
          "gameId": "gam_zzz",
          "round": "ROUND_64",
          "opponentSeed": 12,
          "won": true,
          "pointsAwarded": 14,
          "yourScore": 77,
          "opponentScore": 70,
          "completedAt": "2026-03-21T21:00:00.000Z"
        }
      ]
    }
  ]
}
```

**Errors**:
| Status | When |
|--------|------|
| 400 | Missing `tournamentId` query parameter |
| 401 | No session / not authenticated |
| 403 | User is not a member of the league season |

## Event Handlers

### game.completed
**Source**: Tournament context (via event emitter)

**Payload**:
```json
{
  "gameId": "gam_xxx",
  "tournamentId": "trn_abc",
  "winnerId": "tm_aaa",
  "loserId": "tm_bbb",
  "winnerSeed": 1,
  "loserSeed": 16,
  "winnerScore": 82,
  "loserScore": 65,
  "round": "ROUND_64"
}
```

**Behavior**:
- Play-in round events: **skipped** (no scoring impact)
- Regular round events: invalidates standings cache for the tournament
- Retry: 3 attempts with exponential backoff
- Failure: Logged + captured to error monitoring. Does NOT throw (async, non-blocking).
