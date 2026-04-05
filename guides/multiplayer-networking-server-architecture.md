# Multiplayer Dynamics, Networking & Server Architecture in Roblox

> Comprehensive reference guide for AI agents building Roblox multiplayer games.
> Covers the client-server model, remote communication, data persistence, scaling patterns, social systems, and server performance optimization.

---

## Table of Contents

1. [Roblox Client-Server Model](#1-roblox-client-server-model)
2. [RemoteEvents & RemoteFunctions](#2-remoteevents--remotefunctions)
3. [Multiplayer Game Patterns](#3-multiplayer-game-patterns)
4. [Social Systems](#4-social-systems)
5. [Server Performance](#5-server-performance)
6. [Data Persistence](#6-data-persistence)
7. [Scaling Patterns](#7-scaling-patterns)

---

## 1. Roblox Client-Server Model

### 1.1 Architecture Overview

Roblox operates on a **server-authoritative client-server model**. The server maintains the canonical state of the experience. All connected clients receive a copy of the runtime data model and stay in sync through continuous **replication**.

- **Server**: Runs the authoritative data model, physics simulation, and game logic. All Scripts (server scripts) execute here.
- **Client**: Receives a replicated copy of the data model. LocalScripts and client-side ModuleScripts execute here. Handles rendering, input, UI, and local effects.

```
┌─────────────────────────────────────────────────────┐
│                     SERVER                          │
│  - Scripts (ServerScriptService, ServerStorage)     │
│  - Authoritative game state                         │
│  - Physics simulation (server-owned parts)          │
│  - DataStore / MemoryStore access                   │
│  - Replication engine                               │
├─────────────────────────────────────────────────────┤
│              ▲            │            ▼             │
│       RemoteEvents   Replication   RemoteEvents     │
│       (client→srv)   (state sync)  (srv→client)     │
├─────────────────────────────────────────────────────┤
│                    CLIENT(S)                        │
│  - LocalScripts (StarterPlayerScripts, StarterGui)  │
│  - Rendering, camera, input                         │
│  - Client-side prediction / effects                 │
│  - UI / HUD                                         │
└─────────────────────────────────────────────────────┘
```

### 1.2 What Runs Where

| Aspect | Server | Client |
|---|---|---|
| Script types | `Script`, server `ModuleScript` | `LocalScript`, client `ModuleScript` |
| Containers | `ServerScriptService`, `ServerStorage` | `StarterPlayerScripts`, `StarterGui`, `StarterCharacterScripts`, `ReplicatedFirst` |
| Data stores | Full access (`DataStoreService`, `MemoryStoreService`) | No access |
| Physics | Server-owned assemblies, authoritative simulation | Client-owned assemblies (network ownership), local effects |
| UI | Cannot create/modify UI | Full control over `PlayerGui` |
| Input | No direct access | `UserInputService`, `ContextActionService` |
| Camera | No direct access | Full control via `workspace.CurrentCamera` |
| Shared code | `ReplicatedStorage` (ModuleScripts accessible to both) | `ReplicatedStorage` |

### 1.3 Filtering Enabled (FE)

**Filtering Enabled is permanently on and cannot be disabled.** It is the foundational security layer of the Roblox networking model.

**What FE enforces:**
- Changes made by a client's LocalScript to the data model **do not replicate to the server or other clients** (with the exception of physics on network-owned parts).
- The server is the single source of truth. If a client modifies a property (e.g., moves a part, changes a value), only that client sees it.
- The only way for a client to affect server state is through **RemoteEvents** and **RemoteFunctions**.

**Why it matters:**
- Prevents exploiters from directly modifying game state (e.g., giving themselves items, teleporting, changing health).
- Forces developers to design all game-critical logic on the server.
- Client-side changes are purely cosmetic/local (effects, UI, camera).

**Key implication for developers:** Any action that must affect the game world for all players must go through the server. The client requests, the server validates and executes.

### 1.4 Replication Behavior

Replication is the process by which the server keeps all clients synchronized with the authoritative game state.

**Three replication directions:**

1. **Server to All Clients**: When the server creates, modifies, or destroys instances in replicated containers (`Workspace`, `ReplicatedStorage`, `Lighting`, etc.), those changes replicate to every connected client.

2. **Server to Specific Client**: Instances placed in a player's `PlayerGui`, `Backpack`, or `StarterGear` replicate only to that player.

3. **Client to Server (limited)**: Only physics data for **network-owned** parts replicates from client to server. Property changes made by LocalScripts do **not** replicate.

**Containers and replication rules:**

| Container | Replicates to clients? | Client scripts can access? |
|---|---|---|
| `Workspace` | Yes (subject to streaming) | Yes |
| `ReplicatedStorage` | Yes | Yes |
| `ReplicatedFirst` | Yes (first priority) | Yes |
| `Lighting` | Yes | Yes |
| `ServerScriptService` | No | No |
| `ServerStorage` | No | No |
| `StarterGui` | Cloned to `PlayerGui` per player | Yes (via PlayerGui) |
| `StarterPlayerScripts` | Cloned per player | Yes |

**With Streaming Enabled**, the server initially sends only a subset of `Workspace` content closest to the player's character. Additional content streams in/out based on proximity. See [Section 5.5](#55-instance-streaming) for details.

### 1.5 Network Ownership

Network ownership determines which machine (server or a specific client) simulates the physics for an unanchored `BasePart` or assembly. This is critical for performance and responsiveness.

**Automatic behavior (default):**
- The server owns all `BasePart` instances by default.
- The engine automatically assigns ownership to clients based on proximity to their character and client hardware capacity.
- Parts closer to a player's character are more likely to become player-owned.
- Anchored parts are **always** server-owned and cannot have their ownership changed.

**Manual control:**

```lua
-- Server script only
local part = workspace.SomePart

-- Assign ownership to a specific player (smoother physics for that player)
part:SetNetworkOwner(player)

-- Assign ownership to the server (authoritative, but may be jittery for clients)
part:SetNetworkOwner(nil)

-- Revert to automatic ownership assignment
part:SetNetworkOwnershipAuto()

-- Query current owner
local owner = part:GetNetworkOwner() -- Returns Player or nil (server)
```

**Vehicle pattern** (common use case):

```lua
local Players = game:GetService("Players")

local vehicleSeat = script.Parent
vehicleSeat.Changed:Connect(function(prop)
    if prop == "Occupant" then
        local humanoid = vehicleSeat.Occupant
        if humanoid then
            local player = Players:GetPlayerFromCharacter(humanoid.Parent)
            if player then
                vehicleSeat:SetNetworkOwner(player)
            end
        else
            vehicleSeat:SetNetworkOwnershipAuto()
        end
    end
end)
```

**Assembly behavior**: Setting ownership on one part of an unanchored mechanism sets it for every assembly in that mechanism. Anchoring an assembly transfers its ownership to the server.

**Security concern**: Clients with network ownership can send fraudulent physics data (teleporting parts, bypassing collision). Always validate game-critical interactions on the server rather than trusting physics replication.

### 1.6 Latency Considerations

- Most Roblox players experience **100-300ms** of network latency.
- Studio supports testing with configurable simulated latency (Network settings, Alt+S on Windows).
- Design gameplay that feels responsive despite latency: use client-side prediction for movement, play animations immediately on the client, and reconcile with server state.

---

## 2. RemoteEvents & RemoteFunctions

### 2.1 Overview and When to Use Each

Remote communication is the **only legitimate way** for clients to communicate with the server (and vice versa) under Filtering Enabled.

| Feature | `RemoteEvent` | `RemoteFunction` | `UnreliableRemoteEvent` |
|---|---|---|---|
| Direction | One-way (fire and forget) | Two-way (call and wait for return) | One-way (fire and forget) |
| Delivery | Reliable, ordered | Reliable, ordered | Unreliable, unordered |
| Yielding | Does not yield caller | Yields caller until response | Does not yield caller |
| Use case | Actions, notifications, state updates | Requests needing a response | Frequent ephemeral updates (position sync, effects) |
| Payload limit | ~1 KB recommended, practical soft limit | Same as RemoteEvent | **900 bytes hard limit** (dropped if exceeded) |

**Placement**: Create Remote instances in `ReplicatedStorage` (accessible to both client and server).

### 2.2 RemoteEvent Patterns

**Client to Server** (most common -- player actions):

```lua
-- ReplicatedStorage/Remotes/AttackRemote (RemoteEvent)

-- CLIENT (LocalScript)
local remote = game.ReplicatedStorage.Remotes.AttackRemote
remote:FireServer(targetId, weaponSlot)

-- SERVER (Script)
local remote = game.ReplicatedStorage.Remotes.AttackRemote
remote.OnServerEvent:Connect(function(player, targetId, weaponSlot)
    -- 'player' is automatically provided as the first argument
    -- VALIDATE everything before acting
    if typeof(targetId) ~= "number" then return end
    if typeof(weaponSlot) ~= "number" then return end
    -- Process attack...
end)
```

**Server to Specific Client** (UI updates, personal notifications):

```lua
-- SERVER
remote:FireClient(player, "LevelUp", newLevel)

-- CLIENT
remote.OnClientEvent:Connect(function(eventType, data)
    -- Update UI
end)
```

**Server to All Clients** (broadcasts):

```lua
-- SERVER
remote:FireAllClients("RoundStart", roundNumber, timeLimit)
```

### 2.3 RemoteFunction Patterns

**Client to Server** (requesting data):

```lua
-- CLIENT
local result = remote:InvokeServer("GetInventory")

-- SERVER
remote.OnServerInvoke = function(player, action)
    if action == "GetInventory" then
        return playerData[player.UserId].Inventory
    end
end
```

**Server to Client**: **Strongly discouraged.** Risks include:
- Client errors propagate to the server
- Client disconnections cause infinite yields on the server
- Exploiters can intentionally hang the callback to freeze server threads

If you need server-initiated two-way communication, use two RemoteEvents instead.

### 2.4 UnreliableRemoteEvent

Best for **high-frequency, ephemeral data** where missing a packet is acceptable:

```lua
-- ReplicatedStorage/Remotes/PositionSync (UnreliableRemoteEvent)

-- CLIENT: Send position updates every frame
local unreliable = game.ReplicatedStorage.Remotes.PositionSync
game:GetService("RunService").Heartbeat:Connect(function()
    unreliable:FireServer(character.PrimaryPart.CFrame)
end)
```

**Key characteristics:**
- Payload exceeding **~900 bytes** is silently dropped.
- Uses UDP without retransmission overhead -- lower latency under packet loss.
- No ordering guarantees -- later-sent packets may arrive before earlier ones.
- Same throttle limit as RemoteEvent: approximately **500 requests per second per client** (shared across all remote instances of the same type).

**Use for**: Position interpolation, particle effects, sound cues, cosmetic hit indicators, cursor positions, voice chat proximity data.

**Do not use for**: Purchases, damage, inventory changes, chat messages, anything requiring guaranteed delivery.

### 2.5 Argument Serialization Constraints

When data is sent through remotes, it is serialized. Key restrictions:

| Constraint | Behavior |
|---|---|
| Non-string table keys | Automatically converted to strings |
| Functions | Become `nil` |
| Mixed tables (numeric + string keys) | Unreliable; use one indexing style only |
| Metatables | Stripped entirely |
| Non-replicated instances | Become `nil` (e.g., `ServerStorage` children sent to client) |
| `nil` in table sequences | Truncates the array at the first `nil` |
| Table identity | Copied; received table is a different object |
| Cyclic references | Will error |

**Serializable types**: `number`, `string`, `boolean`, `nil`, `table` (with above caveats), `CFrame`, `Vector3`, `Vector2`, `Color3`, `BrickColor`, `UDim2`, `UDim`, `Enum` items, `Instance` references (if replicated), `buffer`, `NumberRange`, `NumberSequence`, `ColorSequence`, `Ray`, `Rect`, `Region3`.

### 2.6 Security: Never Trust the Client

**Golden rule**: The server must independently validate every piece of data received from clients. Assume all client data is potentially fabricated by an exploiter.

**Validation checklist for every OnServerEvent handler:**

1. **Type checking**: Verify `typeof()` for every argument.
2. **Range validation**: Numbers within expected bounds.
3. **String sanitization**: Length limits, no embedded control characters.
4. **Table validation**: Check each index individually; never unpack untrusted tables blindly.
5. **Ownership verification**: Does this player actually own this item/have this ability?
6. **Proximity checks**: Is the player close enough to interact with this object?
7. **State validation**: Is the player alive? Is the round active? Is the action valid in the current game state?
8. **Cooldown enforcement**: Server-side cooldowns prevent action spam.

```lua
-- COMPREHENSIVE VALIDATION EXAMPLE
remote.OnServerEvent:Connect(function(player, action, targetName, amount)
    -- 1. Type check
    if typeof(action) ~= "string" then return end
    if typeof(targetName) ~= "string" then return end
    if typeof(amount) ~= "number" then return end

    -- 2. Range check
    if amount <= 0 or amount > 1000 or amount ~= math.floor(amount) then return end

    -- 3. String length
    if #action > 50 or #targetName > 50 then return end

    -- 4. State check
    if not playerIsAlive(player) then return end

    -- 5. Cooldown check
    if not checkCooldown(player, action) then return end

    -- 6. Business logic validation
    if action == "Trade" then
        local playerData = getPlayerData(player)
        if not playerData or playerData.Gold < amount then return end
        -- Process trade...
    end
end)
```

### 2.7 Rate Limiting Patterns

Server-side rate limiting prevents remote spam from overwhelming the server:

```lua
-- Rate limiter module
local RateLimiter = {}
local cooldowns = {} -- { [userId] = { [remoteName] = lastFireTime } }

function RateLimiter.check(player, remoteName, minInterval)
    local userId = player.UserId
    local now = tick()

    if not cooldowns[userId] then
        cooldowns[userId] = {}
    end

    local lastFire = cooldowns[userId][remoteName]
    if lastFire and (now - lastFire) < minInterval then
        return false -- Rate limited
    end

    cooldowns[userId][remoteName] = now
    return true -- Allowed
end

-- Clean up on player leave
game.Players.PlayerRemoving:Connect(function(player)
    cooldowns[player.UserId] = nil
end)

return RateLimiter
```

Usage:

```lua
local RateLimiter = require(path.to.RateLimiter)

remote.OnServerEvent:Connect(function(player, ...)
    if not RateLimiter.check(player, "Attack", 0.2) then return end
    -- Process attack...
end)
```

### 2.8 Common Anti-Exploit Patterns

| Pattern | Description |
|---|---|
| **Server-side state machine** | Track player state (idle, attacking, trading) on server; reject actions invalid for current state |
| **Server-side inventory** | Never let clients tell the server what they have; server tracks all items |
| **Server-side damage calculation** | Client sends intent ("attack target X"), server calculates damage using server-side positions and stats |
| **Proximity validation** | Verify player is within interaction range using server-side character position |
| **Action queuing** | Process one action at a time per player to prevent race conditions |
| **Honeypot remotes** | Create unused remotes that only exploiters would fire; flag or kick on fire |
| **Sequence validation** | Require actions in a valid order (e.g., must open chest before looting) |

---

## 3. Multiplayer Game Patterns

### 3.1 Lobby / Matchmaking Systems

**Same-Server Lobby** (simplest approach):

```lua
-- Server Script: Simple queue-based matchmaking within one server
local queue = {}
local REQUIRED_PLAYERS = 4

local function addToQueue(player)
    if table.find(queue, player) then return end
    table.insert(queue, player)

    if #queue >= REQUIRED_PLAYERS then
        local matchPlayers = {}
        for i = 1, REQUIRED_PLAYERS do
            table.insert(matchPlayers, table.remove(queue, 1))
        end
        startMatch(matchPlayers)
    end
end

local function removeFromQueue(player)
    local idx = table.find(queue, player)
    if idx then table.remove(queue, idx) end
end

game.Players.PlayerRemoving:Connect(removeFromQueue)
```

**Cross-Server Matchmaking** (using MemoryStoreService):

```lua
local MemoryStoreService = game:GetService("MemoryStoreService")
local TeleportService = game:GetService("TeleportService")
local MessagingService = game:GetService("MessagingService")

local matchQueue = MemoryStoreService:GetSortedMap("MatchQueue_1v1")
local MATCH_PLACE_ID = 123456789
local REQUIRED_PLAYERS = 2
local QUEUE_TTL = 120 -- seconds before queue entry expires

-- Add player to cross-server queue
local function joinQueue(player)
    local success, err = pcall(function()
        matchQueue:SetAsync(tostring(player.UserId), {
            userId = player.UserId,
            serverId = game.JobId,
            joinedAt = os.time(),
        }, QUEUE_TTL)
    end)
end

-- Check queue and create matches (run on a designated "host" server or periodically)
local function processQueue()
    local success, entries = pcall(function()
        return matchQueue:GetRangeAsync(
            Enum.SortDirection.Ascending,
            REQUIRED_PLAYERS
        )
    end)

    if success and entries and #entries >= REQUIRED_PLAYERS then
        -- Reserve a private server
        local code = TeleportService:ReserveServer(MATCH_PLACE_ID)

        -- Collect matched players and notify their servers
        local matchedUserIds = {}
        for i = 1, REQUIRED_PLAYERS do
            table.insert(matchedUserIds, entries[i].value.userId)
            pcall(function()
                matchQueue:RemoveAsync(entries[i].key)
            end)
        end

        -- Broadcast teleport instruction to all servers
        MessagingService:PublishAsync("MatchFound", {
            userIds = matchedUserIds,
            accessCode = code,
            placeId = MATCH_PLACE_ID,
        })
    end
end

-- Listen for match notifications on every server
MessagingService:SubscribeAsync("MatchFound", function(message)
    local data = message.Data
    for _, userId in ipairs(data.userIds) do
        local player = game.Players:GetPlayerByUserId(userId)
        if player then
            TeleportService:TeleportToPrivateServer(
                data.placeId,
                data.accessCode,
                {player}
            )
        end
    end
end)
```

### 3.2 Team-Based Gameplay

```lua
-- Server Script: Auto-balance teams
local Teams = game:GetService("Teams")

local function assignTeam(player)
    local teamA = Teams.Red:GetPlayers()
    local teamB = Teams.Blue:GetPlayers()

    if #teamA <= #teamB then
        player.Team = Teams.Red
    else
        player.Team = Teams.Blue
    end
end

game.Players.PlayerAdded:Connect(assignTeam)

-- Team-specific chat uses TextChatService's RBXTeam channel automatically
-- Team-specific RemoteEvent filtering:
remote.OnServerEvent:Connect(function(player, ...)
    -- Broadcast to teammates only
    for _, teammate in ipairs(player.Team:GetPlayers()) do
        if teammate ~= player then
            clientRemote:FireClient(teammate, ...)
        end
    end
end)
```

### 3.3 PvP Balancing Strategies

| Strategy | Implementation |
|---|---|
| **Stat normalization** | Equalize base stats in PvP zones; gear provides marginal advantages |
| **Skill-based matchmaking (SBMM)** | Track Elo/MMR in DataStores; match players within rating bands using MemoryStoreService queues |
| **Time-to-kill (TTK) tuning** | Server calculates all damage; adjust weapon stats server-side without client updates |
| **Cooldown management** | All ability cooldowns tracked server-side; clients show visual timers |
| **Anti-snowball mechanics** | Diminishing returns on stat stacking; catch-up mechanics for losing teams |
| **Latency compensation** | Server-side hit validation using recent position history (lag compensation buffer) |

**Elo Rating Example:**

```lua
local K_FACTOR = 32

local function calculateEloChange(ratingA, ratingB, scoreA)
    local expectedA = 1 / (1 + 10 ^ ((ratingB - ratingA) / 400))
    return math.floor(K_FACTOR * (scoreA - expectedA))
end

-- After a match: scoreA = 1 for win, 0 for loss, 0.5 for draw
local change = calculateEloChange(playerARating, playerBRating, 1)
playerARating = playerARating + change
playerBRating = playerBRating - change
```

### 3.4 Co-op Mechanics

Principles for co-op that feels good:

- **Shared objectives with individual contribution tracking**: Everyone works toward the same goal, but each player sees their contribution.
- **Complementary roles**: Tank/healer/DPS archetypes where players depend on each other.
- **Proximity bonuses**: Buffs when teammates are nearby, encouraging grouping.
- **Revive mechanics**: Downed state instead of instant death; teammates can revive.
- **Shared resource pools**: Team bank/inventory that anyone can contribute to or withdraw from (server-validated).
- **Synchronized events**: Countdown timers broadcast via `FireAllClients` ensure all players experience events simultaneously.
- **Difficulty scaling**: Adjust enemy count/health based on `#game.Players:GetPlayers()`.

```lua
-- Server: Difficulty scaling based on player count
local function getEnemyHealthMultiplier()
    local playerCount = #game.Players:GetPlayers()
    return 1 + (playerCount - 1) * 0.5 -- +50% HP per additional player
end
```

### 3.5 Spectator Systems

```lua
-- Client LocalScript: Spectator camera system
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

local spectating = false
local spectateIndex = 1
local alivePlayers = {}

local function getAlivePlayers()
    local alive = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character
           and player.Character:FindFirstChild("Humanoid")
           and player.Character.Humanoid.Health > 0 then
            table.insert(alive, player)
        end
    end
    return alive
end

local function startSpectating()
    spectating = true
    alivePlayers = getAlivePlayers()
    if #alivePlayers == 0 then return end

    spectateIndex = 1
    local target = alivePlayers[spectateIndex]
    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = target.Character:FindFirstChild("Humanoid")
end

local function nextPlayer()
    alivePlayers = getAlivePlayers()
    if #alivePlayers == 0 then return end
    spectateIndex = (spectateIndex % #alivePlayers) + 1
    local target = alivePlayers[spectateIndex]
    camera.CameraSubject = target.Character:FindFirstChild("Humanoid")
end

local function stopSpectating()
    spectating = false
    camera.CameraType = Enum.CameraType.Custom
    if localPlayer.Character then
        camera.CameraSubject = localPlayer.Character:FindFirstChild("Humanoid")
    end
end
```

### 3.6 Leaderboards and Rankings

**In-Game Leaderboard (leaderstats):**

```lua
-- Server: Standard leaderstats (appears in player list)
game.Players.PlayerAdded:Connect(function(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local kills = Instance.new("IntValue")
    kills.Name = "Kills"
    kills.Value = 0
    kills.Parent = leaderstats
end)
```

**Global Leaderboard (OrderedDataStore):**

See [Section 6.5](#65-ordereddatastore-for-leaderboards) for full implementation.

---

## 4. Social Systems

### 4.1 Friend Invite Systems

Roblox provides `SocialService` for platform-native invite flows:

```lua
-- Client LocalScript
local SocialService = game:GetService("SocialService")
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

-- Check if player can send invites before showing invite UI
local function promptInvite()
    local success, canInvite = pcall(function()
        return SocialService:CanSendGameInviteAsync(localPlayer)
    end)

    if success and canInvite then
        SocialService:PromptGameInvite(localPlayer)
    end
end

-- Listen for invite prompt closure
SocialService.GameInvitePromptClosed:Connect(function(player, recipientIds)
    -- recipientIds contains who was invited
end)
```

**Additional SocialService capabilities:**
- `PromptPhoneBook(player, tag)` -- Opens friend phone book for call invites.
- `PromptLinkSharingAsync(player, options)` -- Generates shareable experience links with custom launch data.
- `CanSendCallInviteAsync(player)` -- Check eligibility before opening phone book.
- `OnCallInviteInvoked` -- Callback for processing incoming call joins; returns `{PlaceId, ReservedServerAccessCode}`.

### 4.2 Party / Group Mechanics

Roblox has a native **Party system** (up to 6 friends) managed by the platform. Developers can query party data:

```lua
-- Server Script
local SocialService = game:GetService("SocialService")

-- Get all party members on this server for a given party
local function getPartyMembers(partyId)
    local success, players = pcall(function()
        return SocialService:GetPlayersByPartyId(partyId)
    end)
    if success then
        return players -- Array of Player instances on this server
    end
    return {}
end

-- Get full party info across all servers
local function getFullPartyInfo(partyId)
    local success, members = pcall(function()
        return SocialService:GetPartyAsync(partyId)
    end)
    if success then
        -- Each member: { UserId, PlaceId, JobId, PrivateServerId, ReservedServerAccessCode }
        return members
    end
    return {}
end
```

**Custom party/group systems** for game-specific groups (guilds, squads):

```lua
-- Server: Party system using server-side state
local parties = {} -- { [partyId] = { leader = userId, members = {userId, ...} } }

local function createParty(leader)
    local partyId = game:GetService("HttpService"):GenerateGUID(false)
    parties[partyId] = {
        leader = leader.UserId,
        members = { leader.UserId },
    }
    return partyId
end

local function joinParty(player, partyId)
    local party = parties[partyId]
    if not party then return false, "Party not found" end
    if #party.members >= 4 then return false, "Party full" end
    table.insert(party.members, player.UserId)
    return true
end
```

### 4.3 Chat Integration and Moderation

Roblox uses **TextChatService** (the legacy chat system is fully deprecated as of 2025).

**Default channels:**

| Channel Name | Purpose |
|---|---|
| `RBXGeneral` | Main public chat |
| `RBXSystem` | System messages (combined with General tab) |
| `RBXTeam` | Team-only chat (auto-filtered by player Team) |
| `RBXWhisper` | Direct messages between players |

**Custom chat channels:**

```lua
-- Server Script
local TextChatService = game:GetService("TextChatService")

local tradeChannel = Instance.new("TextChannel")
tradeChannel.Name = "TradeChat"
tradeChannel.Parent = TextChatService

-- Add player to channel
tradeChannel:AddUserAsync(player.UserId)
```

**Text filtering**: Roblox automatically filters all chat messages through `TextChatService`. Developers do **not** need to implement their own profanity filter. All user-generated text displayed to other players must go through Roblox's text filtering (`TextService:FilterStringAsync()` for non-chat text).

**Custom message styling:**

```lua
-- Client: Customize chat message appearance
local TextChatService = game:GetService("TextChatService")

TextChatService.OnChatWindowAdded = function(message)
    local props = Instance.new("ChatWindowMessageProperties")

    -- VIP prefix
    if isVIP(message.TextSource) then
        props.PrefixText = '<font color="#FFD700">[VIP]</font> ' .. message.PrefixText
    end

    return props
end
```

**NPC/System messages:**

```lua
-- Server: Send system message
local generalChannel = TextChatService:FindFirstChild("TextChannels")
    and TextChatService.TextChannels:FindFirstChild("RBXGeneral")

if generalChannel then
    generalChannel:DisplaySystemMessage("Round starting in 10 seconds!")
end
```

### 4.4 Trading Between Players

Player-to-player trading must be entirely server-authoritative:

```lua
-- Server Script: Secure trading system
local activeTrades = {} -- { [tradeId] = { initiator, recipient, offers, accepted } }

local function initiateTrade(player1, player2)
    local tradeId = HttpService:GenerateGUID(false)
    activeTrades[tradeId] = {
        players = { player1.UserId, player2.UserId },
        offers = { [player1.UserId] = {}, [player2.UserId] = {} },
        accepted = { [player1.UserId] = false, [player2.UserId] = false },
        locked = false,
    }
    return tradeId
end

local function addItemToTrade(player, tradeId, itemId)
    local trade = activeTrades[tradeId]
    if not trade or trade.locked then return false end

    -- VALIDATE: Does the player actually own this item?
    local playerData = getPlayerData(player)
    if not playerHasItem(playerData, itemId) then return false end

    -- Reset acceptances when offer changes
    trade.accepted[trade.players[1]] = false
    trade.accepted[trade.players[2]] = false

    table.insert(trade.offers[player.UserId], itemId)
    return true
end

local function acceptTrade(player, tradeId)
    local trade = activeTrades[tradeId]
    if not trade then return false end

    trade.accepted[player.UserId] = true

    -- Both accepted? Execute trade atomically
    if trade.accepted[trade.players[1]] and trade.accepted[trade.players[2]] then
        executeTrade(trade) -- Server moves items between inventories
        activeTrades[tradeId] = nil
    end
end
```

**Critical trading rules:**
- Server validates item ownership at trade execution time (not just offer time).
- Session-locked data (ProfileStore) prevents item duplication across servers.
- Reset acceptance flags whenever either party modifies their offer.
- Implement trade logging for rollback capability.

### 4.5 Guilds / Clans / Teams

For persistent guild systems, combine DataStores with MemoryStoreService:

```lua
-- DataStore: Persistent guild data
-- Key: "Guild_<guildId>"
-- Value: { name, leader, officers = {}, members = {}, settings = {}, createdAt }

-- MemoryStoreService: Real-time guild state
-- SortedMap "GuildOnline_<guildId>": Online members and their servers
-- Enables cross-server guild chat via MessagingService topics

local function createGuild(player, guildName)
    local guildId = HttpService:GenerateGUID(false)
    local guildData = {
        name = guildName,
        leader = player.UserId,
        officers = {},
        members = { player.UserId },
        settings = { maxMembers = 50, joinPolicy = "invite" },
        createdAt = os.time(),
    }

    local guildStore = DataStoreService:GetDataStore("Guilds")
    guildStore:SetAsync("Guild_" .. guildId, guildData)

    -- Update player's data to reference guild
    local playerData = getPlayerData(player)
    playerData.GuildId = guildId

    return guildId
end
```

### 4.6 Social Spaces (Hubs, Lobbies)

Design patterns for social hub areas:

- **Spawn area**: Central gathering point where new players load in; keep instance count low for fast loading.
- **Activity zones**: Separate areas for different activities (shops, mini-games, dueling arenas) using invisible trigger volumes.
- **Proximity-based features**: Use `Player:DistanceFromCharacter()` or magnitude checks to enable interactions when players are close.
- **Social emotes**: Trigger animations through an emote wheel (LocalScript plays animation, replicated via `Humanoid:LoadAnimation()`).
- **Notice boards / Billboards**: `BillboardGui` attached to world objects for persistent player messages or announcements.

---

## 5. Server Performance

### 5.1 Server Tick Rate and Heartbeat

Roblox servers target **60 Hz** for the game loop (Heartbeat). The physics engine runs at **240 Hz** (fixed stepping) by default.

```lua
local RunService = game:GetService("RunService")

-- Server Heartbeat: fires every frame (~60 Hz)
-- deltaTime is the time since the last Heartbeat
RunService.Heartbeat:Connect(function(deltaTime)
    -- Use deltaTime for frame-independent logic
    -- WARNING: Keep computation minimal here; runs every frame
end)

-- Stepped: fires before physics simulation
RunService.Stepped:Connect(function(simulationTime, deltaTime)
    -- Pre-physics logic
end)
```

**Optimization rules:**
- **Never** do expensive computation in Heartbeat/Stepped connections unless absolutely required.
- Use `task.wait(interval)` loops for logic that doesn't need per-frame updates.
- Distribute work across frames with coroutines or `task.defer()`.
- Monitor server frame time via the MicroProfiler (Ctrl+F6) or `Stats().HeartbeatTimeMs`.

### 5.2 Physics Optimization

**Anchor static objects**: Any part that should not move must be anchored. Unanchored parts consume physics simulation budget even if stationary.

```lua
-- Anchor all decorative/static parts at game start
for _, part in ipairs(workspace.Map:GetDescendants()) do
    if part:IsA("BasePart") and not part:GetAttribute("Dynamic") then
        part.Anchored = true
    end
end
```

**Collision fidelity** (cheapest to most expensive):
1. `Box` -- Cheapest, axis-aligned bounding box
2. `Hull` -- Convex hull approximation
3. `Default` -- Engine-chosen balance
4. `PreciseConvexDecomposition` -- Most expensive, accurate collisions

**Physics stepping modes:**
- **Fixed** (default): 240 Hz, consistent but expensive.
- **Adaptive**: Dynamically adjusts step rate based on workload. Use `workspace:SetAdaptivePhysicsSteppingEnabled(true)` for better performance with many assemblies.

**Additional tips:**
- Minimize constraints and joints in mechanisms.
- Set `CanCollide = false` on parts that don't need collision (use `CanTouch` for trigger zones).
- Use `CollisionGroup` to disable unnecessary collision pairs.
- Parts that are both anchored and `CanCollide = false` have near-zero cost.

### 5.3 Humanoid Optimization

`Humanoid` carries significant computation cost. Optimize NPC usage:

```lua
-- Disable unused Humanoid states for NPCs
local humanoid = npc:FindFirstChild("Humanoid")
humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
-- Disable all states not needed for this NPC type

-- For purely visual NPCs (shopkeepers, decorative):
-- Use AnimationController instead of Humanoid
local animController = Instance.new("AnimationController")
animController.Parent = npcModel
-- Load and play animations without Humanoid overhead
```

**NPC pooling**: Instead of creating/destroying NPCs, maintain a pool and reuse them:

```lua
local npcPool = {}

local function getNPC()
    if #npcPool > 0 then
        return table.remove(npcPool)
    end
    return createNewNPC()
end

local function returnNPC(npc)
    npc.Parent = game.ServerStorage -- Remove from workspace
    table.insert(npcPool, npc)
end
```

### 5.4 Reducing Network Traffic

| Technique | Description |
|---|---|
| **Client-side effects** | Play particles, sounds, tweens on client only; don't replicate visual-only changes |
| **Throttle RemoteEvents** | Send position updates at 10-20 Hz, not every frame |
| **Delta compression** | Only send values that changed, not full state |
| **Batch messages** | Combine multiple small updates into one RemoteEvent fire |
| **Use UnreliableRemoteEvent** | For ephemeral high-frequency data (see Section 2.4) |
| **Client-side tweening** | Use `TweenService` on client rather than server to avoid replication jitter |
| **Minimize instance creation** | Creating/destroying instances in Workspace replicates to all clients |
| **Attribute batching** | Set multiple attributes before parenting to Workspace |

```lua
-- BAD: Server-side tween (replicates jittery position updates)
TweenService:Create(door, TweenInfo.new(1), {CFrame = openCFrame}):Play()

-- GOOD: Tell clients to tween locally
doorRemote:FireAllClients("OpenDoor", doorId, openCFrame, 1)

-- Client handles the tween smoothly
doorRemote.OnClientEvent:Connect(function(action, doorId, targetCFrame, duration)
    if action == "OpenDoor" then
        local door = workspace.Doors:FindFirstChild(doorId)
        TweenService:Create(door, TweenInfo.new(duration), {CFrame = targetCFrame}):Play()
    end
end)
```

### 5.5 Instance Streaming

Instance streaming dynamically loads/unloads 3D content in `Workspace` based on player proximity, significantly improving load times and memory usage.

**Configuration** (Studio properties on `Workspace`, cannot be set via script):

| Property | Description | Recommendation |
|---|---|---|
| `StreamingEnabled` | Master toggle (default: on for new places) | Keep enabled for large worlds |
| `StreamingMinRadius` | Minimum guaranteed loaded radius | Lower = less memory, but risk of pop-in |
| `StreamingTargetRadius` | Target loaded radius (engine may exceed this) | Must be > StreamingMinRadius |
| `StreamOutBehavior` | `LowMemory` (conservative) or `Opportunistic` (aggressive) | `Opportunistic` for open worlds |
| `StreamingIntegrityMode` | Behavior when player enters unloaded area | `PauseOutsideLoadedArea` for safety |
| `ModelStreamingBehavior` | `Legacy` or `Improved` for nonatomic model handling | `Improved` recommended |

**Model streaming modes** (set per-model via `ModelStreamingMode`):

| Mode | Behavior |
|---|---|
| `Nonatomic` (default) | Parts stream independently; model container replicates on join |
| `Atomic` | All descendants stream together when one part enters radius |
| `Persistent` | Always loaded for all players; never streams out. **Use sparingly.** |
| `PersistentPerPlayer` | Persistent for designated players via `Model:AddPersistentPlayer()` |

**Replication focus control:**

```lua
-- Server: Set custom streaming focus (e.g., for a vehicle camera)
player.ReplicationFocus = vehicleModel.PrimaryPart

-- Server: Add additional focus points
player:AddReplicationFocus(objectiveMarker)
player:RemoveReplicationFocus(objectiveMarker)
```

**Warning**: Each additional replication focus increases server workload. A single player with 9 dynamic foci generates load comparable to 10 moving players.

**Key behaviors:**
- Streaming out parents instances to `nil` (not destroyed); Luau references remain valid.
- Client-created instances are exempt from streaming out unless parented under server-created instances.
- Physical assemblies stream in as complete units with their Constraints and Attachments.
- Anchored assemblies only stream the parts within radius.

### 5.6 Memory Management

**Server memory formula**: `6.4 GB + 50 MB * (peak player count)`

**Common memory leak sources and fixes:**

```lua
-- LEAK: Event connections not cleaned up
local connection
connection = part.Touched:Connect(function(hit)
    -- This connection persists even if 'part' is destroyed
end)
-- FIX: Disconnect when done
connection:Disconnect()

-- LEAK: Player data not cleaned up
local playerCache = {}
game.Players.PlayerAdded:Connect(function(player)
    playerCache[player.UserId] = { ... }
end)
-- FIX: Always clean up on PlayerRemoving
game.Players.PlayerRemoving:Connect(function(player)
    playerCache[player.UserId] = nil
end)

-- LEAK: Accumulated table data
local eventLog = {}
someEvent:Connect(function(data)
    table.insert(eventLog, data) -- Grows forever!
end)
-- FIX: Cap the table or use a ring buffer
local MAX_LOG = 1000
if #eventLog > MAX_LOG then
    table.remove(eventLog, 1)
end
```

**Enable player character cleanup:**
Set `Workspace.PlayerCharacterDestroyBehavior` to `Enabled` or manually destroy character models on `PlayerRemoving`.

### 5.7 Player Count Optimization

For high-player-count servers (50+ players):

- **Reduce per-player instance count**: Minimize accessories, particle effects, and trails on characters.
- **LOD for distant players**: Hide cosmetic details for players far from the camera (client-side).
- **Throttle per-player updates**: Don't send individual RemoteEvents to every player every frame; batch and throttle.
- **Spatial partitioning**: Only replicate detailed state for players in the same zone.
- **Server-side animation**: Play NPC animations on client instead of server to reduce replication.
- **Use native code generation**: Enable in script properties for computationally heavy server scripts.

---

## 6. Data Persistence

### 6.1 DataStoreService Fundamentals

`DataStoreService` provides persistent key-value storage accessible **only from server scripts**.

**Core operations:**

```lua
local DataStoreService = game:GetService("DataStoreService")
local playerStore = DataStoreService:GetDataStore("PlayerData")

-- GET: Read data
local success, data = pcall(function()
    return playerStore:GetAsync("Player_" .. userId)
end)

-- SET: Write data (risks overwriting concurrent changes)
local success, err = pcall(function()
    playerStore:SetAsync("Player_" .. userId, playerData)
end)

-- UPDATE: Atomic read-modify-write (preferred for concurrent access)
local success, err = pcall(function()
    playerStore:UpdateAsync("Player_" .. userId, function(currentData)
        -- This callback CANNOT yield (no task.wait, no async calls)
        currentData = currentData or getDefaultData()
        currentData.Coins = currentData.Coins + 100
        return currentData
    end)
end)

-- INCREMENT: Atomic integer increment
local success, newValue = pcall(function()
    return playerStore:IncrementAsync("Player_" .. userId .. "_Visits", 1)
end)

-- REMOVE: Delete and return
local success, removedData = pcall(function()
    return playerStore:RemoveAsync("Player_" .. userId)
end)
```

### 6.2 Limits and Throttling

**Data size limits:**

| Limit | Value |
|---|---|
| Key name | 50 characters max |
| Data store name | 50 characters max |
| Scope | 50 characters max |
| Value size per key | **4 MB** (4,194,304 bytes) |
| Metadata key name | 50 characters |
| Metadata value | 250 characters |
| Metadata total | 300 characters combined |

**Request budget (per minute, per server) -- current through March 2026:**

| Operation | Budget Formula |
|---|---|
| `GetAsync` | 60 + (numPlayers x 10) |
| `SetAsync` / `UpdateAsync` / `RemoveAsync` / `IncrementAsync` | 60 + (numPlayers x 10) |
| `GetSortedAsync` | 5 + (numPlayers x 2) |
| `GetVersionAsync` | 5 + (numPlayers x 2) |
| `ListKeysAsync` / `ListDataStoresAsync` | 5 + (numPlayers x 2) |

**Experience-level limits (April 2026+):**

| Operation | Budget Formula |
|---|---|
| Standard Read | 250 + (concurrentUsers x 40) |
| Standard Write | 250 + (concurrentUsers x 20) |
| Standard List | 10 + (concurrentUsers x 2) |
| Ordered Read | 250 + (concurrentUsers x 40) |
| Ordered Write | 250 + (concurrentUsers x 20) |

**Per-key throughput**: 25 MB/min read, 4 MB/min write.

**Always wrap in pcall:**

```lua
local success, result = pcall(function()
    return store:GetAsync(key)
end)
if not success then
    warn("DataStore error:", result)
    -- Implement retry with exponential backoff
end
```

### 6.3 Session Locking (Preventing Data Loss)

Session locking prevents the critical race condition where two servers read/write the same player's data simultaneously, causing item duplication or data regression.

**The problem:**
1. Player trades an item on Server A.
2. Player leaves and joins Server B before Server A's save completes.
3. Server B loads stale data (still has the traded item).
4. Server A saves (item removed). Server B later saves (item restored).
5. Item has been duplicated.

**Manual implementation using `UpdateAsync`:**

```lua
local function loadWithSessionLock(store, key)
    local loadedData = nil

    store:UpdateAsync(key, function(currentData)
        if currentData == nil then
            -- New player
            local newData = getDefaultData()
            newData._sessionLock = game.JobId
            newData._sessionTime = os.time()
            loadedData = newData
            return newData
        end

        if currentData._sessionLock == nil
           or currentData._sessionLock == game.JobId then
            -- No lock or we own the lock: claim it
            currentData._sessionLock = game.JobId
            currentData._sessionTime = os.time()
            loadedData = currentData
            return currentData
        end

        -- Another server holds the lock
        local lockAge = os.time() - (currentData._sessionTime or 0)
        if lockAge > 1800 then -- 30 min timeout (server likely crashed)
            -- Steal the lock
            currentData._sessionLock = game.JobId
            currentData._sessionTime = os.time()
            loadedData = currentData
            return currentData
        end

        -- Lock is active; do not overwrite
        loadedData = nil
        return nil -- Cancel the update
    end)

    return loadedData
end

local function saveWithSessionRelease(store, key, data)
    store:UpdateAsync(key, function(currentData)
        if currentData and currentData._sessionLock == game.JobId then
            data._sessionLock = nil
            data._sessionTime = nil
            return data
        end
        return nil -- Another server took ownership; don't overwrite
    end)
end
```

### 6.4 ProfileStore (Community Standard)

**ProfileStore** (successor to ProfileService) is the community-standard DataStore wrapper used by major games (Grow a Garden, Dead Rails, etc.).

**Key features:**
- Automatic session locking with MessagingService for fast conflict resolution.
- Auto-saving every 300 seconds (reduced DataStore calls vs ProfileService's 30s).
- Per-key operation queuing.
- Luau type annotations.
- GDPR compliance via `AddUserId()`.
- `Reconcile()` to fill missing template fields after schema changes.
- `MessageAsync()` for sending data to offline profiles.

**Basic setup:**

```lua
-- ServerScriptService/PlayerDataHandler
local Players = game:GetService("Players")
local ProfileStore = require(game.ServerScriptService.ProfileStore)

local PROFILE_TEMPLATE = {
    Coins = 0,
    Gems = 0,
    Inventory = {},
    Settings = {
        MusicVolume = 0.5,
        SFXVolume = 1.0,
    },
    Stats = {
        TotalPlayTime = 0,
        QuestsCompleted = 0,
    },
}

local PlayerStore = ProfileStore.New("PlayerData", PROFILE_TEMPLATE)
local Profiles = {} -- { [player] = profile }

local function onPlayerAdded(player)
    local profile = PlayerStore:StartSessionAsync(
        "Player_" .. player.UserId,
        { Cancel = player.AncestryChanged } -- Auto-cancel if player leaves during load
    )

    if profile then
        profile:AddUserId(player.UserId) -- GDPR compliance
        profile:Reconcile() -- Fill missing fields from template

        if player.Parent == Players then -- Player still in game
            Profiles[player] = profile
            -- Initialize player with profile.Data
        else
            profile:EndSession() -- Player left during load
        end
    else
        -- Failed to load; kick player with explanation
        player:Kick("Failed to load data. Please rejoin.")
    end
end

local function onPlayerRemoving(player)
    local profile = Profiles[player]
    if profile then
        profile:EndSession() -- Releases lock and saves
        Profiles[player] = nil
    end
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

-- Handle server shutdown
game:BindToClose(function()
    for player, profile in pairs(Profiles) do
        profile:EndSession()
    end
end)
```

### 6.5 OrderedDataStore for Leaderboards

`OrderedDataStore` only stores integer values but supports sorted retrieval, making it ideal for leaderboards.

```lua
local DataStoreService = game:GetService("DataStoreService")

-- Separate OrderedDataStore for each leaderboard type
local killsLeaderboard = DataStoreService:GetOrderedDataStore("Leaderboard_Kills")
local winsLeaderboard = DataStoreService:GetOrderedDataStore("Leaderboard_Wins")

-- Update player score (call periodically or on save, not every kill)
local function updateLeaderboard(store, userId, value)
    local success, err = pcall(function()
        store:SetAsync(tostring(userId), value)
    end)
    if not success then
        warn("Leaderboard update failed:", err)
    end
end

-- Fetch top N players
local function getTopPlayers(store, count)
    local success, pages = pcall(function()
        return store:GetSortedAsync(false, count) -- false = descending
    end)

    if not success then return {} end

    local topPlayers = {}
    local currentPage = pages:GetCurrentPage()

    for rank, entry in ipairs(currentPage) do
        table.insert(topPlayers, {
            rank = rank,
            userId = tonumber(entry.key),
            value = entry.value,
        })
    end

    return topPlayers
end

-- Periodic leaderboard refresh (every 60 seconds)
task.spawn(function()
    while true do
        local topKillers = getTopPlayers(killsLeaderboard, 100)
        -- Update UI for all players
        leaderboardRemote:FireAllClients("UpdateLeaderboard", topKillers)
        task.wait(60)
    end
end)
```

**Important**: `GetSortedAsync` returns between 1 and 100 entries per page. For larger leaderboards, iterate with `pages:AdvanceToNextPageAsync()`.

**OrderedDataStore limitations:**
- Values must be integers (no floats, no strings).
- Does not support versioning (unlike standard DataStore).
- Subject to separate rate limits from standard DataStores.

### 6.6 MemoryStoreService for Temporary Shared State

`MemoryStoreService` provides fast, ephemeral cross-server storage. Data automatically expires (max 45 days TTL). Ideal for real-time state that doesn't need persistence.

**Three data structures:**

#### Sorted Map (leaderboards, auctions, matchmaking queues)

```lua
local MemoryStoreService = game:GetService("MemoryStoreService")
local matchQueue = MemoryStoreService:GetSortedMap("MatchQueue")

-- Add to queue with 120-second TTL
matchQueue:SetAsync("Player_123", {
    userId = 123,
    rating = 1500,
    serverId = game.JobId,
}, 120)

-- Get top entries
local entries = matchQueue:GetRangeAsync(
    Enum.SortDirection.Ascending,
    10 -- count
)

-- Remove entry
matchQueue:RemoveAsync("Player_123")

-- Atomic update
matchQueue:UpdateAsync("Player_123", function(currentValue)
    if currentValue then
        currentValue.rating = currentValue.rating + 25
        return currentValue
    end
    return nil -- Don't create if doesn't exist
end, 120)
```

#### Queue (task distribution, event processing)

```lua
local taskQueue = MemoryStoreService:GetQueue("TaskQueue")

-- Add item (priority 0 = highest, TTL 60 seconds)
taskQueue:AddAsync("ProcessReward_Player123", 60, 0)

-- Read and remove (waits up to 5 seconds for an item)
local items, id = taskQueue:ReadAsync(1, false, 5)
if items and #items > 0 then
    -- Process item
    taskQueue:RemoveAsync(id)
end
```

#### Hash Map (shared state, caching)

```lua
local serverRegistry = MemoryStoreService:GetHashMap("ActiveServers")

-- Register this server
serverRegistry:SetAsync(game.JobId, {
    playerCount = #game.Players:GetPlayers(),
    region = "us-east",
    gameMode = "battle-royale",
}, 300) -- 5-minute TTL, refresh periodically

-- Read
local serverInfo = serverRegistry:GetAsync(game.JobId)

-- List all servers
local items = serverRegistry:ListItemsAsync(100)
local page = items:GetCurrentPage()
```

**Memory quota**: `64 KB + 1.2 KB * concurrent_users` (experience-wide).
**Request limit**: `1000 + 120 * concurrent_users` request units per minute.
**Per-structure limits**: 1,000,000 items, 100 MB total.

**Best practices:**
- Set the shortest practical TTL to prevent quota exhaustion.
- Remove processed items explicitly; don't rely solely on expiration.
- Shard large structures by key prefix for better throughput.
- Compress values using algorithms like LZW for large payloads.
- Implement exponential backoff for `DataUpdateConflict` errors.

### 6.7 Data Versioning and Migration

When your data schema changes (e.g., adding new fields, restructuring), handle migration gracefully:

```lua
local CURRENT_VERSION = 3

local function migrateData(data)
    local version = data._version or 1

    if version < 2 then
        -- v1 -> v2: Rename "gold" to "coins", add "gems"
        data.Coins = data.gold or 0
        data.gold = nil
        data.Gems = data.Gems or 0
    end

    if version < 3 then
        -- v2 -> v3: Restructure inventory from array to dictionary
        if type(data.Inventory) == "table" and data.Inventory[1] then
            local newInventory = {}
            for _, item in ipairs(data.Inventory) do
                newInventory[item.id] = item
            end
            data.Inventory = newInventory
        end
    end

    data._version = CURRENT_VERSION
    return data
end

-- Apply during load
local function loadPlayerData(userId)
    local store = DataStoreService:GetDataStore("PlayerData")
    local success, data = pcall(function()
        return store:GetAsync("Player_" .. userId)
    end)

    if success and data then
        data = migrateData(data)
        return data
    else
        return getDefaultData() -- Fresh data at CURRENT_VERSION
    end
end
```

**ProfileStore approach**: Use `Profile:Reconcile()` to automatically fill missing template fields. For structural changes, check `profile.Data._version` after loading and migrate before use.

**DataStore v2 versioning**: Standard DataStores automatically track versions. Use `GetVersionAsync()` and `ListVersionsAsync()` to access historical data for rollback.

---

## 7. Scaling Patterns

### 7.1 Universe Structure (Multi-Place Games)

A Roblox **experience** (formerly "game") can contain multiple **places**. Players start in the **start place** and can be teleported to other places within the universe.

```
┌──────────────────────────────────────────────┐
│                  EXPERIENCE                   │
│                 (Universe)                    │
│                                              │
│  ┌─────────────┐  ┌─────────────┐           │
│  │ Start Place  │  │  Arena      │           │
│  │ (Hub/Lobby)  │──│  Place      │           │
│  │ PlaceId: 111 │  │ PlaceId: 222│           │
│  └─────────────┘  └─────────────┘           │
│         │                                    │
│  ┌─────────────┐  ┌─────────────┐           │
│  │  Dungeon    │  │  Boss Fight  │           │
│  │  Place      │  │  Place       │           │
│  │ PlaceId: 333│  │ PlaceId: 444 │           │
│  └─────────────┘  └─────────────┘           │
│                                              │
│  All places share: DataStores, MessagingService,│
│  MemoryStoreService, and marketplace data    │
└──────────────────────────────────────────────┘
```

**Benefits of multi-place architecture:**
- Different places can have different maps/content without loading everything.
- Each place runs on its own server(s) with independent memory.
- DataStores are shared across the entire experience.
- Independent player count limits per place.

### 7.2 TeleportService for Multi-Place Games

```lua
local TeleportService = game:GetService("TeleportService")
local ARENA_PLACE_ID = 222222222

-- Basic teleport to another place
local function teleportToArena(player)
    local success, err = pcall(function()
        TeleportService:TeleportAsync(ARENA_PLACE_ID, {player})
    end)

    if not success then
        warn("Teleport failed:", err)
        -- Retry logic
    end
end

-- Teleport with data (non-sensitive only)
local function teleportWithData(player, placeId, data)
    local teleportOptions = Instance.new("TeleportOptions")
    teleportOptions:SetTeleportData(data)

    local success, result = pcall(function()
        return TeleportService:TeleportAsync(placeId, {player}, teleportOptions)
    end)
end

-- Retrieve teleport data at destination
game.Players.PlayerAdded:Connect(function(player)
    local joinData = player:GetJoinData()
    local teleportData = joinData.TeleportData
    if teleportData then
        -- Use teleportData (e.g., selected game mode, team assignment)
    end
end)
```

**Error handling with retries:**

```lua
-- Listen for teleport failures
TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
    warn("Teleport failed for", player.Name, ":", errorMessage)

    if teleportResult == Enum.TeleportResult.Failure
       or teleportResult == Enum.TeleportResult.GameFull then
        task.wait(2)
        -- Retry teleport
    end
end)
```

**Security**: Only server scripts should call `TeleportAsync`. Client access to `Teleport()` exists but is not recommended due to exploit potential. Configure **Access Control for Places** in the Creator Dashboard to restrict joins to server-initiated teleports.

### 7.3 Reserved Servers (Private Matches)

Reserved servers are private server instances that can only be joined with an access code.

```lua
local TeleportService = game:GetService("TeleportService")
local MATCH_PLACE_ID = 333333333

-- Create a reserved server and get the access code
local function createPrivateMatch(players)
    local success, accessCode = pcall(function()
        return TeleportService:ReserveServer(MATCH_PLACE_ID)
    end)

    if success then
        -- Teleport all players to the reserved server
        local teleportOptions = Instance.new("TeleportOptions")
        teleportOptions.ReservedServerAccessCode = accessCode
        teleportOptions:SetTeleportData({
            matchId = HttpService:GenerateGUID(false),
            gameMode = "Deathmatch",
            players = #players,
        })

        TeleportService:TeleportAsync(MATCH_PLACE_ID, players, teleportOptions)

        return accessCode -- Store this to let late joiners in
    end
end

-- Join an existing reserved server
local function joinExistingMatch(player, accessCode)
    local teleportOptions = Instance.new("TeleportOptions")
    teleportOptions.ReservedServerAccessCode = accessCode

    TeleportService:TeleportAsync(MATCH_PLACE_ID, {player}, teleportOptions)
end
```

**Use cases:**
- Competitive matches (1v1, 5v5 arenas)
- Private lobbies for friend groups
- Instanced dungeons / raids
- Tournament brackets

### 7.4 Cross-Server Communication via MessagingService

`MessagingService` enables real-time pub/sub messaging between all servers in an experience.

```lua
local MessagingService = game:GetService("MessagingService")

-- Subscribe to a topic
local connection = MessagingService:SubscribeAsync("GlobalAnnouncement",
    function(message)
        -- message.Data = the published payload
        -- message.Sent = Unix timestamp (seconds)
        local announcement = message.Data
        announcementRemote:FireAllClients(announcement)
    end
)

-- Publish to all servers
local function broadcastAnnouncement(text)
    local success, err = pcall(function()
        MessagingService:PublishAsync("GlobalAnnouncement", {
            text = text,
            timestamp = os.time(),
        })
    end)
end

-- Unsubscribe when done
connection:Disconnect()
```

**MessagingService limits:**

| Limit | Value |
|---|---|
| Message size | **1 KB** |
| Messages sent per server per minute | 600 + 240 * numPlayers |
| Messages received per topic per minute | 40 + 80 * numServers |
| Messages received experience-wide per minute | 400 + 200 * numServers |
| Subscriptions per server | 20 + 8 * numPlayers |
| Subscribe requests per minute | 240 |

**Delivery model**: Best-effort. Messages may be dropped. Do **not** rely on MessagingService for critical state synchronization -- use DataStores or MemoryStoreService for that.

**Common cross-server patterns:**

```lua
-- Pattern 1: Global ban propagation
MessagingService:SubscribeAsync("BanPlayer", function(message)
    local userId = message.Data.userId
    local player = game.Players:GetPlayerByUserId(userId)
    if player then
        player:Kick("You have been banned.")
    end
end)

-- Pattern 2: Cross-server player count
MessagingService:SubscribeAsync("ServerHeartbeat", function(message)
    serverRegistry[message.Data.jobId] = {
        playerCount = message.Data.playerCount,
        lastSeen = os.time(),
    }
end)

-- Broadcast this server's status periodically
task.spawn(function()
    while true do
        pcall(function()
            MessagingService:PublishAsync("ServerHeartbeat", {
                jobId = game.JobId,
                playerCount = #game.Players:GetPlayers(),
            })
        end)
        task.wait(30)
    end
end)

-- Pattern 3: Global event triggers
MessagingService:SubscribeAsync("WorldEvent", function(message)
    if message.Data.event == "DoubleXP" then
        enableDoubleXP(message.Data.duration)
    end
end)
```

### 7.5 Complete Scaling Architecture Example

Putting it all together for a competitive multiplayer game:

```
EXPERIENCE ARCHITECTURE
=======================

[Start Place: Main Hub]
  - Social space, shops, customization
  - Matchmaking queue UI
  - Global leaderboard display
  - Party management
  |
  |-- MemoryStoreService (SortedMap) --> Matchmaking queue
  |-- MessagingService --> Cross-server match notifications
  |-- DataStoreService --> Player profiles, inventories
  |
  ├── [Place 2: Arena 5v5]
  │     Reserved servers per match
  │     Teleport data carries: matchId, team assignment
  │     Match results saved to DataStore on completion
  │     MemoryStoreService tracks active match state
  │
  ├── [Place 3: Battle Royale]
  │     Reserved servers, 50-player capacity
  │     Instance streaming for large map
  │     MessagingService for live spectator count
  │
  └── [Place 4: Tournament]
        Reserved servers for bracket matches
        MemoryStoreService tracks bracket state
        MessagingService broadcasts results to hub

DATA FLOW:
- Player data: ProfileStore (DataStore wrapper) with session locking
- Match state: MemoryStoreService (expires after match)
- Leaderboards: OrderedDataStore (updated on match completion)
- Real-time comms: MessagingService (announcements, match results)
- Player transfer: TeleportService with TeleportOptions data
```

---

## Quick Reference: API Cheat Sheet

### Services Summary

| Service | Purpose | Access |
|---|---|---|
| `DataStoreService` | Persistent key-value storage | Server only |
| `MemoryStoreService` | Fast ephemeral cross-server storage | Server only |
| `MessagingService` | Cross-server pub/sub messaging | Server only |
| `TeleportService` | Move players between places/servers | Server (recommended) |
| `TextChatService` | In-experience text chat | Both (config server-side) |
| `SocialService` | Friend invites, parties, phone book | Both |
| `RunService` | Frame events (Heartbeat, Stepped) | Both |
| `Players` | Player management | Both |

### Common Gotchas

1. **`UpdateAsync` callbacks cannot yield**: No `task.wait()`, no async calls inside the callback.
2. **`RemoteFunction` server-to-client is dangerous**: Use two RemoteEvents instead.
3. **`SetAsync` can overwrite concurrent changes**: Prefer `UpdateAsync` for shared data.
4. **Network ownership exploits**: Validate all game-critical events server-side regardless of physics ownership.
5. **MessagingService is best-effort**: Messages can be dropped. Never rely on it for critical state.
6. **Streaming breaks `FindFirstChild` assumptions**: Parts may not exist on client. Use `WaitForChild` or check for nil.
7. **`game:BindToClose` has a 30-second timeout**: Save critical data efficiently within this window.
8. **MemoryStore quota is experience-wide**: All servers share the same quota.
9. **DataStore caching**: `GetAsync` may return cached data. Pass `DataStoreGetOptions` with `UseCache = false` for fresh reads when needed.
10. **Player data on teleport**: Local data is lost. Use DataStores for important data; `TeleportData` for non-sensitive hints only.

---

## Sources

- [Roblox Client-Server Model](https://create.roblox.com/docs/projects/client-server)
- [Remote Events Documentation](https://create.roblox.com/docs/scripting/events/remote)
- [Network Ownership](https://create.roblox.com/docs/physics/network-ownership)
- [DataStoreService Reference](https://create.roblox.com/docs/reference/engine/classes/DataStoreService)
- [DataStore Error Codes and Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- [DataStore Best Practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [MemoryStoreService](https://create.roblox.com/docs/cloud-services/memory-stores)
- [MessagingService Reference](https://create.roblox.com/docs/reference/engine/classes/MessagingService)
- [TeleportService / Teleporting](https://create.roblox.com/docs/projects/teleporting)
- [Instance Streaming](https://create.roblox.com/docs/workspace/streaming)
- [Performance Optimization](https://create.roblox.com/docs/performance-optimization/improve)
- [UnreliableRemoteEvent Reference](https://create.roblox.com/docs/reference/engine/classes/UnreliableRemoteEvent)
- [SocialService Reference](https://create.roblox.com/docs/reference/engine/classes/SocialService)
- [TextChatService / In-Experience Chat](https://create.roblox.com/docs/building-and-visuals/ui/in-experience-text-chat)
- [Securing RemoteEvents Tutorial](https://devforum.roblox.com/t/how-to-secure-your-remoteevent-and-remotefunction/3345363)
- [Session Locking Explained](https://devforum.roblox.com/t/session-locking-explained-datastore/846799)
- [ProfileStore Module](https://devforum.roblox.com/t/profilestore-save-your-player-data-easy-datastore-module/3190543)
- [Cross-Server Matchmaking Tutorial](https://devforum.roblox.com/t/how-to-make-a-cross-server-matchmaking-system-full-tutorial/2707983)
- [MatchMaker Module (2025)](https://devforum.roblox.com/t/betav022025-matchmaker-a-flexible-matchmaking-module-built-on-promises-and-memorystores/3663545)
- [Party System Announcement](https://devforum.roblox.com/t/party-is-here-unlock-a-new-level-of-engagement/3282068)
- [TextChatService Migration](https://devforum.roblox.com/t/migrate-to-textchatservice-removing-support-for-legacy-chat-and-custom-chat-systems/3237100)
- [Introducing UnreliableRemoteEvents](https://devforum.roblox.com/t/introducing-unreliableremoteevents/2724155)
