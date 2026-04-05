# Case Study: StrengthSimulator (Find The Lettuces)

> A working Roblox game analyzed as a sanity-check example. Demonstrates what "functional but not gold standard" looks like — good patterns to keep and anti-patterns to avoid.

**Repo**: [toneofgreat/StrengthSimulator](https://github.com/toneofgreat/StrengthSimulator)

---

## Game Overview

A collectible-hunting game where players explore 3 areas to find 55 hidden "lettuces" across 9 difficulty tiers. Features puzzles (Simon Says, color pads, switch walls, code doors, timed runs, button hunts), milestone rewards (speed boost, glow, jump boost, "Lettuce Master" title), and a global leaderboard.

**Stack**: Rojo + Luau, 3 source files, monolithic architecture.

---

## Architecture

```
src/
├── server/GameServer.server.lua    (2,174 lines — ALL server logic)
├── client/GameClient.client.lua    (979 lines — ALL client UI + input)
└── shared/LettuceConfig.lua        (254 lines — data definitions)
```

**Pattern**: Monolithic single-file-per-side. Everything in one place. No frameworks, no module decomposition.

---

## What Works Well (Keep These Patterns)

### 1. Clear Client-Server Separation
Server handles all game logic, persistence, and validation. Client handles only UI and input. Collection is touch-based on server-owned parts — client can't fake finding a lettuce.

### 2. Consistent UI Theme System
```lua
THEME = {
    Background = Color3.fromRGB(15, 15, 25),
    Panel = Color3.fromRGB(25, 25, 40),
    Accent = Color3.fromRGB(255, 180, 50),
    Text = Color3.fromRGB(240, 240, 240),
    -- ...
}
```
Single source of truth for all UI colors. Every panel uses this. Result: cohesive visual feel.

### 3. Factory Functions for World Building
```lua
makePart(parent, size, position, color, material)
makeWedge(parent, size, position, color, rotation)
makePalmTree(parent, position)
makeLamppost(parent, position)
buildObby(config) -- generates full platforming course from parameters
```
DRY principle applied to world generation. `buildObby` alone generates all 20+ platforming courses with different parameters.

### 4. Proper Data Persistence Lifecycle
- `PlayerAdded` → load from DataStore, merge with defaults, setup leaderstats
- Auto-save on meaningful events (lettuce found)
- `PlayerRemoving` → save and cleanup state tables
- `BindToClose` → save all on server shutdown

### 5. Thoughtful Difficulty Design
- 9 difficulty tiers with clear visual color coding
- Progressive content: easy lettuces on Spawn Island → extreme on Dark Realm
- Top 5 hardest show "???" instead of hints — mystery as reward
- Endgame obbies scale from 60 to 120+ platforms with shrinking sizes

### 6. Milestone Rewards as Motivation
4 milestones at 10/25/40/55 lettuces with tangible gameplay rewards (speed, jump, glow, title). Rewards are immediately noticeable and visible to other players.

### 7. Mobile Consideration
Custom ShiftLock button for touch devices — a detail many Roblox games skip.

---

## What to Improve (Avoid These Patterns)

### 1. Monolithic Files
**Problem**: 2,174-line server script, 979-line client script. All world generation, all puzzles, all data management, all remote handlers in a single file.

**Better approach**: Module-per-system architecture:
```
src/server/
├── init.server.luau              -- Bootstrap
├── Services/
│   ├── PlayerDataService.luau    -- Data persistence
│   ��── LettuceService.luau       -- Lettuce spawning + collection
│   ├── PuzzleService.luau        -- All puzzle logic
│   ├── RewardService.luau        -- Milestones + rewards
│   └── LeaderboardService.luau   -- Rankings
└── Builders/
    ├── SpawnIslandBuilder.luau
    ├── MountainBuilder.luau
    └── DarkRealmBuilder.luau
```

### 2. Hard-Coded Coordinates Everywhere
**Problem**: Every part position is a magic number:
```lua
makePart(ground, Vector3.new(180, 2, 180), Vector3.new(0, -2, 0), ...)
makePart(beach, Vector3.new(200, 0.5, 200), Vector3.new(0, -2.5, 0), ...)
```
This makes the world impossible to adjust without rewriting dozens of lines.

**Better approach**: Define areas as configuration tables with relative offsets:
```lua
local SpawnIsland = {
    origin = Vector3.new(0, 0, 0),
    size = Vector3.new(180, 2, 180),
    structures = {
        fountain = { offset = Vector3.new(0, 0, 0), ... },
        dock = { offset = Vector3.new(80, 0, -60), ... },
    },
}
```

### 3. Global Puzzle State
**Problem**: Code door is first-come-first-served — one player solves it, wall disappears for everyone.

**Better approach**: Per-player puzzle instances, or server-side validation that checks the player's own completion state.

### 4. No Remote Validation or Rate Limiting
**Problem**: No cooldowns on RemoteEvents. A client could spam `toggleSwitch` or `collectKey`.

**Better approach**:
```lua
local lastCall = {}
local COOLDOWN = 0.5

remote.OnServerEvent:Connect(function(player, ...)
    local now = tick()
    if lastCall[player.UserId] and (now - lastCall[player.UserId]) < COOLDOWN then
        return -- Rate limited
    end
    lastCall[player.UserId] = now
    -- Handle event...
end)
```

### 5. Shallow Data Cloning
**Problem**: Default data merge uses shallow copy — nested tables like `FoundLettuces` share references between the template and loaded data.

**Better approach**: Deep copy utility (see our template's `PlayerDataService.luau`).

### 6. Area Detection by Polling
**Problem**: Area detection runs every Heartbeat frame, comparing X coordinates against magic numbers (250, 750).

**Better approach**: Use invisible Region3 triggers or CollectionService-tagged zone volumes that fire on entry/exit.

### 7. Incomplete Puzzle Persistence
**Problem**: Simon Says progress, timed run completions, and button hunt state don't save to DataStore. Progress lost on rejoin.

**Better approach**: All gameplay-relevant state should flow through the data persistence layer.

### 8. Race Conditions on Lettuce Collection
**Problem**: `Touched` event can fire multiple times rapidly. While the server checks `not data.FoundLettuces[id]`, the async save + leaderboard update could trigger duplicates.

**Better approach**: Add a debounce set:
```lua
local collecting = {}
if collecting[playerId .. "_" .. lettuceId] then return end
collecting[playerId .. "_" .. lettuceId] = true
-- ... handle collection ...
task.delay(1, function() collecting[playerId .. "_" .. lettuceId] = nil end)
```

### 9. Orphaned Coroutines
**Problem**: Rainbow effect runs `task.spawn` with an infinite `while true` loop that never gets cleaned up.

**Better approach**: Use a Trove/cleanup pattern tied to the player's lifecycle.

---

## Scorecard

| Aspect | Score | Notes |
|---|---|---|
| Code Organization | 6/10 | Monolithic but logically sectioned |
| Readability | 7/10 | Clear naming, good comments |
| Performance | 8/10 | Efficient for single-server scope |
| Security | 5/10 | No rate limiting, global puzzle state |
| Scalability | 3/10 | Can't grow without major refactor |
| Maintainability | 5/10 | Hard to change one system without touching everything |
| Feature Completeness | 9/10 | 55 collectibles, 8 puzzle types, rewards, leaderboard |
| UI/UX | 8/10 | Themed, polished, mobile-aware |
| Data Persistence | 7/10 | Good basics, missing some puzzle state |
| Visual Design | 7/10 | Good atmosphere, consistent materials |

**Overall**: A **working, shippable game** that demonstrates many good instincts (server authority, themed UI, factory patterns, milestone progression). The main growth area is architectural — breaking the monolith into modules would make it maintainable, testable, and extensible.

---

## Key Takeaway for Future Agents

This game proves you can ship a complete, fun experience with simple architecture. But when building for longevity:

1. **Start modular** — even if the game is small, one file per system from day one
2. **Config tables, not magic numbers** — every coordinate, color, and timing should be in a config
3. **Persist everything meaningful** — if the player earned it, it must survive a rejoin
4. **Validate and rate-limit all remotes** — assume hostile clients
5. **Clean up what you spawn** — coroutines, connections, instances all need lifecycle management
