# Performance Optimization & Technical Constraints in Roblox

> Reference guide for AI agents building Roblox games. Contains specific numbers, limits, and Roblox-specific techniques derived from official documentation and community best practices.

---

## Table of Contents

1. [Polygon & Mesh Budgets](#1-polygon--mesh-budgets)
2. [Memory Management](#2-memory-management)
3. [Rendering Optimization](#3-rendering-optimization)
4. [Script Performance](#4-script-performance)
5. [Physics Optimization](#5-physics-optimization)
6. [Mobile Optimization](#6-mobile-optimization)
7. [Monitoring & Profiling](#7-monitoring--profiling)

---

## 1. Polygon & Mesh Budgets

### Triangle Count Limits Per Mesh

| Import Method | Max Triangles Per Mesh |
|---|---|
| 3D Importer (Studio) | 20,000 |
| Asset Manager | 10,000 |
| CSG/Union Operations | ~5,000 |
| FBX file | Up to 200 objects, each up to 10,000 triangles |
| OBJ file | All selections combined into a single mesh |

### Recommended Triangle Counts by Object Type

| Object Type | Triangle Budget |
|---|---|
| Hero/player character model | 4,000-8,000 |
| NPC close-range | 3,000-6,000 |
| Weapon/tool (held item) | 1,000-3,000 |
| Small prop (decorative) | 100-500 |
| Medium environment piece | 500-2,000 |
| Large building/structure | 2,000-8,000 |
| Distant background object | 200-1,000 |
| Vegetation/foliage piece | 200-800 |
| Vehicle | 3,000-8,000 |

**General rule:** The fewer triangles the better. Even a 1% improvement per model matters at scale across hundreds or thousands of instances.

### MeshPart Optimization

- **RenderFidelity settings** (ordered by performance cost):
  - **Performance**: Automatically reduces triangles based on device capability. Use for decorative, non-critical, or distant elements (clouds, background statues).
  - **Automatic**: Degrades mesh detail based on camera distance. LOD levels reduce triangles by roughly half at each step: high to medium at ~250 studs, medium to low at ~500 studs.
  - **Precise**: Maintains full triangle count at all distances. Only use for critical foreground geometry.
- **Reuse MeshIds**: The engine downloads a mesh only once and reuses the data for all instances sharing the same MeshId. This is one of the most impactful optimizations available.
- **Avoid DoubleSided rendering**: Not optimized in the Roblox renderer.
- **CastShadow**: Disable on small parts or objects already in shadow. Shadows are expensive.

### Union vs MeshPart Performance

| Factor | MeshPart | UnionOperation (CSG) | Raw Parts |
|---|---|---|---|
| Rendering efficiency | Best | Worst (suboptimal topology) | Good for simple shapes |
| Triangle control | Full (external modeling) | None (auto-generated, often excessive) | N/A (primitive shapes) |
| LOD support | Yes (via RenderFidelity) | Limited | No (no LOD) |
| Draw call overhead | Lowest (instancing support) | Higher | Variable |
| Collision options | All fidelity modes | All fidelity modes | Box only |
| Memory per instance | Low | Higher (stores CSG data) | Lowest |

**Key recommendation**: Always prefer MeshParts over Unions for complex geometry. Convert existing Unions to MeshParts using Export Selection in Studio, then re-import.

### When to Use CSG vs Pre-Made Meshes

**Use CSG (Unions) when:**
- Rapid prototyping during early development
- Simple shapes that combine 2-3 primitives
- One-off unique pieces that won't be duplicated many times
- The result stays under ~5,000 triangles

**Use pre-made meshes (MeshParts) when:**
- The object will be instanced many times (trees, rocks, furniture)
- You need precise triangle count control
- Mobile optimization is a priority
- LOD (RenderFidelity = Automatic) is desired
- The object exceeds a few hundred triangles

### LOD (Level of Detail) Implementation

Roblox handles LOD automatically through the **RenderFidelity** property on MeshParts and UnionOperations:

- **Automatic mode** switches between three detail levels:
  - **High**: Full mesh detail (0-250 studs from camera)
  - **Medium**: ~50% triangle count (250-500 studs)
  - **Low**: ~25% triangle count (500+ studs)
- **Performance mode** adapts LOD to device capability, reducing more aggressively on lower-end hardware.
- Parts (primitives) do NOT support LOD since they are already simple geometry.

For custom LOD beyond the built-in system, you can implement manual LOD swapping by detecting camera distance and swapping MeshIds between high/medium/low-poly versions of the same object.

### Total Scene Polygon Budgets

| Platform | Recommended Max Parts | Draw Call Target | Notes |
|---|---|---|---|
| Mobile (low-end) | ~50,000 | Under 300 | 2-3 GB RAM devices |
| Mobile (mid-range) | ~75,000 | Under 500 | 4-6 GB RAM devices |
| PC (average) | ~100,000-150,000 | Under 800 | With StreamingEnabled |
| PC (high-end) | ~200,000+ | Under 1,200 | Requires aggressive LOD |

**Critical note**: These are total scene budgets WITH StreamingEnabled active. Without streaming, the entire map loads at once, dramatically reducing these limits. Use StreamingEnabled for any map larger than a single room.

---

## 2. Memory Management

### Memory Categories (Developer Console)

The Developer Console (F9) tracks memory across these categories:

**CoreMemory:**
- Networking, avatars, GUI engine internals

**PlaceMemory (your content):**
| Category | What It Tracks |
|---|---|
| HttpCache | Assets loaded from Roblox servers (images, meshes) |
| Instances | All objects in the experience |
| Signals | Event connections between instances |
| LuaHeap | Script memory (engine + custom scripts) |
| Script | Luau script allocations |
| PhysicsCollision | Collision geometry data |
| PhysicsParts | Physics geometry and kinetics |
| GraphicsMeshParts | Mesh rendering data |
| GraphicsTexture | Texture VRAM usage |
| GraphicsTextureCharacter | Avatar texture memory |
| GraphicsParticles | Particle system memory |
| GraphicsParts | Primitive part rendering data |
| GraphicsSpatialHash | Spatial indexing structures |
| GraphicsTerrain | Terrain rendering data |
| Sounds | Audio file memory |
| StreamingSounds | Streaming audio memory |
| TerrainVoxels | Terrain voxel data |
| TerrainPhysics | Terrain collision data |
| Gui | Common GUI element memory |
| Animation | Animation data and poses |
| Navigation | PathfindingService structures |

**PlaceScriptMemory** and **CoreScriptMemory**: Script-specific allocations.

**UntrackedMemory**: Allocations the system cannot attribute to specific categories.

### Server Memory Budget

The server memory formula is:

```
Total Budget = 6.25 GiB + (100 MiB x largest_number_of_connected_players)
```

- Example: 30 players = 6.25 + 3.0 = **9.25 GiB total**
- Target: Keep below **50% of total budget**
- Memory scales UP with new players but does NOT decrease when players leave (within a session)

### Texture Memory Budgets

| Texture Size | Relative Memory Cost | Recommended Use |
|---|---|---|
| 256x256 | 1x (baseline) | Small/non-interactable objects |
| 512x512 | 4x of 256 | Medium objects, mobile-friendly |
| 1024x1024 | 16x of 256 | Large hero objects, terrain |
| 4096x4096 | 256x of 256 | Decals only (special support) |

**Key facts:**
- A 1024x1024 texture uses **4x the graphics memory** of a 512x512 texture.
- Maximum standard texture upload: **1024x1024 pixels** (larger images are downscaled).
- Decals support up to **4096x4096** resolution.
- One 1024x1024 texture is significantly more performant than 4 separate 512x512 textures (fewer draw calls).
- Use single-pixel textures for solid-color metallic/roughness maps in SurfaceAppearance.
- Use JPEG for opaque textures (smaller files), PNG only when transparency is needed.

### Sound Memory Considerations

- Upload audio as **OGG format** (Roblox converts MP3 to OGG anyway, with added processing overhead).
- OGG handles looping correctly; MP3 adds silence at track ends.
- Do NOT pre-load 50+ sounds into SoundService. Instead, create Sound objects dynamically when needed and call `:Destroy()` after playback ends.
- Use `ContentProvider:PreloadAsync()` selectively for critical sounds only, not entire libraries.

### Garbage Collection in Luau

**How it works:**
- Roblox uses automatic garbage collection; you cannot force collection via `collectgarbage()`.
- Collection frequency is undocumented and subject to change.
- Objects are collected when no strong references remain.

**Common memory leak patterns:**

1. **Undisconnected event connections**: The most common leak. Connected functions hold strong references to all captured variables. If never disconnected and the source instance is never destroyed, those references persist forever.

```lua
-- BAD: Leaks if connection is never cleaned up
local connection
connection = part.Touched:Connect(function(hit)
    -- references to external variables are held forever
end)

-- GOOD: Disconnect when done
connection:Disconnect()

-- GOOD: Use :Once() for single-fire events
part.Touched:Once(function(hit)
    -- automatically disconnects after first fire
end)
```

2. **Closure references**: Functions capturing external variables maintain those references until the function itself is garbage collected.

3. **Persistent tables**: Tables referencing instances or large data prevent collection. Use weak tables when appropriate:

```lua
local cache = setmetatable({}, {__mode = "v"}) -- weak values
```

4. **Never-ending threads**: Coroutines that yield indefinitely hold all root-scope values. Wrap temporary data in `do` blocks.

5. **Callback references**: BindableFunction and RemoteFunction callbacks retain captured variables like connections do.

**Best practices:**
- Always disconnect connections when no longer needed.
- Set variables to `nil` explicitly when done.
- Use `do` blocks to limit variable scope.
- For player cleanup, disconnect all connections in `Players.PlayerRemoving`.
- Destroyed instances with active connections are automatically cleaned up (the connection is disconnected).
- Check memory with `collectgarbage("count")` (returns kilobytes).
- Root script environments may never GC until all child threads complete.

### Memory Profiling with Developer Console

1. Open Developer Console: **F9**
2. Navigate to **Memory** tab
3. Key categories to monitor:
   - **GraphicsTexture**: If high, reduce texture resolutions
   - **GraphicsMeshParts**: If high, reduce mesh complexity or enable streaming
   - **Instances**: If high, reduce part count or use streaming
   - **LuaHeap**: If growing over time, indicates a script memory leak
   - **Sounds**: If high, implement dynamic sound loading
4. Use the **Luau Heap** profiler for detailed per-object memory snapshots
   - Objects smaller than 2 KB are consolidated into a single node
   - Shows both **Size** (self + contained) and **Self** (direct allocation only)

---

## 3. Rendering Optimization

### Draw Call Reduction

**Target draw calls:**
- Low-end mobile: Under **300**
- Mid-range mobile: Under **500**
- PC: Under **800**
- View current draw calls: **Ctrl+Shift+F2** (Render Stats)

**How to reduce draw calls:**

1. **Reuse MeshIds**: Identical meshes sharing the same MeshId are batched into fewer draw calls through automatic instancing.
2. **Minimize unique materials**: Each unique material/mesh combination requires a separate draw call. Standardize on a small set of materials.
3. **Use texture atlases**: Combine multiple small textures into a single large texture. One 1024x1024 atlas is far cheaper than multiple 256x256 textures.
4. **Reduce particle emitters**: Each ParticleEmitter counts as 1 draw call regardless of particle count or shared textures.
5. **Disable `Lighting.Outlines`**: Adds draw call overhead.
6. **Use SurfaceAppearance** instead of multiple Texture/Decal objects: Roblox checks all 6 faces of a Part for Texture objects, creating overhead. SurfaceAppearance avoids this.

**Roblox automatic instancing:**
- The engine automatically batches parts and meshes sharing the same MeshId and material into instanced draw calls.
- No developer action required; just ensure you reuse MeshIds and materials.
- Same-MeshId objects with different colors/materials break instancing.

### Occlusion Culling

As of early 2025, Roblox has native occlusion culling on all platforms:

- **Automatic**: No developer action required. The engine skips rendering objects hidden behind other objects.
- **Performance impact**: ~33% frame time improvement on low-end Android, ~28% on median devices (measured during The Haunt event). Draw calls reduced from 708 to 450 in tested scenes when terrain occlusion was added.
- **Terrain support**: Fully supported as of June 2025.

**Limitations:**
- Avatars do not act as occluders (but can be occluded).
- Lights, VFX, and UI elements are not affected by occlusion culling.
- Shadows and shadow casters are not occluded.
- CSG parts can be occluded but do NOT occlude other geometry.
- Small, highly detailed meshes won't effectively occlude other objects.
- StreamingMesh models are not occluded.

### StreamingEnabled for Large Worlds

StreamingEnabled dynamically loads/unloads 3D content based on player proximity. **Enabled by default** for new places.

**Configuration properties:**

| Property | Default | Description |
|---|---|---|
| StreamingEnabled | true (new places) | Master toggle (not scriptable, set in Studio) |
| StreamingMinRadius | 64 studs | High-priority streaming radius (never streams out) |
| StreamingTargetRadius | 1024 studs | Maximum streaming distance |
| StreamingIntegrityMode | Disabled (may change) | Controls behavior when content hasn't loaded |
| StreamOutBehavior | LowMemory | When to stream out (LowMemory or Opportunistic) |

**StreamingIntegrityMode options:**
- **Disabled**: No integrity checks (current default)
- **PauseOutsideLoadedArea**: Pauses player if they move beyond loaded content. Recommended for most experiences.
- **MinimumRadiusPause**: Pauses if minimum radius content hasn't loaded. Use when raycasts or content availability is critical.

**ModelStreamingMode options (per-model control):**
| Mode | Behavior |
|---|---|
| Nonatomic | Default. Streams based on global settings. |
| Atomic | All initial descendants stream in/out together as a unit. |
| Persistent | Sent as complete unit, never streams out. Use sparingly. |
| PersistentPerPlayer | Persistent for specific players, Atomic for others. |

**Best practices:**
- Use StreamingEnabled for any world larger than a small arena.
- Do NOT set many models to Persistent; this defeats the purpose of streaming.
- Client scripts must tolerate instances being absent (use `WaitForChild`, check for `nil`).
- Minimize 3D content in ReplicatedStorage/ReplicatedFirst (ineligible for streaming, hurts join time).
- Avoid creating large moving assemblies with many instances (causes network/CPU spikes).
- Be cautious with additional replication foci; each increases server workload.
- StreamOutBehavior = "Opportunistic" streams out more aggressively, useful for very large worlds on mobile.

### Render Distance Management

- Render distance is tied to the client's graphics quality level (1-10).
- Graphics level 1 severely limits render distance.
- Developers cannot directly set render distance via script.
- StreamingEnabled with StreamingTargetRadius is the primary tool for controlling effective render distance.
- LOD (RenderFidelity = Automatic) reduces detail at distance rather than hiding objects.

### Material & Texture Atlasing

- Combine multiple small textures into a single **texture atlas** to reduce texture switches during rendering.
- Prefer **SurfaceAppearance** over Texture/Decal objects for mesh surfaces:
  - SurfaceAppearance applies to the entire mesh via UV mapping.
  - Texture objects are checked per-face (6 faces per Part), creating overhead.
- SurfaceAppearance **AlphaMode** options:
  - **Overlay**: Default, standard alpha blending.
  - **Transparency**: Opaque pixels render fully opaque, enabling proper depth occlusion. Ideal for foliage, fences, and other cutout-style geometry.

### Transparency Sorting Issues

Transparent objects in Roblox have known sorting challenges:

- Partially transparent objects cannot use standard depth testing (distant objects must remain visible behind closer transparent ones).
- Overlapping semi-transparent parts cause visual artifacts (z-fighting, incorrect draw order).
- **Mitigations:**
  - Use SurfaceAppearance with AlphaMode = Transparency for cutout textures (foliage leaves, chain-link fences) instead of Part transparency.
  - Avoid stacking multiple semi-transparent parts.
  - Keep Transparency at exactly 0 or 1 when possible; partial transparency (0.1-0.9) is the most expensive and artifact-prone.
  - If you need glass, use a single layer with moderate transparency rather than multiple stacked panes.

### Shadow Optimization

- **CastShadow property**: Toggle per-part. Disable on:
  - Small parts unlikely to produce visible shadows
  - Parts already in shadow (interior objects)
  - Decorative details (bolts, trim, small props)
- **Lighting technology** (ordered by cost):
  - **Compatibility**: Cheapest. No real-time shadows. Good for low-end mobile targeting.
  - **ShadowMap**: Mid-range. Real shadows but less realistic lighting. Good mobile/PC balance.
  - **Future**: Most expensive. Best quality with realistic global illumination. PC-focused.
- Reduce the number of **PointLight** and **SpotLight** instances; each adds rendering cost.
- Shadow rendering is one of the most expensive rendering features. A CastShadow optimizer plugin (ID: 1017932) can help bulk-manage shadow settings.

---

## 4. Script Performance

### Micro-Benchmarking in Luau

Use `os.clock()` for precise timing:

```lua
local start = os.clock()
-- code to benchmark
local elapsed = os.clock() - start
print(string.format("Elapsed: %.6f seconds", elapsed))
```

Use `debug.profilebegin()` / `debug.profileend()` for MicroProfiler labels:

```lua
debug.profilebegin("MyExpensiveOperation")
-- code to profile
debug.profileend()
```

These labels appear in the MicroProfiler timeline, enabling you to identify exactly which code sections consume the most time per frame.

### Common Performance Pitfalls

**1. FindFirstChild in hot loops:**
```lua
-- BAD: Searches children every iteration
for i = 1, 1000 do
    local part = workspace:FindFirstChild("Part" .. i)
end

-- GOOD: Cache references outside the loop
local parts = {}
for i = 1, 1000 do
    parts[i] = workspace:FindFirstChild("Part" .. i)
end
-- Then iterate over cached parts
```

**2. FindFirstChild when the object is guaranteed to exist:**
```lua
-- SLOWER: FindFirstChild does a linear search
local health = character:FindFirstChild("Humanoid")

-- FASTER: Direct indexing when you know it exists
local health = character.Humanoid
```

**3. Excessive :GetChildren() / :GetDescendants():**
```lua
-- BAD: Rebuilds table every frame
RunService.Heartbeat:Connect(function()
    for _, child in workspace:GetChildren() do
        -- process
    end
end)

-- GOOD: Cache and maintain via events
local children = workspace:GetChildren()
workspace.ChildAdded:Connect(function(child)
    table.insert(children, child)
end)
workspace.ChildRemoved:Connect(function(child)
    table.remove(children, table.find(children, child))
end)
```

**4. Using deprecated wait():**
```lua
-- BAD: Throttled, minimum ~0.03s, unpredictable timing
wait(1)

-- GOOD: Precise, no throttling, resumes on next Heartbeat
task.wait(1)
```

**5. WaitForChild on the server:**
```lua
-- BAD: Unnecessary on server (objects are already there)
local folder = game.ServerStorage:WaitForChild("Items")

-- GOOD: Direct indexing on server
local folder = game.ServerStorage.Items
```
Only use `WaitForChild` on the client (LocalScripts), especially with StreamingEnabled.

**6. Individual CFrame updates for many parts:**
```lua
-- BAD: Updating 100 parts individually
for _, part in parts do
    part.CFrame = newCFrame
end

-- GOOD: Bulk update
workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
```

**7. Too many Heartbeat connections:**
```lua
-- BAD: One script per streetlight
-- (50 streetlights = 50 Heartbeat connections)

-- GOOD: Single controller script
RunService.Heartbeat:Connect(function(dt)
    for _, light in streetlights do
        updateLight(light, dt)
    end
end)
```

### Task Scheduling

| Function | Behavior | Use When |
|---|---|---|
| `task.spawn(fn)` | Runs immediately in current execution phase | Need instant parallel thread without blocking |
| `task.defer(fn)` | Runs at end of current resumption cycle | Want spawn-like behavior but not immediate; avoids re-entrancy issues |
| `task.delay(n, fn)` | Runs on next Heartbeat after `n` seconds | Need precise timed execution without throttling |
| `task.wait(n)` | Yields until `n` seconds pass, resumes on next Heartbeat | Pausing a thread; replaces deprecated `wait()` |
| `task.cancel(thread)` | Cancels a scheduled thread | Need to abort a pending spawn/delay/defer |
| `task.desynchronize()` | Switches to parallel execution (yields until next parallel phase) | Entering Parallel Luau within an Actor |
| `task.synchronize()` | Switches back to serial execution (yields until next serial phase) | Exiting parallel execution to modify instances |

**Key notes:**
- `task.wait()` with no argument defaults to 0 (resumes next Heartbeat, effectively 1 frame).
- `task.delay(0, fn)` executes on the very next Heartbeat.
- All `task.*` functions return the thread object, enabling cancellation.
- `task.spawn` and `task.defer` preserve the calling script's execution phase (serial or parallel).

### Avoiding Memory Leaks

**Connection cleanup pattern for player-scoped code:**
```lua
local function onPlayerAdded(player)
    local connections = {}

    table.insert(connections, player.CharacterAdded:Connect(function(character)
        -- per-character logic
    end))

    -- Clean up on removal
    player.AncestryChanged:Connect(function()
        for _, conn in connections do
            conn:Disconnect()
        end
        table.clear(connections)
    end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
```

**Maid/Janitor pattern (conceptual):**
```lua
-- Create a cleanup list
local cleanupList = {}

-- Add connections, instances, functions to cleanup
table.insert(cleanupList, event:Connect(handler))
table.insert(cleanupList, Instance.new("Part"))

-- On cleanup
for _, item in cleanupList do
    if typeof(item) == "RBXScriptConnection" then
        item:Disconnect()
    elseif typeof(item) == "Instance" then
        item:Destroy()
    elseif type(item) == "function" then
        item()
    end
end
```

### Parallel Luau for Heavy Computation

**Architecture:**
- Scripts must be placed under **Actor** instances to use Parallel Luau.
- Each Actor is a unit of execution isolation.
- Scripts within the same Actor execute sequentially; true parallelism requires separate Actors.
- Client is limited to **3 parallel threads** (technical limitation). Servers scale with player count.

**Usage pattern:**
```lua
-- Inside a Script under an Actor
local RunService = game:GetService("RunService")

RunService.Heartbeat:ConnectParallel(function()
    -- This runs in parallel (desynchronized)
    -- Only thread-safe APIs allowed here
    local result = heavyComputation()

    task.synchronize()
    -- Now back in serial phase; can modify instances
    workspace.Part.Position = result
end)
```

**Thread safety levels for APIs:**
| Level | Read | Write | Call |
|---|---|---|---|
| Unsafe | No | No | No |
| Read Parallel | Yes | No | No |
| Local Safe | Yes (any Actor) | Within same Actor | Within same Actor |
| Safe | Yes | Yes | Yes |

**Limitations:**
- Cannot call `require()` in a desynchronized phase.
- Cannot modify instances in parallel (must synchronize first).
- Long computations still block the thread they run on.
- Default API safety level is **Unsafe** unless documented otherwise.

**Best use cases:**
- NPC AI pathfinding calculations
- Procedural generation math
- Large data processing (sorting, filtering)
- Raycasting batches
- Physics pre-calculations

**Performance tip:** Use more Actors than available cores for better load balancing. The engine distributes work even when Actors exceed core count.

### Native Code Generation

Enable with `--!native` at script top or `@native` on individual functions:

```lua
--!native

-- This entire script compiles to native machine code
@native
local function heavyMath(v: Vector3): Vector3
    return v * 2 + Vector3.new(1, 2, 3)
end
```

**When it helps:**
- Heavy numerical computation
- Mathematical operations on tables
- Buffer type manipulations
- Functions called repeatedly per-frame

**When it does NOT help:**
- UI code
- Code that primarily calls Lua functions or external C functions
- Top-level scope (runs once)

**Limits:**
- 64K instructions per block
- 32K internal blocks per function
- 1 million instructions per script
- Adds startup compilation time and memory overhead

**Type annotations improve native performance**: Declaring `function foo(v: Vector3)` generates specialized vector code; untyped parameters force runtime type checks.

Monitor native code size with `debug.dumpcodesize()` from the Command Bar.

### Script Profiling Tools

1. **Script Profiler** (Developer Console > ScriptProfiler tab):
   - Records CPU time per function across all running scripts
   - Frequency: 1 KHz (default) or 10 KHz (higher precision, more overhead)
   - Session length: 1/5/10 minutes or manual
   - Views: Callgraph (tree by frame task) and Functions (flat list)
   - Exports JSON with microsecond-precision duration data
   - Only records active CPU usage; sleeping/waiting threads are excluded

2. **MicroProfiler** (Ctrl+F6):
   - Frame-by-frame timeline of all engine tasks
   - Custom labels via `debug.profilebegin("label")` / `debug.profileend()`
   - Available for both client and server

3. **debug.profilebegin / debug.profileend**:
   - Creates labeled sections visible in MicroProfiler
   - Yielding automatically ends the current label
   - Minimal overhead when MicroProfiler is not open

---

## 5. Physics Optimization

### Anchored vs Unanchored Parts

| Property | Anchored | Unanchored |
|---|---|---|
| Physics simulation | None (zero cost) | Active (CPU cost per frame) |
| Network ownership | Always server (cannot change) | Assignable to server or client |
| Movement | Must be moved via CFrame/TweenService | Moves via forces, velocity, gravity |
| Use case | Static world geometry, buildings, terrain props | Projectiles, vehicles, ragdolls, physics objects |

**Rule:** Anchor everything that does not need to physically simulate. This is the single most impactful physics optimization.

### Physics Simulation Costs

**Physics stepping modes** (Workspace.PhysicsSteppingMethod):
- **Adaptive** (recommended): Steps at 60 Hz, 120 Hz, or 240 Hz depending on assembly complexity. Most performant.
- **Fixed**: Forces all physics assemblies to step at 240 Hz (4x per frame). Most accurate but most expensive.

**Cost factors:**
- Each unanchored part in a physics assembly adds simulation cost.
- Complex collision shapes (PreciseConvexDecomposition) are far more expensive than Box or Hull.
- Parts touching or overlapping other parts create contact resolution costs.
- Moving parts must be replicated across the network.

### Collision Group Optimization

Roblox supports up to **32 collision groups** via PhysicsService.

**Performance impact:** When two collision groups are set to non-collidable, the engine skips all collision math between them entirely. This is a significant optimization for dense maps.

**Common collision group patterns:**
```lua
local PhysicsService = game:GetService("PhysicsService")

-- Create groups
PhysicsService:RegisterCollisionGroup("Players")
PhysicsService:RegisterCollisionGroup("Projectiles")
PhysicsService:RegisterCollisionGroup("Debris")

-- Disable collision between groups that don't need it
PhysicsService:CollisionGroupSetCollidable("Players", "Projectiles", false)
PhysicsService:CollisionGroupSetCollidable("Debris", "Debris", false)
PhysicsService:CollisionGroupSetCollidable("Debris", "Projectiles", false)
```

**Best practices:**
- Register all collision groups at edit time in Studio (not at runtime).
- Call `UnregisterCollisionGroup` and `RenameCollisionGroup` as infrequently as possible.
- Disable `CanCollide`, `CanTouch`, and `CanQuery` on non-interactive parts.
- `CanTouch` = false saves performance even on anchored parts (skips Touched event checks).
- `CanQuery` = false excludes parts from raycasts and spatial queries.

### CollisionFidelity Settings (Performance Order)

| Setting | Cost | Use Case |
|---|---|---|
| **Box** | Cheapest | Walls, floors, decorative items, non-interactive objects |
| **Hull** | Low | Rounded objects, single convex shapes, tree trunks |
| **Default** | Medium | General gameplay objects needing reasonable collision |
| **PreciseConvexDecomposition** | Expensive | Rarely used. Only for objects requiring exact collision with holes/concavities |

**Rule:** Set all non-collidable MeshParts/Unions to Box CollisionFidelity. Even with CanCollide off, collision data is stored in memory unless fidelity is Box.

### Network Ownership Management

- The server owns all anchored parts (non-negotiable).
- Unanchored parts can be owned by the server or a specific client.
- The **client who owns a part** performs physics simulation for it, reducing server load.
- Auto-assignment: Roblox automatically assigns ownership to the nearest player.

**Manual ownership:**
```lua
-- Give ownership to a specific player
part:SetNetworkOwner(player)

-- Give ownership to the server
part:SetNetworkOwner(nil)

-- Enable auto-assignment
part:SetNetworkOwnershipAuto()
```

**Best practices:**
- Assign ownership of player-driven objects (vehicles, tools) to the controlling player.
- Keep background/environmental physics on the server.
- Avoid frequently switching ownership; each switch causes network load.
- Network ownership API cannot be called on anchored parts or parts welded to anchored parts.

### Constraints vs Scripted Movement

| Approach | Cost | Best For | Drawback |
|---|---|---|---|
| **Physics constraints** (HingeConstraint, AlignPosition, etc.) | Physics engine cost | Doors, joints, springs, physically accurate behavior | Hard to get precise results |
| **TweenService** | Low CPU, automatic interpolation | Smooth UI-like movement on anchored parts | No physics interaction |
| **CFrame lerp (scripted)** | Per-frame CPU cost | Precise control, custom easing | Manual per-frame updates required |
| **Workspace:BulkMoveTo()** | Optimized batch operation | Moving many parts simultaneously | Less flexible per-part control |

**Guidelines:**
- For anchored parts that need smooth movement: Use **TweenService** (cheapest, handles interpolation automatically).
- For physics-interactive objects: Use **constraints** (lets physics engine handle simulation).
- For many objects moving together: Use **BulkMoveTo** instead of individual CFrame sets.
- Avoid tweening parts on the server for visual effects; handle visual movement client-side and reserve the server for gameplay logic.

---

## 6. Mobile Optimization

### Target Frame Rates

| Device Tier | Target FPS | Example Devices |
|---|---|---|
| Low-end (2-3 GB RAM) | 30 FPS stable | Samsung A10, Redmi 9A, older iPhones |
| Mid-range (4-6 GB RAM) | 45-60 FPS | iPhone 11, Samsung A52, Pixel 6a |
| High-end (8+ GB RAM) | 60 FPS (up to 120) | iPhone 14+, Samsung S23+, iPad Pro |

Roblox supports up to **120 FPS** on capable mobile hardware (introduced 2025). However, **design for 30 FPS minimum** as the floor.

### Reduced Particle Counts

- Each ParticleEmitter is 1 draw call.
- Particles are GPU-intensive; a single emitter with high Rate and Lifetime can spawn thousands simultaneously.
- **Mobile guidelines:**
  - Keep **Rate** below 20 per emitter for ambient effects.
  - Keep **Lifetime** as short as possible (0.5-2 seconds).
  - Keep **Size** small; large particles fill more screen pixels.
  - Limit total active particle emitters in view to **10-15** on mobile.
  - Use `ParticleEmitter.Enabled = false` for off-screen emitters.
  - Consider disabling particle effects entirely on quality level 1-3.

### Simplified Shadows/Lighting

- Use **ShadowMap** or **Compatibility** lighting technology for mobile-targeted games.
  - **Future** lighting is too expensive for low-end mobile.
- Disable CastShadow on most small parts.
- Reduce the number of PointLight and SpotLight instances.
- Avoid complex light setups; each dynamic light adds rendering cost.
- Consider time-of-day systems that use a single directional light (sun) rather than many fill lights.

### Texture Optimization for Mobile

- Keep textures at **512x512** or smaller.
- Keep decals under **500x500**.
- Use **SurfaceAppearance** and custom materials instead of Texture/Decal objects.
  - Roblox checks all 6 faces of Parts for Texture objects; SurfaceAppearance avoids this overhead.
- Compress images before upload.
- Use JPEG for opaque textures.

### Touch Input Optimization

- Touch events fire more frequently than mouse events (multi-touch).
- Debounce touch handlers to prevent excessive processing.
- Use larger hit areas for touch targets (minimum 44x44 pixels recommended).
- Avoid relying on hover states (no hover on mobile).
- Test with `UserInputService.TouchEnabled` to detect mobile and adjust UI accordingly.

### Screen Resolution Considerations

- Mobile screens vary from 720p to 1440p+.
- Roblox automatically scales UI, but test at multiple resolutions.
- Use `UIAspectRatioConstraint` and responsive layouts.
- GUI memory scales with screen resolution; complex GUIs with many elements are more expensive on high-DPI devices.
- Lower graphics quality levels on mobile automatically reduce rendering resolution.

### Mobile-Specific Settings Checklist

```
[x] StreamingEnabled = true
[x] PhysicsSteppingMethod = Adaptive
[x] ClientAnimatorThrottling = true
[x] PlayerCharacterDestroyBehavior = Enabled
[x] Lighting.Technology = ShadowMap (or Compatibility)
[x] RenderFidelity = Automatic or Performance on most MeshParts
[x] CollisionFidelity = Box on non-interactive objects
[x] CastShadow = false on small/decorative parts
[x] Terrain voxels < 100 million
[x] Total parts < 75,000
[x] Draw calls < 500
[x] Textures <= 512x512
```

---

## 7. Monitoring & Profiling

### MicroProfiler Usage

**Opening:** Ctrl+F6 (Windows) or Cmd+F6 (Mac)

**Frame time targets:**

| Frame Time | FPS |
|---|---|
| 33.33 ms | 30 FPS |
| 16.67 ms | 60 FPS |
| 8.33 ms | 120 FPS |
| 4.17 ms | 240 FPS |

**Bar colors in the frame time graph:**
| Color | Meaning | Likely Cause |
|---|---|---|
| Orange | Jobs exceed render time | Scripts, physics, animations |
| Blue | Rendering bottleneck | Object density, movement, lighting |
| Red | GPU wait > 2.5ms + render dominance | GPU overload |

**Key thread types:**
- **Main (RBX Main)**: CPU rendering, input, humanoids, physics ownership
- **Worker (RBX Worker)**: Networking, physics, pathfinding
- **Render (GPU)**: Prepare, Perform, Present cycle

**Navigation:**
- Pan: Left-click drag
- Zoom: Scroll wheel
- Pause recording: Ctrl+P
- Search: Ctrl+F (jumps to longest-running instance)
- Right-click a label to zoom to its duration

**Custom profiling labels:**
```lua
debug.profilebegin("EnemyAI_Update")
updateAllEnemies()
debug.profileend()
```

**Data export:** Save to file generates standalone HTML dumps in the Roblox logs directory. Mobile captures default to 30 frames; append `/90` to the URL for larger samples.

**Advanced features (web UI):**
- X-Ray mode: Visualize memory allocations
- Flame graphs: CPU/memory call stack aggregation
- Diff comparison: Compare before/after optimization dumps

### Developer Console Stats

Open with **F9**. Key tabs:

| Tab | What It Shows |
|---|---|
| Log | Real-time log messages and errors |
| Memory | Memory consumption by category (see Section 2) |
| Script Stats | CPU time per script |
| Server Stats | Server heartbeat, data ping, player connections |
| ScriptProfiler | Function-level CPU profiling |

**Key metrics to monitor:**
- **Server heartbeat**: Should be 60 FPS. Values below 60 indicate server performance issues.
- **Server memory**: Use formula `6.25 GiB + (100 MiB x max_players)`. Stay below 50%.
- **Data ping**: Average across all players. Increasing ping suggests server compute strain.
- **Crash rate**: Investigate if above 2-3%.

### Performance Stats Overlays

| Shortcut | Overlay |
|---|---|
| Ctrl+Shift+F1 | Graphics stats |
| Ctrl+Shift+F2 | Render stats (draw calls, triangles) |
| Ctrl+Shift+F3 | Network stats |
| Ctrl+Shift+F4 | Physics stats |
| Ctrl+Shift+F5 | Summary stats |
| Ctrl+Alt+F7 | Performance stats bar (CPU, GPU, memory, network, latency) |
| Shift+F5 | Client frame rate (FPS counter) |
| Shift+F3 | Network debug stats (data ping) |

### Server Stats Monitoring

**Server heartbeat capped at 60 FPS** for all experiences. Monitor via:
- Developer Console > Server Jobs tab > Heartbeat > Steps Per Sec
- Performance Dashboard (Creator Hub): Real-time server frame rate graph
- Frame budget: Each server frame must complete within **16.67 ms**

**Network targets:**
- Incoming data: Under **50 KB/s**
- Outgoing data: Keep minimal by handling visual effects client-side

### Custom Performance Metrics

**FPS monitoring pattern:**
```lua
local RunService = game:GetService("RunService")
local fps = 0
local frameCount = 0
local elapsed = 0

RunService.Heartbeat:Connect(function(dt)
    frameCount += 1
    elapsed += dt
    if elapsed >= 1 then
        fps = frameCount / elapsed
        frameCount = 0
        elapsed = 0
        -- Log or display fps
    end
end)
```

**Memory monitoring pattern:**
```lua
local function getMemoryMB()
    return collectgarbage("count") / 1024
end

-- Periodic check for Lua heap growth (memory leak detection)
local lastMemory = getMemoryMB()
task.spawn(function()
    while true do
        task.wait(60)
        local current = getMemoryMB()
        if current > lastMemory * 1.2 then
            warn(string.format("Lua memory grew 20%%+: %.1f MB -> %.1f MB", lastMemory, current))
        end
        lastMemory = current
    end
end)
```

**Server performance monitoring:**
```lua
local Stats = game:GetService("Stats")
local RunService = game:GetService("RunService")

RunService.Heartbeat:Connect(function(dt)
    -- dt is the time since last heartbeat
    -- If dt > 0.02 (50 FPS), server is lagging
    if dt > 0.02 then
        warn("Server frame took " .. string.format("%.1f", dt * 1000) .. "ms")
    end
end)
```

**Performance dashboard (Creator Hub):**
- Real-time graphs for: concurrent users, session time, server frame rate, server memory usage, client frame rate, crash rates
- Views: by minute, hour, and day
- Split into server and client metrics
- Use "Compute Efficiency" dashboard for hourly/daily compute performance trends

### Performance Testing Protocol

1. Set Graphics Mode to **Manual** (avoid automatic variance)
2. Set Quality to **10** for stress testing
3. Enable Performance Stats (Ctrl+Alt+F7)
4. Test with background apps running (reflects real user conditions)
5. Use the same server/map for consistent comparisons
6. Save MicroProfiler dumps for before/after comparison
7. Test on 2017-2018 era devices with 2-4 GB RAM for mobile baseline
8. Enable "Print Join Size Breakdown" in Studio Settings > Network tab for analyzing instance sizes on join

### Quick Reference: Performance Budgets Summary

| Metric | Mobile Target | PC Target |
|---|---|---|
| Frame rate | 30 FPS minimum | 60 FPS minimum |
| Frame time | < 33 ms | < 16.67 ms |
| Draw calls | < 500 | < 800 |
| Total parts | < 75,000 | < 150,000 |
| Texture size | 512x512 max | 1024x1024 max |
| Terrain voxels | < 100 million | < 100 million |
| Active particle emitters in view | 10-15 | 30-50 |
| Server heartbeat | 60 FPS | 60 FPS |
| Server frame time | < 16.67 ms | < 16.67 ms |
| Network incoming | < 50 KB/s | < 50 KB/s |
| Memory (client) | 400-600 MB | 900-1,200 MB |
| Crash rate | < 2-3% | < 2-3% |

---

## Workspace Settings Checklist for Optimized Experiences

```lua
-- These should be set in Studio properties, not via script
-- Listed here for reference

Workspace.StreamingEnabled = true
Workspace.PhysicsSteppingMethod = Enum.PhysicsSteppingMethod.Adaptive
Workspace.ClientAnimatorThrottling = true
Workspace.PlayerCharacterDestroyBehavior = Enum.PlayerCharacterDestroyBehavior.Enabled
Workspace.StreamingMinRadius = 64        -- default, increase cautiously
Workspace.StreamingTargetRadius = 1024   -- default, adjust per game size
Workspace.StreamOutBehavior = Enum.StreamOutBehavior.LowMemory

Lighting.Technology = Enum.Technology.ShadowMap  -- or Future for PC-only
Lighting.GlobalShadows = true
```

---

*This guide was compiled from official Roblox documentation, Roblox Creator Hub, DevForum community resources, and engine API references. Numbers and limits are current as of early 2026 but may change with engine updates. Always verify critical limits against the latest Roblox documentation.*

## Sources

- [Roblox Modeling Specifications](https://create.roblox.com/docs/art/modeling/specifications)
- [Memory Consumption Documentation](https://create.roblox.com/docs/projects/performance-optimization/memory)
- [Parallel Luau Documentation](https://create.roblox.com/docs/scripting/multithreading)
- [MicroProfiler Documentation](https://create.roblox.com/docs/performance-optimization/microprofiler)
- [MicroProfiler Walkthrough](https://create.roblox.com/docs/performance-optimization/microprofiler/use-microprofiler)
- [Script Profiler Documentation](https://create.roblox.com/docs/studio/optimization/scriptprofiler)
- [Instance Streaming Documentation](https://create.roblox.com/docs/workspace/streaming)
- [Native Code Generation Documentation](https://create.roblox.com/docs/luau/native-code-gen)
- [Task Library Reference](https://create.roblox.com/docs/reference/engine/libraries/task)
- [PhysicsService Reference](https://create.roblox.com/docs/reference/engine/classes/PhysicsService)
- [Collisions Documentation](https://create.roblox.com/docs/workspace/collisions)
- [Performance Analytics Dashboard](https://create.roblox.com/docs/production/analytics/performance)
- [Hitchhiker's Guide to Optimization (DevForum)](https://devforum.roblox.com/t/the-hitchhikers-guide-to-optimization-optimize-your-game-using-just-one-post-instead-of-many/3358345)
- [Optimization for Roblox Environments (DevForum)](https://devforum.roblox.com/t/optimization-for-roblox-environments/3844846)
- [Roblox Optimization Guide - Memory, Draw Calls, Network (DevForum)](https://devforum.roblox.com/t/tutorial-roblox-optimization-guide-memory-draw-calls-and-network-tips/3881861)
- [MeshPart Usage, Performance & Optimizations (DevForum)](https://devforum.roblox.com/t/meshpart-usage-performance-optimizations/1319217)
- [Garbage Collection and Memory Leaks (DevForum)](https://devforum.roblox.com/t/garbage-collection-and-memory-leaks-in-roblox-what-you-should-know/374954)
- [CSG Performance Guide (DevForum)](https://devforum.roblox.com/t/quick-guide-into-csg-increasing-performance-of-unions-meshes/627677)
- [Occlusion Culling Announcement (DevForum)](https://devforum.roblox.com/t/occlusion-culling-now-live-in-roblox-client/3300953)
- [Improving Game Performance - Benchmarking (DevForum)](https://devforum.roblox.com/t/improving-game-performance-benchmarking-microprofiler-developer-stats-and-developer-console/1002074)
- [Why Meshes Are Superior to Unions (DevForum)](https://devforum.roblox.com/t/why-meshes-are-superior-to-unions-and-how-to-easily-convert-them/625585)
- [Roblox Creator Docs - Memory Usage (GitHub)](https://github.com/Roblox/creator-docs/blob/main/content/en-us/studio/optimization/memory-usage.md)
- [Roblox Creator Docs - Performance Identification (GitHub)](https://github.com/Roblox/creator-docs/blob/main/content/en-us/performance-optimization/identify.md)
- [Event Memory Leaks Discussion (DevForum)](https://devforum.roblox.com/t/connecting-events-without-disconnecting-them-is-probably-the-most-common-memory-leak-nobody-talks-about/4525277)
- [Connection Memory Leaks PSA (DevForum)](https://devforum.roblox.com/t/psa-connections-can-memory-leak-instances/90082)
- [Luau Performance (luau.org)](https://luau.org/performance/)
