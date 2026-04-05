# Rojo Workflow & Luau Programming for Roblox

A comprehensive reference guide for AI agents and developers building Roblox games using the professional Rojo-based development workflow.

---

## Table of Contents

1. [Rojo Setup & Project Structure](#1-rojo-setup--project-structure)
2. [Luau Language Best Practices](#2-luau-language-best-practices)
3. [Roblox API Patterns](#3-roblox-api-patterns)
4. [Development Tools](#4-development-tools)
5. [Project Architecture Patterns](#5-project-architecture-patterns)

---

## 1. Rojo Setup & Project Structure

### 1.1 What Rojo Does

Rojo is a project management tool that bridges the filesystem and Roblox Studio. It enables developers to:

- Write code in external editors (VS Code, Neovim, Sublime Text)
- Use Git for version control
- Leverage professional tooling (linters, formatters, package managers)
- Stream changes to Roblox Studio in real time via `rojo serve`
- Build `.rbxlx` / `.rbxl` place files from source via `rojo build`

### 1.2 How Rojo Maps Filesystem to Roblox Instances

Rojo transforms files and directories on disk into Roblox Instance trees according to these rules:

#### Script File Mappings

| File Pattern | Roblox Instance | Notes |
|---|---|---|
| `*.server.lua` / `*.server.luau` | `Script` | Runs on server |
| `*.client.lua` / `*.client.luau` | `LocalScript` | Runs on client |
| `*.lua` / `*.luau` | `ModuleScript` | Requirable module |
| `init.server.lua` / `init.server.luau` | `Script` | Parent directory becomes the Script |
| `init.client.lua` / `init.client.luau` | `LocalScript` | Parent directory becomes the LocalScript |
| `init.lua` / `init.luau` | `ModuleScript` | Parent directory becomes the ModuleScript |

#### Non-Script File Mappings

| File Pattern | Roblox Instance | Notes |
|---|---|---|
| Directory (no init file) | `Folder` | Plain container |
| `*.json` | `ModuleScript` | Returns parsed table (not `.model.json` or `.project.json`) |
| `*.toml` | `ModuleScript` | Returns parsed table |
| `*.csv` | `LocalizationTable` | For localization |
| `*.txt` | `StringValue` | Value = file contents |
| `*.rbxmx` | XML model | Imported as-is |
| `*.rbxm` | Binary model | Imported as-is |
| `*.model.json` | Custom model | JSON-defined instance tree |

#### The `init` File Convention

The `init` file pattern is fundamental to Rojo. When a directory contains an `init.lua` (or `init.luau`, `init.server.lua`, `init.client.lua`), the **directory itself** becomes the script instance, and all sibling files/folders become children of that script.

Only **one** init script is allowed per directory. The file name is **case-sensitive** -- `Init.lua` will not work; it must be lowercase `init.lua`.

Example filesystem:

```
src/
  ReplicatedStorage/
    MyModule/
      init.lua          -- MyModule becomes a ModuleScript
      Helper.lua        -- Child ModuleScript named "Helper"
      Types.lua         -- Child ModuleScript named "Types"
```

Result in Roblox:
```
ReplicatedStorage
  MyModule (ModuleScript, source from init.lua)
    Helper (ModuleScript)
    Types (ModuleScript)
```

#### Meta Files (`.meta.json`)

Meta files let you set properties on instances without creating a full project file:

```json
{
  "className": "ReplicatedFirst",
  "properties": {
    "Disabled": true
  },
  "ignoreUnknownInstances": true
}
```

- A file named `foo.meta.json` applies to the sibling file/folder `foo`
- A file named `init.meta.json` applies to the parent directory itself
- `className` is only valid in `init.meta.json` (changes the directory's class)

### 1.3 `default.project.json` Configuration

Every Rojo project requires a `.project.json` file. By convention, the primary one is `default.project.json`.

#### Minimal Project File (Library)

```json
{
  "name": "MyLibrary",
  "tree": {
    "$path": "src"
  }
}
```

#### Full Game Project File

```json
{
  "name": "MyGame",
  "servePlaceIds": [123456789],
  "globIgnorePaths": ["**/*.spec.lua", "**/*.spec.luau"],
  "emitLegacyScripts": true,
  "tree": {
    "$className": "DataModel",

    "HttpService": {
      "$className": "HttpService",
      "$properties": {
        "HttpEnabled": true
      }
    },

    "ReplicatedFirst": {
      "$className": "ReplicatedFirst",
      "$path": "src/ReplicatedFirst"
    },

    "ReplicatedStorage": {
      "$className": "ReplicatedStorage",
      "Shared": {
        "$path": "src/Shared"
      },
      "Packages": {
        "$path": "Packages"
      }
    },

    "ServerScriptService": {
      "$className": "ServerScriptService",
      "Server": {
        "$path": "src/Server"
      }
    },

    "ServerStorage": {
      "$className": "ServerStorage",
      "ServerPackages": {
        "$path": "ServerPackages"
      }
    },

    "StarterPlayer": {
      "$className": "StarterPlayer",
      "StarterPlayerScripts": {
        "$className": "StarterPlayerScripts",
        "Client": {
          "$path": "src/Client"
        }
      }
    },

    "Workspace": {
      "$className": "Workspace",
      "$properties": {
        "Gravity": 196.2
      }
    },

    "SoundService": {
      "$className": "SoundService",
      "$properties": {
        "RespectFilteringEnabled": true
      }
    }
  }
}
```

#### Key Configuration Fields

| Field | Type | Description |
|---|---|---|
| `name` | string | Project name, used in build output |
| `tree` | object | Root instance description |
| `servePlaceIds` | number[] | Place IDs allowed for live sync (prevents accidental overwrites) |
| `servePort` | number | Port for serve mode (default: 34872) |
| `globIgnorePaths` | string[] | Glob patterns to exclude (e.g., test files) |
| `emitLegacyScripts` | boolean | Use Script/LocalScript vs. RunContext (default: true) |
| `placeId` | number | Current place ID |
| `gameId` | number | Current game (universe) ID |

#### Instance Description Fields

| Field | Description |
|---|---|
| `$className` | The ClassName of the Roblox instance |
| `$path` | Filesystem path (relative to project file) to pull content from |
| `$properties` | Key-value map of instance properties |
| `$ignoreUnknownInstances` | Whether to delete instances not in the project during sync |

A `$path` pointing to a directory imports its entire subtree. A `$path` pointing to a file creates a single instance. If both `$className` and `$path` are specified, the class from `$path` takes precedence for scripts.

### 1.4 Recommended Folder Structure for Large Games

```
my-game/
  .gitignore
  .luaurc
  rokit.toml
  default.project.json
  selene.toml
  stylua.toml
  wally.toml
  wally.lock
  Packages/                  -- Wally-managed shared packages
  ServerPackages/            -- Wally-managed server-only packages
  DevPackages/               -- Wally-managed dev dependencies (testing)
  src/
    Client/                  -- StarterPlayerScripts (LocalScripts)
      Controllers/           -- Client-side controllers / managers
        CameraController.client.luau
        UIController.client.luau
      Systems/               -- Client-side ECS systems (if using ECS)
      Components/            -- UI component modules
      init.client.luau       -- Client bootstrap script
    Server/                  -- ServerScriptService (Scripts)
      Services/              -- Server-side services / managers
        DataService.luau
        CombatService.luau
      Systems/               -- Server-side ECS systems (if using ECS)
      init.server.luau       -- Server bootstrap script
    Shared/                  -- ReplicatedStorage (ModuleScripts)
      Modules/               -- Shared utility modules
      Types.luau             -- Shared type definitions
      Constants.luau         -- Shared constants
      Components/            -- Shared ECS components (if using ECS)
    ReplicatedFirst/         -- ReplicatedFirst (early client loading)
      Loading.client.luau    -- Loading screen script
  assets/                    -- .rbxm / .rbxmx model files
  test/                      -- Test specs (if not co-located)
```

### 1.5 Syncing Workflow

#### Development (Live Sync)

```bash
# Start the Rojo dev server
rojo serve

# Or specify a project file
rojo serve default.project.json
```

Then in Roblox Studio, use the Rojo plugin to connect to the running server. Changes to files on disk are streamed to Studio in real time via WebSocket.

#### Building (CI/CD or Distribution)

```bash
# Build a place file
rojo build -o build.rbxlx

# Build a binary place file
rojo build -o build.rbxl

# Build a model file (for libraries)
rojo build -o MyLibrary.rbxm

# Build from a specific project file
rojo build other.project.json -o output.rbxlx
```

#### Initialize a New Project

```bash
# Create a new game project
rojo init my-game

# This generates:
#   my-game/
#     default.project.json
#     src/
#       init.server.lua  (or similar starter file)
#     .gitignore
```

### 1.6 Integration with Git Version Control

#### Recommended `.gitignore`

```gitignore
# Roblox build outputs
*.rbxlx
*.rbxl
*.rbxm
*.rbxmx

# Roblox Studio lock files
*.rbxlx.lock
*.rbxl.lock

# Rojo sourcemap (auto-generated)
sourcemap.json

# Wally packages (re-installable)
Packages/
ServerPackages/
DevPackages/

# OS files
.DS_Store
Thumbs.db

# Editor directories
.vscode/
!.vscode/settings.json
!.vscode/extensions.json
```

#### Git Best Practices for Rojo Projects

- **Commit source files only**: All `.luau`/`.lua` files in `src/` and config files (`default.project.json`, `wally.toml`, `rokit.toml`, etc.)
- **Do not commit build artifacts**: Place/model files and Wally `Packages/` directories can be regenerated
- **Commit lock files**: `wally.lock` ensures reproducible builds
- **Use branches for features**: The file-based structure makes merge conflicts rare and reviewable
- **Code review Luau like any other language**: Pull requests work naturally since all code is in plain text files

---

## 2. Luau Language Best Practices

### 2.1 Differences from Standard Lua 5.1

Luau is derived from Lua 5.1 but is a substantially different language. All valid Lua 5.1 code is valid Luau, but not vice versa. Key additions:

| Feature | Luau Syntax | Notes |
|---|---|---|
| Type annotations | `local x: number = 5` | Gradual type system |
| String interpolation | `` `Hello, {name}!` `` | Backtick strings with `{}` expressions |
| Compound assignment | `x += 1`, `s ..= "!"` | `+=`, `-=`, `*=`, `/=`, `//=`, `%=`, `^=`, `..=` |
| If-expressions | `local y = if x > 0 then x else -x` | `else` is mandatory |
| `continue` keyword | `continue` | Skips to next loop iteration |
| Generalized iteration | `for k, v in tbl do` | No need for `pairs()`/`ipairs()` |
| Floor division | `x // y` | Equivalent to `math.floor(x / y)` |
| Binary literals | `0b10101010` | Binary number format |
| Underscore in numbers | `1_000_000` | Readability separators |
| Native codegen | `--!native` | Compiles to native code for performance |
| Type casting | `x :: number` | Override inferred type |
| Export types | `export type Foo = { ... }` | Types usable across modules |
| `table.clone()` | `table.clone(t)` | Shallow clone built-in |
| `table.freeze()` | `table.freeze(t)` | Make table read-only |
| `table.create()` | `table.create(n, val)` | Pre-allocate array |
| `task` library | `task.spawn()`, `task.defer()`, `task.delay()` | Modern coroutine scheduling |

Luau does **not** support:
- `goto` statements
- Standard Lua `io`, `os`, `debug` (full), `loadstring` (in Roblox)
- Lua 5.2+ features like `__gc` metamethod
- C API

### 2.2 Type Annotations and Strict Mode

#### Enabling Strict Mode

The recommended approach for new projects is to use a `.luaurc` file at the project root:

```json
{
  "languageMode": "strict"
}
```

This makes strict mode the default for all files. Individual files can override with:

```lua
--!strict      -- Full type checking (recommended for new code)
--!nonstrict   -- Lenient checking (for legacy migration)
--!nocheck     -- Disable type checking entirely (avoid in new code)
```

#### Type Annotation Basics

```luau
-- Variable types
local name: string = "Player1"
local health: number = 100
local isAlive: boolean = true

-- Function signatures
local function damage(target: Player, amount: number): boolean
    -- ...
    return true
end

-- Optional / union types
local result: string? = nil  -- string | nil shorthand
local id: string | number = "abc"

-- Table types
local scores: { [string]: number } = {
    Player1 = 100,
    Player2 = 200,
}

-- Array types
local items: { string } = { "Sword", "Shield", "Potion" }

-- Type aliases
type PlayerData = {
    name: string,
    level: number,
    inventory: { string },
    stats: {
        health: number,
        mana: number,
    },
}

-- Exported types (usable from other modules via require)
export type WeaponConfig = {
    name: string,
    damage: number,
    cooldown: number,
    range: number,
}

-- Generic types
type Result<T, E> = {
    success: boolean,
    value: T?,
    error: E?,
}

-- Function types
type Callback = (player: Player, action: string) -> ()
type Predicate<T> = (value: T) -> boolean
```

#### Strict Mode Best Practices

1. **Enable strict globally** via `.luaurc` and add `--!nonstrict` only to legacy files during migration
2. **Never use `--!nocheck` in new scripts**
3. **Type all public function signatures fully** -- parameters and return types
4. **Avoid `any` type** -- use specific union types or generics instead
5. **Do not add runtime type assertions** (`assert(typeof(x) == "string")`) as a substitute for static types -- if the types are correct, these checks are dead code

### 2.3 Module Pattern

Every ModuleScript in Roblox must return exactly one value, typically a table:

```luau
--!strict

-- Named variable pattern (recommended over anonymous return)
local MathUtil = {}

function MathUtil.lerp(a: number, b: number, t: number): number
    return a + (b - a) * t
end

function MathUtil.clamp(value: number, min: number, max: number): number
    return math.max(min, math.min(max, value))
end

return MathUtil
```

For modules with private state:

```luau
--!strict

local HttpService = game:GetService("HttpService")

local JsonUtil = {}

-- Private (not in returned table)
local cache: { [string]: any } = {}

-- Public
function JsonUtil.encode(data: any): string
    return HttpService:JSONEncode(data)
end

function JsonUtil.decode(jsonString: string): any
    if cache[jsonString] then
        return cache[jsonString]
    end
    local decoded = HttpService:JSONDecode(jsonString)
    cache[jsonString] = decoded
    return decoded
end

return JsonUtil
```

**Guidelines:**
- Create a named local table and return it at the end (not `return { ... }` inline)
- Split large utility files into individual modules (e.g., `lerp.luau`, `clamp.luau`) rather than monolithic `Util.luau` files
- Avoid dynamic `require()` calls -- Luau type checking depends on static require paths
- Suffix yielding functions with `Async` (e.g., `fetchDataAsync()`) to signal they may yield

### 2.4 Metatables and OOP Patterns

The standard OOP pattern in Luau uses metatables with `__index`:

#### Basic Class Pattern (Recommended)

```luau
--!strict

local Enemy = {}
Enemy.__index = Enemy

type EnemyProps = {
    name: string,
    health: number,
    maxHealth: number,
    damage: number,
}

export type Enemy = typeof(setmetatable({} :: EnemyProps, {} :: typeof(Enemy)))

function Enemy.new(name: string, health: number, damage: number): Enemy
    local self: EnemyProps = {
        name = name,
        health = health,
        maxHealth = health,
        damage = damage,
    }
    return setmetatable(self, Enemy)
end

function Enemy.takeDamage(self: Enemy, amount: number): ()
    self.health = math.max(0, self.health - amount)
end

function Enemy.isAlive(self: Enemy): boolean
    return self.health > 0
end

function Enemy.heal(self: Enemy, amount: number): ()
    self.health = math.min(self.maxHealth, self.health + amount)
end

return Enemy
```

Usage:

```luau
local Enemy = require(path.to.Enemy)

local goblin = Enemy.new("Goblin", 50, 10)
goblin:takeDamage(15)
print(goblin:isAlive()) -- true
```

#### Inheritance Pattern

```luau
--!strict

local Enemy = require(path.to.Enemy)

local BossEnemy = {}
BossEnemy.__index = BossEnemy
setmetatable(BossEnemy, Enemy) -- Inherit from Enemy

type BossProps = {
    name: string,
    health: number,
    maxHealth: number,
    damage: number,
    phase: number,
    enraged: boolean,
}

export type BossEnemy = typeof(setmetatable({} :: BossProps, {} :: typeof(BossEnemy)))

function BossEnemy.new(name: string, health: number, damage: number): BossEnemy
    local self: BossProps = {
        name = name,
        health = health,
        maxHealth = health,
        damage = damage,
        phase = 1,
        enraged = false,
    }
    return setmetatable(self, BossEnemy)
end

function BossEnemy.enrage(self: BossEnemy): ()
    self.enraged = true
    self.damage *= 2
end

return BossEnemy
```

**OOP Guidelines:**
- Use metatables only when you genuinely need OOP (instances with methods and state); plain modules are simpler for stateless utilities
- Prefer `function Class.method(self: Class, ...)` syntax over `function Class:method(...)` for better type checking
- Keep class hierarchies shallow -- deep inheritance chains are fragile
- Consider composition over inheritance for complex behavior

### 2.5 Performance Tips

#### Table Operations

```luau
-- BAD: table.insert in hot loop (function call overhead)
local results = {}
for i = 1, 10000 do
    table.insert(results, compute(i))
end

-- GOOD: Direct index assignment
local results = {}
for i = 1, 10000 do
    results[i] = compute(i)
end

-- GOOD: Pre-allocate when size is known
local results = table.create(10000)
for i = 1, 10000 do
    results[i] = compute(i)
end
```

#### General Performance Rules

1. **Pre-allocate tables** with `table.create(n)` when you know the size
2. **Cache service references** at the top of modules, not inside functions:
   ```luau
   -- GOOD: cached once
   local Players = game:GetService("Players")

   -- BAD: looked up every call
   local function getPlayers()
       return game:GetService("Players"):GetPlayers()
   end
   ```
3. **Cache property lookups** in tight loops:
   ```luau
   -- GOOD
   local pos = part.Position
   local x, y, z = pos.X, pos.Y, pos.Z

   -- BAD in hot loop: repeated property access
   for i = 1, 1000 do
       doSomething(part.Position.X, part.Position.Y)
   end
   ```
4. **Remove debug prints** in production -- `print()`/`warn()` in loops cause microstutters
5. **Set properties before parenting** instances to Workspace to avoid redundant physics/replication
6. **Use object pooling** for frequently created/destroyed instances (bullets, particles, etc.)
7. **Use `--!native`** on performance-critical modules for native code compilation
8. **Use `table.freeze()`** for constant tables -- frozen tables have zero GC pressure as sentinel values
9. **Profile before optimizing** -- use the MicroProfiler in Studio; do not spend time on micro-optimizations that save negligible time
10. **Offload visuals to clients** -- particles, UI animations, and cosmetic effects should run on the client; the server handles validation and authoritative state

### 2.6 Error Handling Patterns

#### Basic `pcall` Pattern

```luau
local success, result = pcall(function()
    return DataStoreService:GetDataStore("PlayerData"):GetAsync(key)
end)

if success then
    processData(result)
else
    warn("DataStore read failed:", result)
end
```

#### Retry Pattern

```luau
local function retryAsync<T>(
    maxAttempts: number,
    delaySeconds: number,
    operation: () -> T
): (boolean, T | string)
    for attempt = 1, maxAttempts do
        local success, result = pcall(operation)
        if success then
            return true, result
        end

        warn(`Attempt {attempt}/{maxAttempts} failed: {result}`)

        if attempt < maxAttempts then
            task.wait(delaySeconds)
        end
    end
    return false, "Max retry attempts exceeded"
end

-- Usage
local success, data = retryAsync(3, 2, function()
    return dataStore:GetAsync(playerKey)
end)
```

#### `xpcall` with Traceback (Development Only)

```luau
local success, result = xpcall(function()
    return riskyOperation()
end, function(err)
    -- Error handler receives the error before stack unwind
    warn(debug.traceback(err, 2))
    return err
end)
```

#### Result Type Pattern

```luau
--!strict

export type Result<T> = {
    ok: true,
    value: T,
} | {
    ok: false,
    error: string,
}

local function tryGetData(key: string): Result<PlayerData>
    local success, result = pcall(function()
        return dataStore:GetAsync(key)
    end)

    if success then
        return { ok = true, value = result }
    else
        return { ok = false, error = tostring(result) }
    end
end
```

**Error Handling Guidelines:**
- Always wrap DataStore, HTTP, and marketplace calls in `pcall`
- Always provide an error message with `assert()`: `assert(player, "Player not found")`
- Use `assert` only with constant error messages for static analysis
- Avoid using `xpcall` with `debug.traceback` in production (exposes code structure)
- For services, prefer returning success/failure values over throwing errors

---

## 3. Roblox API Patterns

### 3.1 Services

Always access Roblox services via `game:GetService()`:

```luau
--!strict

-- Core services (cache at module top)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local MemoryStoreService = game:GetService("MemoryStoreService")
```

#### Service Access Rules

| Service | Server | Client | Notes |
|---|---|---|---|
| `ServerStorage` | Yes | No | Server-only assets and modules |
| `ServerScriptService` | Yes | No | Server scripts |
| `ReplicatedStorage` | Yes | Yes | Shared modules, remotes, assets |
| `ReplicatedFirst` | Yes | Yes | Loads before anything else on client |
| `StarterPlayerScripts` | Yes | Yes | Cloned to each player on join |
| `StarterGui` | Yes | Yes | Cloned to each player's PlayerGui |
| `Workspace` | Yes | Yes | 3D world, physics |
| `Players` | Yes | Yes | Player management |

### 3.2 RemoteEvents and RemoteFunctions

#### Setup (Server Creates, Both Use)

Place RemoteEvents in ReplicatedStorage so both server and client can access them:

```luau
-- In default.project.json, ensure ReplicatedStorage has a Remotes folder,
-- or create them at runtime:

-- Server script: Create remotes
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local DamageEvent = Instance.new("RemoteEvent")
DamageEvent.Name = "DamageEvent"
DamageEvent.Parent = Remotes

local GetInventory = Instance.new("RemoteFunction")
GetInventory.Name = "GetInventory"
GetInventory.Parent = Remotes
```

#### RemoteEvent (One-Way, Fire-and-Forget)

```luau
-- SERVER: Listen for client events
DamageEvent.OnServerEvent:Connect(function(player: Player, targetId: number, damage: number)
    -- ALWAYS validate client input
    if typeof(targetId) ~= "number" then return end
    if typeof(damage) ~= "number" then return end
    if damage < 0 or damage > MAX_DAMAGE then return end

    local target = findEntityById(targetId)
    if not target then return end

    -- Verify the player can actually deal this damage
    if not canPlayerDamage(player, target) then return end

    applyDamage(target, damage)
end)

-- SERVER: Fire to one client
DamageEvent:FireClient(player, "You dealt 50 damage!")

-- SERVER: Fire to all clients
DamageEvent:FireAllClients("Boss phase 2 started!")

-- CLIENT: Fire to server
DamageEvent:FireServer(targetId, calculatedDamage)

-- CLIENT: Listen for server events
DamageEvent.OnClientEvent:Connect(function(message: string)
    showNotification(message)
end)
```

#### RemoteFunction (Two-Way, Yields for Response)

```luau
-- SERVER: Handle client requests
GetInventory.OnServerInvoke = function(player: Player): { InventoryItem }
    return getPlayerInventory(player)
end

-- CLIENT: Call server and await response
local inventory = GetInventory:InvokeServer()
```

#### Networking Security Rules

1. **Never trust client data** -- validate every argument (type, range, legitimacy)
2. **Never use `RemoteFunction:InvokeClient()`** -- a malicious client can yield forever, freezing the server thread
3. **Rate-limit remote calls** -- track per-player call frequency, kick or throttle abusers
4. **Minimize payload size** -- send IDs and deltas, not full state
5. **Batch frequent updates** -- accumulate small changes and send periodically rather than per-frame

### 3.3 DataStores for Persistence

#### Basic Pattern with Error Handling

```luau
--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local playerStore = DataStoreService:GetDataStore("PlayerData_v1")

type SaveData = {
    coins: number,
    level: number,
    inventory: { string },
    lastSaved: number,
}

local DEFAULT_DATA: SaveData = {
    coins = 0,
    level = 1,
    inventory = {},
    lastSaved = 0,
}

local sessionData: { [number]: SaveData } = {} -- userId -> data

local function loadPlayerDataAsync(player: Player): SaveData?
    local key = `Player_{player.UserId}`
    local success, result = pcall(function()
        return playerStore:GetAsync(key)
    end)

    if success then
        if result then
            return result :: SaveData
        else
            -- New player, return defaults
            return table.clone(DEFAULT_DATA)
        end
    else
        warn(`Failed to load data for {player.Name}: {result}`)
        return nil -- Caller must handle nil (do not give defaults on failure)
    end
end

local function savePlayerDataAsync(player: Player): boolean
    local data = sessionData[player.UserId]
    if not data then return false end

    local key = `Player_{player.UserId}`
    data.lastSaved = os.time()

    local success, err = pcall(function()
        playerStore:UpdateAsync(key, function(oldData)
            -- Only save if our data is newer (prevents race conditions)
            if oldData and oldData.lastSaved and oldData.lastSaved > data.lastSaved then
                return nil -- Abort: another server saved more recently
            end
            return data
        end)
    end)

    if not success then
        warn(`Failed to save data for {player.Name}: {err}`)
    end
    return success
end

-- Player join
Players.PlayerAdded:Connect(function(player)
    local data = loadPlayerDataAsync(player)
    if data then
        sessionData[player.UserId] = data
    else
        -- Kick player if data cannot be loaded (protect from data loss)
        player:Kick("Unable to load your data. Please rejoin.")
    end
end)

-- Player leave
Players.PlayerRemoving:Connect(function(player)
    savePlayerDataAsync(player)
    sessionData[player.UserId] = nil
end)

-- Periodic auto-save (every 5 minutes)
task.spawn(function()
    while true do
        task.wait(300)
        for _, player in Players:GetPlayers() do
            task.spawn(savePlayerDataAsync, player)
        end
    end
end)

-- Save all on server shutdown
game:BindToClose(function()
    local threads = {}
    for _, player in Players:GetPlayers() do
        table.insert(threads, task.spawn(savePlayerDataAsync, player))
    end
    -- BindToClose gives ~30 seconds before forced shutdown
end)
```

#### DataStore Best Practices

- **Use `UpdateAsync` over `SetAsync`** when multiple servers might modify the same key (prevents race conditions)
- **Use `pcall` on every DataStore call** -- they can fail due to rate limits or outages
- **Implement retry logic** with exponential backoff for critical saves
- **Check request budget** with `DataStoreService:GetRequestBudgetForRequestType()` before making calls
- **Kick players on load failure** rather than giving them default data (which would overwrite real data on save)
- **Save on leave, periodically, and on shutdown** via `game:BindToClose()`
- **Use key prefixes** for organization: `Player_{userId}`, `Guild_{guildId}`
- **Version your DataStore name** (e.g., `PlayerData_v2`) to handle schema migrations
- **Use MemoryStoreService** for temporary/ephemeral data (leaderboards, matchmaking queues) -- it auto-expires after 45 days

### 3.4 RunService for Game Loops

RunService provides events that hook into the engine's frame-by-frame execution:

| Event | When It Fires | Context | Use Case |
|---|---|---|---|
| `PreRender` | Before frame renders | Client only | Camera, UI updates, visual prep |
| `PreSimulation` | Before physics step | Both | Apply forces/velocities before physics |
| `PostSimulation` | After physics step | Both | React to physics results |
| `Heartbeat` | After physics, before next frame | Both | General game logic, periodic updates |

`RenderStepped` and `Stepped` are legacy names for `PreRender` and `PreSimulation` respectively. Use the new names in new code.

```luau
--!strict

local RunService = game:GetService("RunService")

-- Client: Update camera every frame before render
RunService.PreRender:Connect(function(deltaTime: number)
    updateCamera(deltaTime)
end)

-- Server: Game tick logic
RunService.Heartbeat:Connect(function(deltaTime: number)
    updateGameSystems(deltaTime)
end)

-- Server: Apply forces before physics
RunService.PreSimulation:Connect(function(deltaTime: number)
    applyWindForces(deltaTime)
end)

-- Detect context
if RunService:IsServer() then
    -- Server-only setup
elseif RunService:IsClient() then
    -- Client-only setup
end
```

**Game Loop Guidelines:**
- Keep event handlers fast -- each one blocks the frame
- Use `deltaTime` for frame-rate-independent calculations
- Avoid yielding (`task.wait()`, `:WaitForChild()`) inside RunService connections
- For expensive logic, run every N frames or use a timer accumulator:
  ```luau
  local accum = 0
  RunService.Heartbeat:Connect(function(dt)
      accum += dt
      if accum >= 0.1 then -- Run at ~10 Hz instead of 60 Hz
          accum = 0
          expensiveUpdate()
      end
  end)
  ```

### 3.5 CollectionService for Tagging

CollectionService lets you assign string tags to instances and iterate over all instances with a given tag. It is the Roblox equivalent of an entity query by component.

```luau
--!strict

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

-- Tags can be applied in Studio (via the Tag Editor plugin) or in code:
CollectionService:AddTag(part, "Lava")

-- Process all instances with a tag
for _, lavaPart in CollectionService:GetTagged("Lava") do
    setupLavaPart(lavaPart)
end

-- React to new/removed tagged instances (handles streaming & runtime changes)
CollectionService:GetInstanceAddedSignal("Lava"):Connect(function(instance)
    setupLavaPart(instance)
end)

CollectionService:GetInstanceRemovedSignal("Lava"):Connect(function(instance)
    cleanupLavaPart(instance)
end)
```

#### Common Tag-Based Component Pattern

```luau
--!strict

-- A reusable pattern: "component" modules that manage tagged instances

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local TAG = "SpinningPart"

local spinningParts: { [BasePart]: { speed: number } } = {}

local function onAdded(instance: Instance)
    if not instance:IsA("BasePart") then return end
    local speed = instance:GetAttribute("SpinSpeed") or 1
    spinningParts[instance] = { speed = speed }
end

local function onRemoved(instance: Instance)
    if not instance:IsA("BasePart") then return end
    spinningParts[instance] = nil
end

-- Initialize existing tagged instances
for _, inst in CollectionService:GetTagged(TAG) do
    onAdded(inst)
end

CollectionService:GetInstanceAddedSignal(TAG):Connect(onAdded)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(onRemoved)

-- Update loop
RunService.Heartbeat:Connect(function(dt: number)
    for part, data in spinningParts do
        part.CFrame *= CFrame.Angles(0, data.speed * dt, 0)
    end
end)
```

### 3.6 Signal / Event Patterns

Roblox has built-in `RBXScriptSignal` events on all instances. For custom events, use a Signal library.

#### Using Built-in Events

```luau
-- Connect to an event (returns RBXScriptConnection)
local connection = part.Touched:Connect(function(otherPart)
    print(otherPart.Name, "touched", part.Name)
end)

-- Disconnect when done
connection:Disconnect()

-- Wait for an event to fire once
local otherPart = part.Touched:Wait()

-- One-shot connection pattern
local connection
connection = part.Touched:Connect(function(otherPart)
    connection:Disconnect()
    handleFirstTouch(otherPart)
end)

-- Or use :Once() (modern API)
part.Touched:Once(function(otherPart)
    handleFirstTouch(otherPart)
end)
```

#### Custom Signal (GoodSignal / RbxUtil Signal)

GoodSignal is the community standard for custom events. It has full API parity with `RBXScriptSignal` and is implemented in pure Luau with no memory leaks.

```luau
--!strict

-- Install via Wally: Signal = "sleitnick/signal@2.0.0"
local Signal = require(path.to.Signal)

-- Creating signals in a class
local HealthComponent = {}
HealthComponent.__index = HealthComponent

function HealthComponent.new(maxHealth: number)
    local self = setmetatable({
        health = maxHealth,
        maxHealth = maxHealth,
        Changed = Signal.new(),  -- Custom signal
        Died = Signal.new(),     -- Custom signal
    }, HealthComponent)
    return self
end

function HealthComponent:TakeDamage(amount: number)
    self.health = math.max(0, self.health - amount)
    self.Changed:Fire(self.health, self.maxHealth)
    if self.health <= 0 then
        self.Died:Fire()
    end
end

function HealthComponent:Destroy()
    self.Changed:Destroy()
    self.Died:Destroy()
end

-- Usage
local health = HealthComponent.new(100)
health.Changed:Connect(function(current, max)
    print(`Health: {current}/{max}`)
end)
health.Died:Connect(function()
    print("Entity died!")
end)
health:TakeDamage(30)
```

Signal API:
- `Signal.new()` -- Create a new signal
- `signal:Connect(fn)` -- Subscribe, returns connection
- `signal:Once(fn)` -- Subscribe for one firing
- `signal:Fire(...)` -- Dispatch to all listeners
- `signal:Wait()` -- Yield until next fire, returns arguments
- `signal:DisconnectAll()` -- Remove all connections
- `signal:Destroy()` -- Clean up the signal

---

## 4. Development Tools

### 4.1 Rokit (Toolchain Manager)

Rokit is the recommended way to install and manage all Roblox development tools. It pins exact versions per-project via `rokit.toml`.

#### Installation

```bash
# macOS / Linux
curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash

# Windows (PowerShell)
Invoke-RestMethod https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | Invoke-Expression
```

#### Configuration (`rokit.toml`)

```toml
[tools]
rojo = "rojo-rbx/rojo@7.5.1"
wally = "UpliftGames/wally@0.3.2"
selene = "Kampfkarren/selene@0.28.0"
stylua = "JohnnyMorganz/stylua@2.1.0"
wally-package-types = "JohnnyMorganz/wally-package-types@1.3.2"
```

```bash
# Install all tools specified in rokit.toml
rokit install

# Add a new tool
rokit add rojo-rbx/rojo
```

Rokit is compatible with existing `foreman.toml` and `aftman.toml` files.

### 4.2 Selene (Linter)

Selene is an opinionated static analysis tool for Luau that catches bugs, unused variables, deprecated API usage, and style issues.

#### Configuration (`selene.toml`)

```toml
std = "roblox"

[rules]
unused_variable = "warn"
shadowing = "warn"
empty_if = "warn"
incorrect_standard_library_use = "deny"
```

#### Usage

```bash
# Lint all files
selene src/

# Lint with specific config
selene --config selene.toml src/
```

#### Inline Overrides

```luau
-- selene: allow(unused_variable)
local _placeholder = something()
```

### 4.3 Wally (Package Manager)

Wally is a package manager inspired by Cargo and npm. Packages are hosted on the Wally registry at https://wally.run.

#### Configuration (`wally.toml`)

```toml
[package]
name = "your-username/my-game"
version = "0.1.0"
registry = "https://github.com/UpliftGames/wally-index"
realm = "shared"

[dependencies]
Signal = "sleitnick/signal@2.0.0"
Knit = "sleitnick/knit@1.7.0"
Promise = "evaera/promise@4.0.0"
TableUtil = "sleitnick/table-util@1.2.0"

[server-dependencies]
ProfileService = "madstudioroblox/profileservice@1.2.0"
DataStoreService2 = "kampfkarren/data-store2@1.5.0"

[dev-dependencies]
TestEZ = "roblox/testez@0.4.1"
```

#### Usage

```bash
# Install all dependencies
wally install

# This creates:
#   Packages/       (shared dependencies)
#   ServerPackages/ (server-only dependencies)
#   DevPackages/    (dev dependencies)

# Generate Luau types for Wally packages (for LSP autocomplete)
wally-package-types --sourcemap sourcemap.json Packages/
```

In your `default.project.json`, map these directories:

```json
"ReplicatedStorage": {
    "$className": "ReplicatedStorage",
    "Packages": { "$path": "Packages" }
},
"ServerStorage": {
    "$className": "ServerStorage",
    "ServerPackages": { "$path": "ServerPackages" }
}
```

### 4.4 StyLua (Formatter)

StyLua is an opinionated code formatter for Luau, following the Roblox Lua style guide.

#### Configuration (`.stylua.toml`)

```toml
column_width = 120
line_endings = "Unix"
indent_type = "Tabs"
indent_width = 4
quote_style = "AutoPreferDouble"
call_parentheses = "Always"
```

#### Usage

```bash
# Format all files
stylua src/

# Check formatting without modifying
stylua --check src/

# Format a single file
stylua src/Server/Services/DataService.luau
```

Integrates with VS Code via the `JohnnyMorganz.stylua` extension for format-on-save.

### 4.5 Luau Language Server (luau-lsp)

The primary language server for Luau development, providing IDE features in external editors.

#### Features

- Full autocomplete with Roblox API types loaded out of the box
- Type checking (respects `--!strict` / `.luaurc`)
- Go-to-definition, find-references, rename
- Automatic `require()` completion (suggests modules as you type)
- Rojo sourcemap integration (resolves `game.ReplicatedStorage.Modules.Foo` paths)
- Moonwave doc comment support for hover documentation
- Diagnostics and inline error reporting

#### VS Code Setup

Install the `JohnnyMorganz.luau-lsp` extension. Key settings:

```json
{
    "luau-lsp.sourcemap.enabled": true,
    "luau-lsp.sourcemap.rojoProjectFile": "default.project.json",
    "luau-lsp.completion.suggestImports": true,
    "luau-lsp.types.roblox": true
}
```

#### `.luaurc` Configuration

```json
{
    "languageMode": "strict",
    "lint": {
        "*": true
    },
    "aliases": {
        "Shared": "src/Shared",
        "Server": "src/Server",
        "Client": "src/Client"
    }
}
```

### 4.6 TestEZ (Testing Framework)

TestEZ is a BDD-style testing framework for Roblox Luau, inspired by RSpec, Mocha, and Busted.

#### File Convention

Test files use the `.spec.lua` or `.spec.luau` suffix and live alongside the modules they test:

```
src/Shared/
    MathUtil.luau
    MathUtil.spec.luau
```

Exclude test files from production builds in `default.project.json`:

```json
"globIgnorePaths": ["**/*.spec.lua", "**/*.spec.luau"]
```

#### Writing Tests

```luau
-- MathUtil.spec.luau
return function()
    local MathUtil = require(script.Parent.MathUtil)

    describe("lerp", function()
        it("should return the start value at t=0", function()
            expect(MathUtil.lerp(0, 100, 0)).to.equal(0)
        end)

        it("should return the end value at t=1", function()
            expect(MathUtil.lerp(0, 100, 1)).to.equal(100)
        end)

        it("should return the midpoint at t=0.5", function()
            expect(MathUtil.lerp(0, 100, 0.5)).to.equal(50)
        end)
    end)

    describe("clamp", function()
        it("should clamp values below minimum", function()
            expect(MathUtil.clamp(-5, 0, 10)).to.equal(0)
        end)

        it("should clamp values above maximum", function()
            expect(MathUtil.clamp(15, 0, 10)).to.equal(10)
        end)

        it("should pass through values in range", function()
            expect(MathUtil.clamp(5, 0, 10)).to.equal(5)
        end)
    end)
end
```

#### TestEZ Assertion API

```luau
expect(value).to.equal(other)        -- Strict equality
expect(value).to.be.ok()             -- Not nil and not false
expect(value).to.be.near(other, eps) -- Approximate equality
expect(value).to.be.a("string")      -- Type check
expect(fn).to.throw()                -- Expects an error
expect(value).never.to.equal(other)  -- Negation
```

#### Running Tests

Tests can be run inside Roblox Studio with a test runner script, or in CI using tools like `run-in-roblox` or `lune`.

### 4.7 Moonwave (Documentation Generator)

Moonwave generates documentation websites from doc comments in Luau source code.

#### Installation

```bash
# Via npm
npm install -g moonwave
```

#### Doc Comment Format

```luau
--[=[
    Creates a new Weapon instance with the given configuration.

    ```lua
    local sword = Weapon.new({
        name = "Iron Sword",
        damage = 25,
        cooldown = 0.5,
    })
    ```

    @param config WeaponConfig -- The weapon configuration table
    @return Weapon -- The newly created weapon instance
    @within Weapon
    @since 1.0.0
]=]
function Weapon.new(config: WeaponConfig): Weapon
    -- ...
end

--- Deals damage to the target entity.
--- @param target Entity -- The entity to damage
--- @param multiplier number? -- Optional damage multiplier (default 1.0)
--- @return number -- The actual damage dealt after modifiers
--- @error "InvalidTarget" -- Thrown if target is nil or dead
--- @within Weapon
function Weapon:Attack(target: Entity, multiplier: number?): number
    -- ...
end
```

#### Key Moonwave Tags

| Tag | Description |
|---|---|
| `@class Name` | Declares a class (typically one per file) |
| `@within ClassName` | Associates a member with a class |
| `@param name Type -- Description` | Documents a parameter |
| `@return Type -- Description` | Documents a return value |
| `@prop name Type` | Documents a property |
| `@type Name Type` | Declares a type alias |
| `@interface Name` | Documents a table shape |
| `@function Name` | Documents a function (for auto-generated ones) |
| `@method Name` | Like `@function` but indicates colon invocation |
| `@yields` | Marks a function as yielding |
| `@error Type -- Description` | Documents potential errors |
| `@tag TagName` | Adds a visual label |
| `@since Version` | Version when added |
| `@deprecated Version -- Reason` | Marks as deprecated |
| `@private` | Hides from public docs |
| `@server` / `@client` | Indicates execution context |
| `@readonly` | Property cannot be modified |

#### Building Documentation

```bash
# Serve locally with hot-reload
moonwave dev

# Build static site
moonwave build
```

---

## 5. Project Architecture Patterns

### 5.1 Knit Framework Pattern

Knit is a lightweight framework that provides a Service/Controller architecture with automatic networking. It is the most popular framework in the Roblox Luau ecosystem.

#### Core Concepts

- **Services** (server-side): Singleton modules that handle server logic. Methods in the `Client` table are automatically exposed via RemoteEvents/RemoteFunctions.
- **Controllers** (client-side): Singleton modules that handle client logic. Can access service client methods seamlessly.
- **Lifecycle**: `KnitInit()` runs first (for setup, no cross-service calls). `KnitStart()` runs after all init completes (safe to call other services/controllers).

#### Server Bootstrap (`init.server.luau`)

```luau
--!strict

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Load all service modules (each calls Knit.CreateService internally)
for _, module in ServerScriptService.Server.Services:GetDescendants() do
    if module:IsA("ModuleScript") then
        require(module)
    end
end

Knit.Start():catch(warn):await()
print("Knit server started")
```

#### Service Example

```luau
--!strict

local Knit = require(game:GetService("ReplicatedStorage").Packages.Knit)
local Players = game:GetService("Players")

local CoinService = Knit.CreateService({
    Name = "CoinService",

    -- Client-exposed methods (auto-networked)
    Client = {
        CoinChanged = Knit.CreateSignal(), -- RemoteEvent signal
    },
})

-- Private server state
local playerCoins: { [number]: number } = {}

-- Client-callable method (auto RemoteFunction)
function CoinService.Client:GetCoins(player: Player): number
    return self.Server:GetCoins(player)
end

-- Server-only methods
function CoinService:GetCoins(player: Player): number
    return playerCoins[player.UserId] or 0
end

function CoinService:AddCoins(player: Player, amount: number)
    local userId = player.UserId
    playerCoins[userId] = (playerCoins[userId] or 0) + amount
    self.Client.CoinChanged:Fire(player, playerCoins[userId])
end

function CoinService:KnitInit()
    Players.PlayerAdded:Connect(function(player)
        playerCoins[player.UserId] = 0
    end)
    Players.PlayerRemoving:Connect(function(player)
        playerCoins[player.UserId] = nil
    end)
end

function CoinService:KnitStart()
    -- Safe to reference other services here
    local DataService = Knit.GetService("DataService")
    -- ...
end

return CoinService
```

#### Client Bootstrap (`init.client.luau`)

```luau
--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local Knit = require(ReplicatedStorage.Packages.Knit)

-- Load all controller modules
for _, module in StarterPlayer.StarterPlayerScripts.Client.Controllers:GetDescendants() do
    if module:IsA("ModuleScript") then
        require(module)
    end
end

Knit.Start():catch(warn):await()
print("Knit client started")
```

#### Controller Example

```luau
--!strict

local Knit = require(game:GetService("ReplicatedStorage").Packages.Knit)

local CoinController = Knit.CreateController({
    Name = "CoinController",
})

function CoinController:KnitStart()
    local CoinService = Knit.GetService("CoinService")

    -- Call server method (returns a Promise)
    CoinService:GetCoins():andThen(function(coins)
        print("Current coins:", coins)
    end)

    -- Listen for server signals
    CoinService.CoinChanged:Connect(function(newAmount)
        updateCoinUI(newAmount)
    end)
end

return CoinController
```

#### Knit Trade-offs

**Pros:**
- Eliminates manual RemoteEvent/RemoteFunction boilerplate
- Enforces consistent service/controller structure
- Battle-tested in production at scale
- Available via Wally

**Cons:**
- IntelliSense/autocomplete does not work well for cross-service references or client-to-service calls (LSP limitation)
- Adds a layer of abstraction over Roblox networking
- All services must be loaded before `Knit.Start()` is called

### 5.2 ECS (Entity Component System) Approaches

ECS is an alternative to OOP that uses composition over inheritance. Instead of class hierarchies, entities are just IDs, components are data bags, and systems are functions that process entities with specific component sets.

#### Why ECS for Roblox?

- **Loose coupling**: Systems interact through data, not inheritance
- **Modularity**: Components and systems transfer between projects
- **Flexibility**: Any entity can have any combination of components
- **Single responsibility**: Each system handles one task
- **Performance**: Data-oriented design can be cache-friendly

#### Matter Library

Matter is the most popular ECS library for Roblox Luau. Install via Wally: `matter = "matter-ecs/matter@0.8.0"`.

```luau
--!strict

local Matter = require(path.to.Matter)

-- Define components (pure data)
local Health = Matter.component("Health")   -- { current: number, max: number }
local Position = Matter.component("Position") -- { x: number, y: number, z: number }
local Velocity = Matter.component("Velocity") -- { x: number, y: number, z: number }
local Enemy = Matter.component("Enemy")     -- { type: string }

-- Create a world
local world = Matter.World.new()

-- Spawn entities
local entityId = world:spawn(
    Health({ current = 100, max = 100 }),
    Position({ x = 0, y = 5, z = 0 }),
    Velocity({ x = 1, y = 0, z = 0 }),
    Enemy({ type = "goblin" })
)

-- Define systems (pure functions)
local function movementSystem(world)
    for id, pos, vel in world:query(Position, Velocity) do
        world:insert(id, pos:patch({
            x = pos.x + vel.x,
            y = pos.y + vel.y,
            z = pos.z + vel.z,
        }))
    end
end

local function damageSystem(world)
    for id, health in world:query(Health) do
        if health.current <= 0 then
            world:despawn(id)
        end
    end
end
```

#### Matter Bootstrap with RunService

```luau
local Matter = require(path.to.Matter)
local RunService = game:GetService("RunService")

local world = Matter.World.new()
local state = {}

local loop = Matter.Loop.new(world, state)

-- Register systems
local systems = {
    require(path.to.movementSystem),
    require(path.to.damageSystem),
    require(path.to.renderSystem),
}

loop:scheduleSystems(systems)

-- Connect to the game loop
loop:begin({
    default = RunService.Heartbeat,
})
```

#### Hybrid: CollectionService Tags as Components

For simpler games, you can use CollectionService tags and Instance attributes as a lightweight ECS without a library:

```luau
-- Tags act as components: "Damageable", "Poisoned", "Burning"
-- Attributes act as component data: instance:GetAttribute("Health")
-- Systems are scripts that query by tag and update each frame

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

-- "BurningSystem" -- processes all entities with "Burning" tag
RunService.Heartbeat:Connect(function(dt)
    for _, instance in CollectionService:GetTagged("Burning") do
        local health = instance:GetAttribute("Health") or 0
        local burnDps = instance:GetAttribute("BurnDamage") or 5
        instance:SetAttribute("Health", health - burnDps * dt)

        if health <= 0 then
            CollectionService:RemoveTag(instance, "Burning")
            -- Handle death...
        end
    end
end)
```

### 5.3 Service/Controller Pattern (Without Knit)

You can implement the service/controller pattern without a framework using plain ModuleScripts:

#### Server Service

```luau
--!strict
-- src/Server/Services/CombatService.luau

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local CombatService = {}

local attackRemote: RemoteEvent

function CombatService:Init()
    attackRemote = Instance.new("RemoteEvent")
    attackRemote.Name = "AttackRemote"
    attackRemote.Parent = ReplicatedStorage:WaitForChild("Remotes")

    attackRemote.OnServerEvent:Connect(function(player, targetId)
        self:HandleAttack(player, targetId)
    end)
end

function CombatService:Start()
    -- Called after all services have Init'd
    -- Safe to reference other services
end

function CombatService:HandleAttack(player: Player, targetId: number)
    -- Validate and process
end

return CombatService
```

#### Server Bootstrap

```luau
--!strict
-- src/Server/init.server.luau

local ServerScriptService = game:GetService("ServerScriptService")

-- Collect all services
local services = {}
for _, module in ServerScriptService.Server.Services:GetChildren() do
    if module:IsA("ModuleScript") then
        local service = require(module)
        table.insert(services, service)
    end
end

-- Phase 1: Initialize all services
for _, service in services do
    if service.Init then
        service:Init()
    end
end

-- Phase 2: Start all services (cross-references are now safe)
for _, service in services do
    if service.Start then
        task.spawn(service.Start, service)
    end
end

print("All server services started")
```

This pattern gives you full control without framework overhead, and IntelliSense works perfectly since you have direct references to modules.

### 5.4 State Management

#### Simple Approach: Shared State Module

```luau
--!strict
-- src/Shared/GameState.luau

local Signal = require(path.to.Signal)

export type GameState = {
    phase: "lobby" | "playing" | "intermission",
    roundTime: number,
    scores: { [number]: number }, -- userId -> score
}

local GameState = {}

local state: GameState = {
    phase = "lobby",
    roundTime = 0,
    scores = {},
}

GameState.Changed = Signal.new()

function GameState:Get(): GameState
    return state
end

function GameState:Set(newState: GameState)
    local oldState = state
    state = newState
    GameState.Changed:Fire(newState, oldState)
end

function GameState:Update(partial: { [string]: any })
    local newState = table.clone(state)
    for key, value in partial do
        (newState :: any)[key] = value
    end
    self:Set(newState)
end

return GameState
```

#### Rodux (Redux-Inspired)

Rodux is a formal state management library for Roblox, inspired by Redux. Best suited for complex UI-driven applications.

```luau
--!strict

local Rodux = require(path.to.Rodux)

-- Define action types
type AddCoinAction = { type: "addCoins", userId: number, amount: number }
type SetPhaseAction = { type: "setPhase", phase: string }
type Action = AddCoinAction | SetPhaseAction

-- Define state shape
type State = {
    coins: { [number]: number },
    phase: string,
}

-- Reducers (pure functions)
local function coinsReducer(state: { [number]: number }?, action: Action)
    state = state or {}
    if action.type == "addCoins" then
        local newState = table.clone(state)
        newState[action.userId] = (newState[action.userId] or 0) + action.amount
        return newState
    end
    return state
end

local function phaseReducer(state: string?, action: Action)
    state = state or "lobby"
    if action.type == "setPhase" then
        return action.phase
    end
    return state
end

-- Combine reducers
local reducer = Rodux.combineReducers({
    coins = coinsReducer,
    phase = phaseReducer,
})

-- Create store
local store = Rodux.Store.new(reducer)

-- Dispatch actions
store:dispatch({ type = "addCoins", userId = 12345, amount = 50 })
store:dispatch({ type = "setPhase", phase = "playing" })

-- Subscribe to changes
store.changed:connect(function(newState: State, oldState: State)
    if newState.phase ~= oldState.phase then
        print("Phase changed to:", newState.phase)
    end
end)

-- Read state
local currentState = store:getState()
```

#### Choosing a State Management Approach

| Approach | Best For | Complexity |
|---|---|---|
| Module with Signal | Small-medium games, simple state | Low |
| Rodux | Complex UI, many state slices, undo/redo | High |
| Attributes on Instances | Per-instance state (health, speed) | Low |
| ValueObjects (IntValue, etc.) | Simple replicated state | Low |

### 5.5 Putting It All Together: Recommended Stack

For a new, large-scale Roblox game using professional tooling:

| Category | Recommendation |
|---|---|
| **Toolchain** | Rokit (manages all tools below) |
| **Project Management** | Rojo v7 |
| **Package Manager** | Wally |
| **Linter** | Selene |
| **Formatter** | StyLua |
| **Language Server** | luau-lsp |
| **Testing** | TestEZ or Jest-Roblox |
| **Documentation** | Moonwave |
| **Architecture** | Knit (convenience) or manual Service/Controller (control) |
| **State** | Module + Signal for most cases; Rodux for complex UI apps |
| **Networking** | Knit auto-networking or manual RemoteEvent management |
| **ECS** | Matter (if game logic benefits from composition) |
| **Custom Events** | Signal (sleitnick/signal via Wally) |
| **Type Safety** | `--!strict` globally via `.luaurc` |
| **Version Control** | Git + GitHub/GitLab |

#### Complete Project Setup Checklist

```bash
# 1. Initialize project
mkdir my-game && cd my-game
rokit init
rokit add rojo-rbx/rojo
rokit add UpliftGames/wally
rokit add Kampfkarren/selene
rokit add JohnnyMorganz/stylua
rokit add JohnnyMorganz/wally-package-types
rokit install

# 2. Initialize Rojo project
rojo init

# 3. Initialize Wally
wally init

# 4. Create config files
# .luaurc, selene.toml, .stylua.toml (see sections above)

# 5. Initialize Git
git init
# Add .gitignore (see section 1.6)

# 6. Install dependencies
wally install

# 7. Generate sourcemap for LSP
rojo sourcemap default.project.json -o sourcemap.json

# 8. Start development
rojo serve
# Open Roblox Studio, connect via Rojo plugin
```

---

## Sources

- [Rojo Documentation - Introduction](https://rojo.space/docs/v7/)
- [Rojo Sync Details](https://rojo.space/docs/v7/sync-details/)
- [Rojo Project Format](https://rojo.space/docs/v7/project-format/)
- [Luau Language - Syntax](https://luau.org/syntax)
- [Luau Language - Types](https://luau.org/types/)
- [Luau Language - Why Luau](https://luau.org/why/)
- [Luau Language - Performance](https://luau.org/performance/)
- [Kampfkarren's Luau Guidelines](https://github.com/Kampfkarren/kampfkarren-luau-guidelines)
- [Roblox Creator Docs - Remote Events](https://create.roblox.com/docs/scripting/events/remote)
- [Roblox Creator Docs - RunService](https://create.roblox.com/docs/reference/engine/classes/RunService)
- [Roblox Creator Docs - CollectionService](https://create.roblox.com/docs/reference/engine/classes/CollectionService)
- [Roblox Creator Docs - DataStore Best Practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [Knit Framework](https://sleitnick.github.io/Knit/)
- [Knit GitHub](https://github.com/Sleitnick/Knit)
- [Matter ECS GitHub](https://github.com/matter-ecs/matter)
- [Rodux GitHub](https://github.com/Roblox/rodux)
- [GoodSignal GitHub](https://github.com/stravant/goodsignal)
- [Signal - RbxUtil](https://sleitnick.github.io/RbxUtil/api/Signal/)
- [Wally Package Manager](https://wally.run/)
- [Wally GitHub](https://github.com/UpliftGames/wally)
- [Selene GitHub](https://github.com/Kampfkarren/selene)
- [StyLua GitHub](https://github.com/JohnnyMorganz/StyLua)
- [luau-lsp GitHub](https://github.com/JohnnyMorganz/luau-lsp)
- [Rokit GitHub](https://github.com/rojo-rbx/rokit)
- [TestEZ GitHub](https://github.com/Roblox/testez)
- [TestEZ - Writing Tests](https://roblox.github.io/testez/getting-started/writing-tests/)
- [Moonwave GitHub](https://github.com/UpliftGames/moonwave)
- [Moonwave Tag List](https://eryn.io/moonwave/docs/TagList/)
- [Roblox DevForum - OOP with Luau](https://devforum.roblox.com/t/object-oriented-programming-with-luau-in-2023/2135043)
- [Roblox DevForum - Luau Optimizations](https://devforum.roblox.com/t/luau-optimizations-make-your-game-run-faster/4378272)
- [Roblox DevForum - ECS in Roblox Studio](https://devforum.roblox.com/t/ecs-in-roblox-studio-why-is-it-better-than-oop-and-how-to-cook-it/3962745)
- [Roblox DevForum - Selene, StyLua, and Roblox LSP](https://devforum.roblox.com/t/selene-stylua-and-roblox-lsp-what-they-do-why-you-should-use-them/1977666)
- [SolarHorizon - Fully Managed Rojo](https://solarhorizon.dev/2024/07/30/top-to-bottom-fully-managed-rojo/)
