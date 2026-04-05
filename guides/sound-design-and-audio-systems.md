# Sound Design & Audio Systems in Roblox

A comprehensive reference guide for AI agents building Roblox games. Covers the full Roblox audio API surface, design principles, implementation patterns, and practical code examples.

---

## Table of Contents

1. [Roblox Audio System](#1-roblox-audio-system)
2. [Sound Categories & Mixing](#2-sound-categories--mixing)
3. [Dynamic Audio Systems](#3-dynamic-audio-systems)
4. [Audio Design Principles](#4-audio-design-principles)
5. [Implementation Patterns](#5-implementation-patterns)
6. [Roblox Audio Specifics](#6-roblox-audio-specifics)

---

## 1. Roblox Audio System

Roblox provides two parallel audio systems: the **legacy Sound system** and the **new Audio API** (AudioPlayer/AudioEmitter/Wire-based). Both are production-ready. The legacy system is simpler and widely documented; the new API offers more granular routing and effects. This guide covers both.

### 1.1 Sound Instance (Legacy System)

The `Sound` class is the core audio playback object. It emits audio and can be positioned in 3D space when parented to a `BasePart` or `Attachment`, or played globally when parented elsewhere (e.g., `SoundService`, `PlayerGui`).

#### Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `SoundId` | ContentId | `""` | Reference to the audio asset (e.g., `"rbxassetid://123456789"`) |
| `Volume` | float | 0.5 | Loudness, range 0--10 |
| `PlaybackSpeed` | float | 1.0 | Speed multiplier; affects pitch and tempo |
| `Looped` | boolean | false | Whether the sound repeats after finishing |
| `Playing` | boolean | false | Toggle playback; replicates across server/client |
| `IsPlaying` | boolean (read-only) | -- | True when actively playing |
| `IsPaused` | boolean (read-only) | -- | True when paused or stopped |
| `IsLoaded` | boolean (read-only) | -- | True when the audio asset has loaded from Roblox servers |
| `TimePosition` | double | 0.0 | Current playback position in seconds; writable for seeking |
| `TimeLength` | double (read-only) | -- | Total duration in seconds |
| `PlaybackLoudness` | double (read-only) | -- | Current amplitude (0--1000); useful for visualizers |
| `SoundGroup` | SoundGroup | nil | Associates this sound with a mixing group |
| `PlayOnRemove` | boolean | false | Plays when the sound or its ancestor is destroyed |
| `PlaybackRegionsEnabled` | boolean | false | Enables region-based playback control |
| `PlaybackRegion` | NumberRange | -- | Start/stop time range within TimeLength |
| `LoopRegion` | NumberRange | -- | Loop start/end points within TimeLength |
| `AcousticSimulationEnabled` | boolean | false | Enables acoustic simulation (occlusion, diffraction) |

#### 3D Sound Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `RollOffMode` | Enum.RollOffMode | Inverse | Controls volume attenuation curve |
| `RollOffMinDistance` | float | 10 | Distance (studs) before attenuation begins |
| `RollOffMaxDistance` | float | 10000 | Maximum audible distance (studs) |

> **Deprecated:** `EmitterSize` and `MaxDistance` are superseded by `RollOffMinDistance` and `RollOffMaxDistance`.

#### Methods

```lua
Sound:Play()    -- Start from TimePosition (or 0 if stopped)
Sound:Stop()    -- Stop and reset TimePosition to 0
Sound:Pause()   -- Pause without resetting position
Sound:Resume()  -- Continue from paused position
```

#### Events

| Event | Parameters | Fires When |
|---|---|---|
| `Played` | soundId | `Play()` is called |
| `Stopped` | soundId | `Stop()` is called |
| `Paused` | soundId | `Pause()` is called |
| `Resumed` | soundId | `Resume()` is called |
| `DidLoop` | soundId, numOfTimesLooped | Sound loops |
| `Loaded` | soundId | Audio asset finishes loading |
| `Ended` | soundId | Playback completes (non-looped only) |

#### 3D Sound Behavior

When a `Sound` is parented to a `BasePart` or `Attachment` that is a descendant of `Workspace`, it becomes a **3D positional sound**. Its perceived volume depends on the distance between the client's listener (by default the `Camera` position) and the sound's parent.

```lua
-- Example: 3D ambient campfire sound
local campfireSound = Instance.new("Sound")
campfireSound.SoundId = "rbxassetid://CAMPFIRE_ASSET_ID"
campfireSound.Volume = 0.6
campfireSound.Looped = true
campfireSound.RollOffMode = Enum.RollOffMode.InverseTapered
campfireSound.RollOffMinDistance = 10   -- full volume within 10 studs
campfireSound.RollOffMaxDistance = 100  -- inaudible beyond 100 studs
campfireSound.Parent = workspace.Campfire  -- parent to a BasePart
campfireSound:Play()
```

### 1.2 RollOffMode Enum

Controls how volume attenuates with distance from the sound source.

| Mode | Value | Behavior |
|---|---|---|
| `Inverse` | 0 | Realistic falloff: `RollOffMinDistance / distance`. Mimics real-world sound. Never fully reaches zero. |
| `Linear` | 1 | Proportional: `(MaxDist - distance) / (MaxDist - MinDist)`. Volume reaches zero at `RollOffMaxDistance`. |
| `LinearSquare` | 2 | Squares the Linear formula for steeper attenuation curves. |
| `InverseTapered` | 3 | Hybrid: uses `Inverse` near MinDistance and `LinearSquare` near MaxDistance. Takes the lesser of both values. Best of both worlds. |

**Recommendations:**
- Use `InverseTapered` for most 3D sounds -- it sounds natural up close and guarantees silence at max distance.
- Use `Linear` when you need predictable, designer-controlled falloff (e.g., zone-based ambient triggers).
- Use `Inverse` only when realism is paramount and you accept that sounds never fully reach zero volume.

### 1.3 SoundGroup for Mixing

`SoundGroup` acts as an audio mixer bus. It controls `Volume` and applies `SoundEffect` instances to all assigned sounds simultaneously.

#### Key Characteristics

- **Volume Multiplier:** SoundGroup volume multiplies with the individual Sound volume. A Sound at 0.5 in a SoundGroup at 0.5 yields an effective volume of 0.25.
- **Assignment:** Sounds are assigned via the `Sound.SoundGroup` property, **not** by parenting. A Sound can belong to only one group at a time.
- **Effects:** `SoundEffect` children of a SoundGroup apply to all Sounds in that group.
- **Nesting:** SoundGroups can be nested hierarchically. Audio signals flow from child groups to parent groups, enabling mix-tree architectures.

#### Recommended Mix Hierarchy

```
SoundService
  +-- MasterGroup (SoundGroup, Volume = 1.0)
      +-- MusicGroup (SoundGroup, Volume = 0.4)
      +-- SFXGroup (SoundGroup, Volume = 0.7)
      +-- AmbientGroup (SoundGroup, Volume = 0.5)
      +-- UIGroup (SoundGroup, Volume = 0.6)
      +-- VoiceGroup (SoundGroup, Volume = 0.8)
```

#### Audio Ducking with CompressorSoundEffect

You can use a `CompressorSoundEffect` with a `SideChain` to duck lower-priority sounds when important audio plays:

```lua
-- Attach a CompressorSoundEffect to the AmbientGroup
local compressor = Instance.new("CompressorSoundEffect")
compressor.Threshold = -20   -- dB level that triggers ducking (-80 to 0)
compressor.Attack = 0.01     -- seconds to ramp down (0.001 to 1)
compressor.Release = 0.1     -- seconds to ramp back up (0.001 to 1)
compressor.Ratio = 10        -- compression ratio (1 to 50)
compressor.SideChain = SoundService.MasterGroup.SFXGroup  -- high priority group
compressor.Parent = SoundService.MasterGroup.AmbientGroup
```

When a sound in `SFXGroup` exceeds the threshold, the `AmbientGroup` ducks automatically.

### 1.4 SoundService Configuration

`SoundService` is the singleton service that governs global audio behavior.

#### Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `AmbientReverb` | Enum.ReverbType | NoReverb | Global reverb preset applied to all sounds (e.g., Cave, Hangar, Room, Bathroom) |
| `DistanceFactor` | float | 3.33 | Studs-to-meters ratio for Doppler calculations |
| `DopplerScale` | float | 1.0 | Intensity of Doppler pitch shift. 0 disables; >1 exaggerates |
| `RolloffScale` | float | 1.0 | Global multiplier for volume attenuation speed beyond MinDistance |
| `RespectFilteringEnabled` | boolean | true | Controls whether client Sound playback replicates to others |
| `VolumetricAudio` | boolean | false | Sounds parented to Parts emit throughout the part's interior volume |
| `AcousticSimulationEnabled` | boolean | false | Global toggle for occlusion, diffraction, and reverberation |

#### Methods

```lua
-- Set the listener to the camera (default)
SoundService:SetListener(Enum.ListenerType.Camera)

-- Set the listener to a specific CFrame
SoundService:SetListener(Enum.ListenerType.CFrame, CFrame.new(0, 10, 0))

-- Set the listener to a part's position
SoundService:SetListener(Enum.ListenerType.ObjectPosition, workspace.ListenerPart)

-- Set the listener to a part's full CFrame (position + orientation)
SoundService:SetListener(Enum.ListenerType.ObjectCFrame, workspace.ListenerPart)

-- Get current listener
local listenerType, listener = SoundService:GetListener()

-- Play a sound locally (only on this client, does not replicate)
SoundService:PlayLocalSound(soundInstance)

-- Get time since audio engine started (for scheduling)
local mixerTime = SoundService:GetMixerTime()
```

### 1.5 Audio Streaming and Preloading (ContentProvider)

Audio assets stream from Roblox servers on demand. For latency-sensitive sounds (e.g., UI clicks, weapon SFX), preload them before use.

#### ContentProvider:PreloadAsync

```lua
local ContentProvider = game:GetService("ContentProvider")

-- Preload specific sound instances
local soundsToPreload = {
    workspace.Weapons.GunShot,
    workspace.Weapons.Reload,
    game.ReplicatedStorage.UIClickSound,
}

ContentProvider:PreloadAsync(soundsToPreload, function(assetId, status)
    if status == Enum.AssetFetchStatus.Failure then
        warn("Failed to preload:", assetId)
    end
end)
```

#### Checking Load Status

```lua
local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://123456789"

if not sound.IsLoaded then
    sound.Loaded:Wait()  -- yields until the asset loads
end

sound:Play()
```

#### Best Practices

- Preload critical sounds (weapon SFX, UI feedback, footsteps) during a loading screen.
- Do **not** preload ambient music or background tracks -- let them stream; their latency tolerance is high.
- Use the callback parameter of `PreloadAsync` to track progress and handle failures.
- Group preload calls by priority: essential gameplay sounds first, then cosmetic sounds.

### 1.6 New Audio API (AudioPlayer, AudioEmitter, Wire)

The new Audio API (exited beta September 2024) provides a modular, node-graph-based architecture for audio routing.

#### Core Components

| Class | Purpose |
|---|---|
| `AudioPlayer` | Plays audio files from asset IDs |
| `AudioEmitter` | Outputs sound into 3D space (spatial audio) |
| `AudioListener` | Captures audio from emitters (placed on Camera or parts) |
| `AudioDeviceOutput` | Routes audio to the player's speakers |
| `AudioDeviceInput` | Captures microphone input (voice chat) |
| `Wire` | Connects a source instance to a target instance |
| `AudioFader` | Volume control node |
| `AudioAnalyzer` | Analyzes volume and frequency content |

#### Wiring Architecture

Audio flows through Wire connections from source to target:

```
AudioPlayer --> AudioEmitter --> AudioListener --> AudioDeviceOutput
                  (3D space)      (on Camera)       (to speakers)
```

For non-spatial (global) audio:

```
AudioPlayer --> AudioDeviceOutput
                 (to speakers)
```

With effects in the chain:

```
AudioPlayer --> AudioReverb --> AudioEmitter --> AudioListener --> AudioDeviceOutput
```

#### Basic Setup Example

```lua
-- Set up a listener on the camera (do this once per client)
local camera = workspace.CurrentCamera
local listener = Instance.new("AudioListener")
listener.Parent = camera

local audioOut = Instance.new("AudioDeviceOutput")
audioOut.Parent = listener

local listenerWire = Instance.new("Wire")
listenerWire.SourceInstance = listener
listenerWire.TargetInstance = audioOut
listenerWire.Parent = listener

-- Create a 3D sound emitter on a part
local emitter = Instance.new("AudioEmitter")
emitter.Parent = workspace.SomePart

local player = Instance.new("AudioPlayer")
player.Asset = "rbxassetid://123456789"
player.Looping = true
player.Parent = emitter

local emitterWire = Instance.new("Wire")
emitterWire.SourceInstance = player
emitterWire.TargetInstance = emitter
emitterWire.Parent = player

player:Play()
```

#### Valid Wire Connections

- `AudioPlayer` --> `AudioEmitter` (3D spatial playback)
- `AudioPlayer` --> `AudioDeviceOutput` (global/non-spatial playback)
- `AudioListener` --> `AudioDeviceOutput` (route listener to speakers)
- `AudioDeviceInput` --> `AudioEmitter` (voice chat spatial output)
- Any audio effect --> any audio effect (chain effects)
- `AudioPlayer` --> Audio effect --> `AudioEmitter` (effect chain to 3D)

#### AudioInteractionGroups

Both `AudioEmitter` and `AudioListener` have an `AudioInteractionGroups` property that controls which emitters a listener can hear. This enables selective audio routing (e.g., team-specific voice channels).

---

## 2. Sound Categories & Mixing

### 2.1 Ambient / Environmental Sounds

Environmental audio creates a sense of place and atmosphere. These are typically the lowest-priority sounds in the mix.

**Examples:** Wind, rain, ocean waves, forest birds, city traffic, cave drips, HVAC hum, distant thunder.

**Design Guidelines:**
- **Volume:** 0.15--0.35 (subtle, never dominant)
- **Looped:** Always `true`
- **3D Positioning:** Parent to parts in the environment for spatial immersion
- **RollOffMode:** `InverseTapered` or `Linear` for predictable zone boundaries
- **Layering:** Combine a continuous "tonal bed" (low-frequency base layer like wind or hum) with dynamic foreground sounds (occasional bird calls, rustling). The tonal bed provides spatial depth without conscious awareness; foreground elements add life.

**Implementation Pattern:**
```lua
-- Layered forest ambience: base wind + random bird calls
local windLoop = Instance.new("Sound")
windLoop.SoundId = "rbxassetid://WIND_ASSET_ID"
windLoop.Volume = 0.2
windLoop.Looped = true
windLoop.RollOffMode = Enum.RollOffMode.Linear
windLoop.RollOffMinDistance = 20
windLoop.RollOffMaxDistance = 80
windLoop.Parent = workspace.ForestZonePart
windLoop:Play()

-- Random bird calls on a timer
local birdSounds = {"rbxassetid://BIRD1", "rbxassetid://BIRD2", "rbxassetid://BIRD3"}
task.spawn(function()
    while true do
        task.wait(math.random(5, 15))
        local bird = Instance.new("Sound")
        bird.SoundId = birdSounds[math.random(#birdSounds)]
        bird.Volume = math.random(15, 30) / 100
        bird.Parent = workspace.ForestZonePart
        bird:Play()
        bird.Ended:Once(function()
            bird:Destroy()
        end)
    end
end)
```

**Procedural vs. Static:** Avoid long looping tracks that players will recognize. Instead, use multiple short clips (e.g., 27 different bird calls) triggered randomly to prevent predictable patterns.

### 2.2 Music (Background Tracks, Dynamic Music)

Music sets emotional tone and pacing. It must never compete with gameplay-critical audio.

**Design Guidelines:**
- **Volume:** 0.2--0.4 (background presence, not foreground)
- **Looped:** Typically `true` for background tracks
- **3D Positioning:** Usually **not** positional -- parent to `SoundService` or `PlayerGui` for global playback
- **Crossfading:** Always crossfade between tracks (1--3 second fade duration)

**Implementation:**
```lua
-- Global background music (non-positional)
local music = Instance.new("Sound")
music.SoundId = "rbxassetid://MUSIC_ASSET_ID"
music.Volume = 0.3
music.Looped = true
music.Parent = game:GetService("SoundService")
music:Play()
```

### 2.3 SFX (Sound Effects)

Short, impactful sounds that provide immediate gameplay feedback. These are mid-to-high priority in the mix.

**Sub-categories:**
- **Footsteps:** Volume 0.3--0.5, triggered by movement, material-dependent
- **Impacts:** Volume 0.5--0.8, weapon hits, collisions, explosions
- **Abilities:** Volume 0.4--0.7, spell casts, power-ups, special moves
- **Notifications:** Volume 0.4--0.6, achievement, level-up, item pickup

**Design Guidelines:**
- **Volume:** 0.3--0.8 depending on importance
- **Looped:** Almost always `false`
- **3D Positioning:** Positional for world SFX (explosions, footsteps); global for UI SFX
- **Preloading:** Always preload combat and interaction SFX via `ContentProvider:PreloadAsync`

### 2.4 Voice / Narration

Dialogue and narration demand the highest clarity. All other audio should duck when voice plays.

**Design Guidelines:**
- **Volume:** 0.7--1.0 (highest priority)
- **Looped:** `false`
- **Ducking:** Use `CompressorSoundEffect` with `SideChain` on music and ambient groups
- **3D Positioning:** Positional for NPC dialogue (parent to NPC head); global for narrator

### 2.5 Recommended Volume Mixing Table

| Category | SoundGroup Volume | Individual Sound Volume | Priority |
|---|---|---|---|
| Voice/Narration | 0.8--1.0 | 0.7--1.0 | Highest |
| UI Feedback | 0.6--0.7 | 0.4--0.7 | High |
| Combat SFX | 0.7--0.8 | 0.5--0.8 | High |
| Footsteps | 0.5--0.6 | 0.3--0.5 | Medium |
| Music | 0.3--0.4 | 0.3--0.5 | Low |
| Ambient | 0.3--0.5 | 0.15--0.35 | Lowest |

> These are starting points. Playtest and adjust. The key principle: higher-priority sounds should be clearly audible above lower-priority layers without being jarring.

---

## 3. Dynamic Audio Systems

### 3.1 Adaptive Music That Changes with Game State

Adaptive music responds to gameplay context -- exploration, combat, victory, danger -- creating emotional continuity.

#### State Machine Approach

```lua
-- MusicManager (ModuleScript in ReplicatedStorage)
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local MusicManager = {}
MusicManager._currentTrack = nil
MusicManager._currentState = nil
MusicManager._fadeDuration = 1.5

-- Define music tracks per game state
MusicManager._tracks = {
    Explore = "rbxassetid://EXPLORE_MUSIC_ID",
    Combat  = "rbxassetid://COMBAT_MUSIC_ID",
    Boss    = "rbxassetid://BOSS_MUSIC_ID",
    Victory = "rbxassetid://VICTORY_MUSIC_ID",
    Menu    = "rbxassetid://MENU_MUSIC_ID",
}

function MusicManager:SetState(newState: string)
    if newState == self._currentState then return end
    self._currentState = newState

    local newSoundId = self._tracks[newState]
    if not newSoundId then
        warn("MusicManager: Unknown state:", newState)
        return
    end

    -- Fade out current track
    if self._currentTrack then
        local oldTrack = self._currentTrack
        local fadeOut = TweenService:Create(
            oldTrack,
            TweenInfo.new(self._fadeDuration, Enum.EasingStyle.Linear),
            { Volume = 0 }
        )
        fadeOut:Play()
        fadeOut.Completed:Once(function()
            oldTrack:Stop()
            oldTrack:Destroy()
        end)
    end

    -- Create and fade in new track
    local newTrack = Instance.new("Sound")
    newTrack.SoundId = newSoundId
    newTrack.Volume = 0
    newTrack.Looped = true
    newTrack.SoundGroup = SoundService:FindFirstChild("MusicGroup")
    newTrack.Parent = SoundService
    newTrack:Play()

    local fadeIn = TweenService:Create(
        newTrack,
        TweenInfo.new(self._fadeDuration, Enum.EasingStyle.Linear),
        { Volume = 0.35 }
    )
    fadeIn:Play()

    self._currentTrack = newTrack
end

function MusicManager:GetState(): string
    return self._currentState
end

return MusicManager
```

**Usage:**
```lua
local MusicManager = require(game.ReplicatedStorage.MusicManager)

-- On game start
MusicManager:SetState("Explore")

-- When combat begins
MusicManager:SetState("Combat")

-- When boss is defeated
MusicManager:SetState("Victory")
```

### 3.2 Layered Music Systems (Stems)

Instead of crossfading between entirely different tracks, play multiple stems (drums, melody, bass, strings) simultaneously and fade individual layers in/out based on game intensity.

```lua
local TweenService = game:GetService("TweenService")

local LayeredMusic = {}
LayeredMusic._stems = {}  -- { stemName = Sound }
LayeredMusic._baseVolumes = {}

function LayeredMusic:Init(stemConfig: { [string]: { id: string, volume: number } })
    for name, config in pairs(stemConfig) do
        local sound = Instance.new("Sound")
        sound.SoundId = config.id
        sound.Volume = 0  -- start silent
        sound.Looped = true
        sound.Parent = game:GetService("SoundService")
        sound:Play()

        self._stems[name] = sound
        self._baseVolumes[name] = config.volume
    end
end

function LayeredMusic:SetLayer(stemName: string, active: boolean, fadeDuration: number?)
    local sound = self._stems[stemName]
    if not sound then return end

    local targetVolume = active and self._baseVolumes[stemName] or 0
    local duration = fadeDuration or 1.0

    TweenService:Create(
        sound,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { Volume = targetVolume }
    ):Play()
end

function LayeredMusic:SetIntensity(level: number)  -- 0.0 to 1.0
    -- Gradually add layers based on intensity
    self:SetLayer("Bass", level > 0.0)
    self:SetLayer("Drums", level > 0.25)
    self:SetLayer("Melody", level > 0.5)
    self:SetLayer("Strings", level > 0.75)
end

function LayeredMusic:Cleanup()
    for _, sound in pairs(self._stems) do
        sound:Stop()
        sound:Destroy()
    end
    table.clear(self._stems)
    table.clear(self._baseVolumes)
end

return LayeredMusic
```

**Usage:**
```lua
local LayeredMusic = require(game.ReplicatedStorage.LayeredMusic)

LayeredMusic:Init({
    Bass    = { id = "rbxassetid://BASS_STEM_ID",    volume = 0.3 },
    Drums   = { id = "rbxassetid://DRUMS_STEM_ID",   volume = 0.35 },
    Melody  = { id = "rbxassetid://MELODY_STEM_ID",  volume = 0.25 },
    Strings = { id = "rbxassetid://STRINGS_STEM_ID", volume = 0.2 },
})

-- Calm exploration: bass only
LayeredMusic:SetIntensity(0.1)

-- Tension rising: bass + drums
LayeredMusic:SetIntensity(0.3)

-- Full combat: all layers
LayeredMusic:SetIntensity(1.0)
```

> **Important:** All stems must be the same length and tempo. Record/export them from the same DAW project to ensure perfect sync. When all start simultaneously with `Looped = true`, they stay aligned.

### 3.3 Footstep System Based on Material

A material-aware footstep system uses `Humanoid.FloorMaterial` or raycasting to detect the surface and play the corresponding sound.

```lua
-- FootstepSystem (LocalScript in StarterCharacterScripts)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Sound IDs organized by material
local FOOTSTEP_SOUNDS = {
    [Enum.Material.Grass]     = {"rbxassetid://GRASS1", "rbxassetid://GRASS2", "rbxassetid://GRASS3"},
    [Enum.Material.Concrete]  = {"rbxassetid://CONCRETE1", "rbxassetid://CONCRETE2"},
    [Enum.Material.Metal]     = {"rbxassetid://METAL1", "rbxassetid://METAL2"},
    [Enum.Material.Wood]      = {"rbxassetid://WOOD1", "rbxassetid://WOOD2"},
    [Enum.Material.Sand]      = {"rbxassetid://SAND1", "rbxassetid://SAND2"},
    [Enum.Material.Slate]     = {"rbxassetid://STONE1", "rbxassetid://STONE2"},
    [Enum.Material.Ice]       = {"rbxassetid://ICE1", "rbxassetid://ICE2"},
    [Enum.Material.Snow]      = {"rbxassetid://SNOW1", "rbxassetid://SNOW2"},
}

-- Default fallback
local DEFAULT_SOUNDS = {"rbxassetid://DEFAULT_STEP1", "rbxassetid://DEFAULT_STEP2"}

local STEP_INTERVAL = 0.35  -- seconds between footsteps while running
local lastStepTime = 0
local lastSoundIndex = 0

local function getFootstepSounds(): { string }
    -- Use raycasting for more reliable material detection
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = { character }

    local result = workspace:Raycast(
        rootPart.Position,
        Vector3.new(0, -5, 0),
        rayParams
    )

    if result then
        -- Check for custom material override via attributes
        local customMaterial = result.Instance:GetAttribute("FootstepMaterial")
        if customMaterial and FOOTSTEP_SOUNDS[Enum.Material[customMaterial]] then
            return FOOTSTEP_SOUNDS[Enum.Material[customMaterial]]
        end

        -- Use detected material
        local sounds = FOOTSTEP_SOUNDS[result.Material]
        if sounds then
            return sounds
        end
    end

    return DEFAULT_SOUNDS
end

local function playFootstep()
    local sounds = getFootstepSounds()

    -- Avoid repeating the same sound consecutively
    local index
    repeat
        index = math.random(1, #sounds)
    until index ~= lastSoundIndex or #sounds == 1
    lastSoundIndex = index

    local sound = Instance.new("Sound")
    sound.SoundId = sounds[index]
    sound.Volume = 0.4
    sound.PlaybackSpeed = 0.9 + math.random() * 0.2  -- slight pitch variation
    sound.RollOffMaxDistance = 50
    sound.Parent = rootPart
    sound:Play()
    sound.Ended:Once(function()
        sound:Destroy()
    end)
end

RunService.Heartbeat:Connect(function()
    if humanoid.MoveDirection.Magnitude > 0
        and humanoid.FloorMaterial ~= Enum.Material.Air
        and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall
    then
        local now = tick()
        -- Scale interval by movement speed
        local speedRatio = humanoid.WalkSpeed / 16  -- 16 is default WalkSpeed
        local interval = STEP_INTERVAL / speedRatio

        if now - lastStepTime >= interval then
            playFootstep()
            lastStepTime = now
        end
    end
end)
```

**Key details:**
- Uses raycasting (more reliable than `Humanoid.FloorMaterial` for custom materials)
- Supports material override via part attributes (`FootstepMaterial`)
- Randomizes sound selection to avoid repetitive patterns
- Slight pitch variation (0.9--1.1x) for natural feel
- Scales step interval by movement speed

### 3.4 Ambient Zone Triggers

Play different ambient soundscapes when the player enters or exits defined zones.

#### Using Touched/TouchEnded (Simple)

```lua
-- AmbientZone (LocalScript in StarterPlayerScripts)
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local FADE_TIME = 2.0

local activeZoneSound = nil

local function enterZone(zonePart: BasePart)
    local soundId = zonePart:GetAttribute("AmbientSoundId")
    local volume = zonePart:GetAttribute("AmbientVolume") or 0.3
    if not soundId then return end

    -- Fade out previous zone sound
    if activeZoneSound then
        local old = activeZoneSound
        TweenService:Create(old, TweenInfo.new(FADE_TIME), { Volume = 0 }):Play()
        task.delay(FADE_TIME, function()
            old:Stop()
            old:Destroy()
        end)
    end

    -- Fade in new zone sound
    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Volume = 0
    sound.Looped = true
    sound.Parent = game:GetService("SoundService")
    sound:Play()

    TweenService:Create(sound, TweenInfo.new(FADE_TIME), { Volume = volume }):Play()
    activeZoneSound = sound
end

-- Connect to zone parts tagged with "AmbientZone" using CollectionService
local CollectionService = game:GetService("CollectionService")

for _, zonePart in CollectionService:GetTagged("AmbientZone") do
    zonePart.Touched:Connect(function(hit)
        local hitPlayer = Players:GetPlayerFromCharacter(hit.Parent)
        if hitPlayer == player then
            enterZone(zonePart)
        end
    end)
end
```

#### Using ZonePlus (Recommended)

For non-box zones, irregular shapes, and more reliable detection, the community module **ZonePlus** (by ForeverHD) uses the Spatial Query API:

```lua
local Zone = require(game.ReplicatedStorage.Zone)
local TweenService = game:GetService("TweenService")

local forestZone = Zone.new(workspace.Zones.ForestZone)

forestZone.playerEntered:Connect(function(player)
    if player == game.Players.LocalPlayer then
        -- Fade in forest ambience
    end
end)

forestZone.playerExited:Connect(function(player)
    if player == game.Players.LocalPlayer then
        -- Fade out forest ambience
    end
end)
```

### 3.5 Combat Audio

Combat audio needs to be punchy, immediate, and clearly communicate what happened.

```lua
-- CombatAudioManager (ModuleScript)
local SoundService = game:GetService("SoundService")

local CombatAudio = {}

-- Pre-defined combat sound pools
CombatAudio.Sounds = {
    HitConfirm   = {"rbxassetid://HIT1", "rbxassetid://HIT2", "rbxassetid://HIT3"},
    CriticalHit  = {"rbxassetid://CRIT1", "rbxassetid://CRIT2"},
    Block        = {"rbxassetid://BLOCK1", "rbxassetid://BLOCK2"},
    Miss         = {"rbxassetid://WHOOSH1", "rbxassetid://WHOOSH2"},
    Death        = {"rbxassetid://DEATH1"},
    AbilityFire  = {"rbxassetid://ABILITY_FIRE1"},
    AbilityIce   = {"rbxassetid://ABILITY_ICE1"},
}

function CombatAudio:Play(category: string, position: Vector3?, volumeOverride: number?)
    local pool = self.Sounds[category]
    if not pool then return end

    local soundId = pool[math.random(#pool)]
    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Volume = volumeOverride or 0.6
    sound.PlaybackSpeed = 0.95 + math.random() * 0.1  -- slight variation

    if position then
        -- 3D positional combat sound
        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.Transparency = 1
        part.Size = Vector3.new(1, 1, 1)
        part.Position = position
        part.Parent = workspace

        sound.RollOffMaxDistance = 80
        sound.Parent = part
        sound:Play()
        sound.Ended:Once(function()
            part:Destroy()
        end)
    else
        -- Global combat sound (e.g., own hit confirms)
        sound.Parent = SoundService
        sound:Play()
        sound.Ended:Once(function()
            sound:Destroy()
        end)
    end
end

return CombatAudio
```

**Usage:**
```lua
local CombatAudio = require(game.ReplicatedStorage.CombatAudioManager)

-- Player lands a hit at enemy position
CombatAudio:Play("HitConfirm", enemyPosition)

-- Critical hit (louder)
CombatAudio:Play("CriticalHit", enemyPosition, 0.8)

-- Player blocks (local, non-positional)
CombatAudio:Play("Block")
```

### 3.6 Achievement / Reward Audio Cues

Achievement sounds should be distinct, satisfying, and slightly louder than the current mix to ensure the player notices.

```lua
-- RewardAudio (ModuleScript)
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local RewardAudio = {}

RewardAudio.Sounds = {
    Achievement    = "rbxassetid://ACHIEVEMENT_JINGLE",
    LevelUp        = "rbxassetid://LEVEL_UP_FANFARE",
    ItemPickup     = "rbxassetid://ITEM_PICKUP",
    CoinCollect    = "rbxassetid://COIN_COLLECT",
    QuestComplete  = "rbxassetid://QUEST_COMPLETE",
    RareItem       = "rbxassetid://RARE_ITEM_CHIME",
}

function RewardAudio:Play(rewardType: string)
    local soundId = self.Sounds[rewardType]
    if not soundId then return end

    -- Duck other audio briefly for emphasis
    local musicGroup = SoundService:FindFirstChild("MusicGroup")
    if musicGroup then
        local originalVolume = musicGroup.Volume
        TweenService:Create(
            musicGroup,
            TweenInfo.new(0.3, Enum.EasingStyle.Linear),
            { Volume = originalVolume * 0.3 }
        ):Play()

        task.delay(2.5, function()
            TweenService:Create(
                musicGroup,
                TweenInfo.new(1.0, Enum.EasingStyle.Linear),
                { Volume = originalVolume }
            ):Play()
        end)
    end

    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Volume = 0.7
    sound.Parent = SoundService
    sound:Play()
    sound.Ended:Once(function()
        sound:Destroy()
    end)
end

return RewardAudio
```

**Design principles for reward audio:**
- Use ascending pitch patterns (conveys positive progression)
- Keep them short (1--3 seconds) except for major milestones
- Layer a subtle chime with a tonal "sting" for maximum impact
- Rare/epic rewards should sound distinctly different from common pickups
- Temporarily duck background music to make the reward stand out

---

## 4. Audio Design Principles

### 4.1 The Role of Silence

Silence is not the absence of design -- it is a deliberate choice. Constant audio fatigues the player and diminishes the impact of sounds that matter.

**When to use silence:**
- **After intense moments:** A boss dies, and for 2--3 seconds, all audio fades out before the victory fanfare. The silence amplifies the emotional payoff.
- **Before reveals:** Silence before a jump scare or a major plot moment creates anticipation and tension.
- **During exploration of empty spaces:** A desolate wasteland with only wind and the player's footsteps communicates loneliness more powerfully than any music track.
- **Menu transitions:** A brief moment of silence between leaving the game world and entering a menu provides a clean cognitive boundary.

**Implementation:** Use `TweenService` to fade all SoundGroups to zero, hold for a beat, then bring in the next audio state.

### 4.2 Audio Hierarchy and Attention

Not all sounds deserve equal volume. Establish a clear hierarchy so players instinctively know what to pay attention to.

**Hierarchy (highest to lowest):**
1. **Warning/danger cues** -- Must cut through everything (low health alarm, incoming attack)
2. **Voice/narration** -- Player needs to understand dialogue
3. **Direct interaction feedback** -- The player's own actions (footsteps, weapon sounds, UI clicks)
4. **Environmental narrative** -- Sounds that tell a story (NPC conversations, distant explosions)
5. **Ambient bed** -- Background atmosphere
6. **Music** -- Emotional foundation, never competes with gameplay information

**Rule of thumb:** If a player must respond to a sound to survive or succeed, it sits at the top. If it is purely atmospheric, it sits at the bottom.

### 4.3 Emotional Impact Through Sound

Audio triggers emotional responses faster than visuals. Leverage this:

| Emotion | Audio Technique |
|---|---|
| Tension | Low drones, dissonant chords, rising pitch, heartbeat rhythm |
| Relief | Major key resolution, ascending chime, soft pad swells |
| Joy | Bright staccato notes, ascending arpeggios, fast tempo |
| Sadness | Slow tempo, minor key, solo instrument (piano, violin), reverb |
| Fear | Sudden stingers, silence broken by sharp sounds, infrasound-like rumbles |
| Power | Deep bass impacts, layered percussion, compression (loud and punchy) |
| Mystery | Sparse notes with long reverb, unusual timbres, detuned instruments |

### 4.4 Sound as Gameplay Feedback

Every significant player action should have an audio response. Sound confirms that the game received the input.

**Critical feedback loops:**
- **Hit confirmation:** A distinct "thwack" or "crunch" on landing a melee hit tells the player it connected, even before the damage number appears
- **Damage taken:** A dull impact + grunt tells the player they were hit, prompting evasion
- **Ability cooldown ready:** A subtle chime when a skill becomes available again
- **Resource collection:** A satisfying "clink" for coins, different pitch/timbre for rare items
- **Error/invalid action:** A low, muted "buzz" or "thud" when trying an invalid action (not enough mana, locked door)
- **Health states:** Audio changes when health is low -- heartbeat, muffled audio, breathing

```lua
-- Low health audio effect example
local function onHealthChanged(newHealth: number)
    local maxHealth = humanoid.MaxHealth
    local healthPercent = newHealth / maxHealth

    if healthPercent <= 0.25 then
        -- Play heartbeat loop, add low-pass EQ to muffle sounds
        heartbeatSound.Volume = 0.6 * (1 - healthPercent / 0.25)
        if not heartbeatSound.IsPlaying then
            heartbeatSound:Play()
        end
    else
        if heartbeatSound.IsPlaying then
            heartbeatSound:Stop()
        end
    end
end

humanoid.HealthChanged:Connect(onHealthChanged)
```

### 4.5 Spatial Audio for Immersion

3D audio is one of the most powerful immersion tools in Roblox. When used correctly, players can locate sound sources without looking at them.

**Best practices:**
- **Parent sounds to the correct part.** A waterfall sound should be parented to the waterfall mesh, not to Workspace root.
- **Set appropriate RollOff distances.** A small campfire: MinDistance 5, MaxDistance 40. A massive waterfall: MinDistance 30, MaxDistance 200.
- **Use VolumetricAudio** for large emitting surfaces. Enable `SoundService.VolumetricAudio` and parent sounds to large parts (e.g., a river) so the sound emits from the entire surface, not a single point.
- **Consider occlusion.** Enable `SoundService.AcousticSimulationEnabled` for sounds to be muffled by walls and obstacles (new Audio API).
- **Doppler effect** for fast-moving objects. Set `SoundService.DopplerScale` > 0 for racing games or projectile sounds to shift pitch as they pass the player.

### 4.6 Audio Pacing (Busy vs. Quiet Moments)

Audio pacing mirrors game pacing. Relentless audio intensity leads to fatigue.

**Pacing curve:**
```
Intensity
  ^
  |     ___          ___
  |    /   \   __   /   \
  |   /     \_/  \_/     \____
  |  /                         \
  | /                           \
  +---------------------------------> Time
  Explore  Fight  Explore  Fight  Rest
```

**Implementation strategy:**
- Track game state (exploration, combat, cutscene, rest)
- Assign audio intensity levels (0.0--1.0) per state
- Use the layered music system to scale layers by intensity
- Reduce ambient density during combat (focus on action sounds)
- Increase ambient density during exploration (world feels alive)
- Allow "breathing room" after intense sequences (2--5 seconds of reduced audio)

---

## 5. Implementation Patterns

### 5.1 Sound Pooling for Frequently Played Sounds

Creating and destroying Sound instances every frame is wasteful. Pool them instead.

```lua
-- SoundPool (ModuleScript)
local SoundPool = {}
SoundPool.__index = SoundPool

function SoundPool.new(soundId: string, poolSize: number, parent: Instance)
    local self = setmetatable({}, SoundPool)
    self._pool = {}
    self._index = 1

    for i = 1, poolSize do
        local sound = Instance.new("Sound")
        sound.SoundId = soundId
        sound.Parent = parent
        self._pool[i] = sound
    end

    return self
end

function SoundPool:Play(properties: { [string]: any }?)
    local sound = self._pool[self._index]
    self._index = (self._index % #self._pool) + 1

    -- Apply optional property overrides
    if properties then
        for key, value in pairs(properties) do
            sound[key] = value
        end
    end

    sound:Stop()  -- Reset if still playing
    sound:Play()

    return sound
end

function SoundPool:Destroy()
    for _, sound in self._pool do
        sound:Destroy()
    end
    table.clear(self._pool)
end

return SoundPool
```

**Usage:**
```lua
local SoundPool = require(game.ReplicatedStorage.SoundPool)

-- Create a pool of 5 gunshot sounds
local gunshotPool = SoundPool.new("rbxassetid://GUNSHOT_ID", 5, workspace)

-- Each call rotates through the pool (no instance creation/destruction)
gunshotPool:Play({ Volume = 0.7, PlaybackSpeed = 0.95 + math.random() * 0.1 })
```

**When to pool:**
- Rapid-fire weapons
- Footsteps
- Coin/item collection sounds
- UI hover/click sounds
- Any sound that plays more than once per second

### 5.2 Audio Manager Module Pattern

A centralized audio manager provides a single API for all game audio, handles SoundGroup routing, and manages player preferences.

```lua
-- AudioManager (ModuleScript in ReplicatedStorage)
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

local AudioManager = {}

-- SoundGroup references (created in Studio or on init)
AudioManager.Groups = {
    Master  = nil,
    Music   = nil,
    SFX     = nil,
    Ambient = nil,
    UI      = nil,
    Voice   = nil,
}

-- Player volume preferences (0.0 to 1.0)
AudioManager.Preferences = {
    MasterVolume  = 1.0,
    MusicVolume   = 1.0,
    SFXVolume     = 1.0,
    AmbientVolume = 1.0,
    UIVolume      = 1.0,
    VoiceVolume   = 1.0,
}

function AudioManager:Init()
    -- Find or create SoundGroups under SoundService
    local groupNames = {"Master", "Music", "SFX", "Ambient", "UI", "Voice"}
    for _, name in groupNames do
        local group = SoundService:FindFirstChild(name .. "Group")
        if not group then
            group = Instance.new("SoundGroup")
            group.Name = name .. "Group"
            group.Parent = SoundService
        end
        self.Groups[name] = group
    end
end

function AudioManager:PlaySFX(soundId: string, config: {
    volume: number?,
    position: Vector3?,
    parent: Instance?,
    pitch: number?,
    rollOffMax: number?,
}?)
    config = config or {}

    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Volume = config.volume or 0.5
    sound.PlaybackSpeed = config.pitch or 1.0
    sound.SoundGroup = self.Groups.SFX

    if config.position then
        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.Transparency = 1
        part.Size = Vector3.new(1, 1, 1)
        part.Position = config.position
        part.Parent = workspace

        sound.RollOffMaxDistance = config.rollOffMax or 60
        sound.Parent = part
        sound:Play()
        sound.Ended:Once(function()
            part:Destroy()
        end)
    else
        sound.Parent = config.parent or SoundService
        sound:Play()
        sound.Ended:Once(function()
            sound:Destroy()
        end)
    end
end

function AudioManager:SetVolume(category: string, volume: number)
    volume = math.clamp(volume, 0, 1)
    self.Preferences[category .. "Volume"] = volume

    local group = self.Groups[category]
    if group then
        group.Volume = volume
    end
end

function AudioManager:PreloadSounds(soundInstances: { Instance })
    ContentProvider:PreloadAsync(soundInstances, function(assetId, status)
        if status == Enum.AssetFetchStatus.Failure then
            warn("[AudioManager] Failed to preload:", assetId)
        end
    end)
end

return AudioManager
```

### 5.3 Crossfading Between Music Tracks

The TweenService-based crossfade is the standard approach in Roblox.

```lua
local TweenService = game:GetService("TweenService")

local function crossfade(
    currentSound: Sound?,
    newSoundId: string,
    parent: Instance,
    targetVolume: number,
    fadeDuration: number,
    soundGroup: SoundGroup?
): Sound
    -- Fade out current
    if currentSound then
        local fadeOut = TweenService:Create(
            currentSound,
            TweenInfo.new(fadeDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { Volume = 0 }
        )
        fadeOut:Play()
        fadeOut.Completed:Once(function()
            currentSound:Stop()
            currentSound:Destroy()
        end)
    end

    -- Create and fade in new
    local newSound = Instance.new("Sound")
    newSound.SoundId = newSoundId
    newSound.Volume = 0
    newSound.Looped = true
    if soundGroup then
        newSound.SoundGroup = soundGroup
    end
    newSound.Parent = parent
    newSound:Play()

    TweenService:Create(
        newSound,
        TweenInfo.new(fadeDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Volume = targetVolume }
    ):Play()

    return newSound
end
```

**Easing recommendations:**
- `Quad In` for fade-out (feels natural, quick start then gradual tail-off)
- `Quad Out` for fade-in (gradual start, reaches target smoothly)
- `Linear` for short crossfades (<1 second)

### 5.4 Volume Settings and Player Preferences

Let players control volume per category. Save preferences to persist across sessions.

```lua
-- VolumeSettings (LocalScript in StarterPlayerScripts)
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local AudioManager = require(game.ReplicatedStorage.AudioManager)

-- Load saved preferences (from a DataStore, retrieved by server and sent to client)
local function loadPreferences(data: { [string]: number })
    for category, volume in pairs(data) do
        AudioManager:SetVolume(category, volume)
    end
end

-- Connect UI sliders to volume controls
local settingsGui = player.PlayerGui:WaitForChild("SettingsGui")
local musicSlider = settingsGui:WaitForChild("MusicSlider")
local sfxSlider = settingsGui:WaitForChild("SFXSlider")
local masterSlider = settingsGui:WaitForChild("MasterSlider")

musicSlider:GetPropertyChangedSignal("Value"):Connect(function()
    AudioManager:SetVolume("Music", musicSlider.Value)
end)

sfxSlider:GetPropertyChangedSignal("Value"):Connect(function()
    AudioManager:SetVolume("SFX", sfxSlider.Value)
end)

masterSlider:GetPropertyChangedSignal("Value"):Connect(function()
    AudioManager:SetVolume("Master", masterSlider.Value)
end)
```

**Tips:**
- Default master volume to 1.0, music to 0.5 (music is often the first thing players turn down)
- Provide a "Mute All" toggle that sets `MasterGroup.Volume = 0`
- Save preferences server-side via `DataStoreService` so they persist across sessions
- The client-side `UserSettings().GameSettings.MasterVolume` gives you the Roblox global volume (read-only); do not try to override it

### 5.5 Sound Effects for UI Interactions

UI audio provides tactile feedback for button interactions, making the interface feel responsive.

```lua
-- UIAudioManager (ModuleScript)
local SoundService = game:GetService("SoundService")

local UIAudio = {}

UIAudio.Sounds = {
    Hover   = "rbxassetid://UI_HOVER_ID",
    Click   = "rbxassetid://UI_CLICK_ID",
    Back    = "rbxassetid://UI_BACK_ID",
    Confirm = "rbxassetid://UI_CONFIRM_ID",
    Error   = "rbxassetid://UI_ERROR_ID",
    Open    = "rbxassetid://UI_OPEN_ID",
    Close   = "rbxassetid://UI_CLOSE_ID",
    Toggle  = "rbxassetid://UI_TOGGLE_ID",
    Slider  = "rbxassetid://UI_SLIDER_TICK_ID",
}

function UIAudio:Play(soundType: string, volumeOverride: number?)
    local soundId = self.Sounds[soundType]
    if not soundId then return end

    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Volume = volumeOverride or 0.5
    sound.SoundGroup = SoundService:FindFirstChild("UIGroup")
    sound.Parent = SoundService
    sound:Play()
    sound.Ended:Once(function()
        sound:Destroy()
    end)
end

-- Helper: Attach hover + click sounds to any GuiButton
function UIAudio:AttachToButton(button: GuiButton)
    button.MouseEnter:Connect(function()
        self:Play("Hover", 0.3)
    end)
    button.Activated:Connect(function()
        self:Play("Click", 0.5)
    end)
end

-- Helper: Attach sounds to all buttons in a ScreenGui
function UIAudio:AttachToAllButtons(screenGui: ScreenGui)
    for _, descendant in screenGui:GetDescendants() do
        if descendant:IsA("GuiButton") then
            self:AttachToButton(descendant)
        end
    end
    -- Also handle dynamically added buttons
    screenGui.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("GuiButton") then
            self:AttachToButton(descendant)
        end
    end)
end

return UIAudio
```

**UI audio guidelines:**
- Keep UI sounds very short (50--200ms)
- Hover sounds should be quieter than click sounds (0.2--0.3 vs 0.4--0.6)
- Use pitch variation for repeated interactions (e.g., each menu item hover shifts pitch slightly up)
- Error sounds should be distinctly different in character (lower pitch, duller timbre)
- Confirmation sounds should feel satisfying and positive (ascending tone)
- Do not play sounds on every mouse movement over a slider -- throttle to a tick every N pixels

---

## 6. Roblox Audio Specifics

### 6.1 Audio Asset Upload and Moderation

#### Supported Formats and Limits

| Requirement | Specification |
|---|---|
| Formats | `.mp3`, `.ogg`, `.wav`, `.flac` |
| Max file size | 20 MB |
| Max duration | 7 minutes |
| Max sample rate | 48 kHz |
| Channels | Mono, Stereo, 3.0, or 5.1 surround |

#### Upload Quotas (per 30 days)

| Account Status | Monthly Limit |
|---|---|
| ID-verified creators | 2,000 free audio uploads |
| Unverified creators | 100 free audio uploads |

#### Upload Methods

1. **Asset Manager (Studio):** Click Import, select files, wait for transcoding (green checkmarks confirm success).
2. **Creator Dashboard:** Development Items > Audio > Upload Asset.
3. **Open Cloud API:** Programmatic upload via the Create Asset endpoint with authentication.

#### Moderation and Privacy

- All uploaded audio goes through moderation before becoming usable.
- Since March 2022, all newly uploaded audio is **private by default**.
- Audio assets have a **sharing setting** (private/allowed experiences) and a **distribution setting** (marketplace visibility).
- Roblox automatically scans for copyrighted material. Flagged audio is removed with "(Removed for copyright)" without impacting uploader moderation history.
- You must possess legal rights to any audio you upload.

#### Asset ID Format

```lua
-- Standard format
sound.SoundId = "rbxassetid://123456789"

-- New Audio API format
audioPlayer.Asset = "rbxassetid://123456789"
```

### 6.2 Audio Discovery and the Creator Store

The **Creator Store** (accessed via the Toolbox in Studio) provides over 100,000 free-to-use audio assets uploaded by Roblox and community creators.

**How to find audio:**
1. Open the Toolbox (View > Toolbox)
2. Select the "Creator Store" tab
3. Choose "Audio" from the category dropdown
4. Search by keyword (e.g., "explosion", "rain", "piano")
5. Use filters to narrow by duration, creator, etc.

**Tips for searching:**
- Use broad keywords first ("ambience"), then narrow ("city street ambience night")
- Sort by duration: longer clips (30+ seconds) for loops, shorter for one-shots
- Use negative-style searches to avoid duplicates (search variants like "traffic noise" vs "car sounds")
- Try synonyms when initial keywords yield poor results

**Using found audio:**
- Click an asset to insert it as a `Sound` instance into the selected object
- Right-click and select "Copy Asset ID" to get the `rbxassetid://` string
- For the new Audio API, use the same asset ID in `AudioPlayer.Asset`

### 6.3 SoundEffect Instances (Legacy System)

These are child objects of `Sound` or `SoundGroup` that modify the audio signal. Insert them via the Explorer context menu (click + on the Sound or SoundGroup).

#### Available Effects

| Effect Class | Purpose | Key Properties |
|---|---|---|
| `ReverbSoundEffect` | Simulates room reflections | `DecayTime` (0.1--20, default 1.5), `Density` (0--1), `Diffusion` (0--1), `DryLevel` (-80--10 dB), `WetLevel` (-80--10 dB) |
| `EchoSoundEffect` | Delayed repeating sound | `Delay` (0.1--5s), `DryMix` (0--1), `Feedback` (0--1), `WetMix` (0--1) |
| `DistortionSoundEffect` | Overdriven/fuzzy audio | `Level` (0--1) |
| `ChorusSoundEffect` | Multiple overlaid voices | `Depth` (0--1, default 0.15), `Mix` (0--1, default 0.5), `Rate` (0--20, default 0.5) |
| `CompressorSoundEffect` | Reduces dynamic range | `Attack` (0.001--1s), `Release` (0.001--1s), `Ratio` (1--50), `Threshold` (-80--0 dB), `SideChain` (Sound/SoundGroup) |
| `EqualizerSoundEffect` | Frequency band control | `HighGain` (-80--10 dB), `MidGain` (-80--10 dB), `LowGain` (-80--10 dB), `MidRange` (freq range) |
| `FlangeSoundEffect` | Sweeping whoosh | `Depth` (0--1), `Mix` (0--1), `Rate` (0--20) |
| `PitchShiftSoundEffect` | Changes pitch without speed change | `Octave` (0.5--2, default 1.25) |
| `TremoloSoundEffect` | Rhythmic volume variation | `Depth` (0--1), `Duty` (0--1), `Frequency` (0--20) |

> **All effects** inherit an `Enabled` (boolean) and `Priority` (integer) property from `SoundEffect`.

#### Common Use Cases

```lua
-- Underwater muffled effect using EqualizerSoundEffect
local eq = Instance.new("EqualizerSoundEffect")
eq.HighGain = -60  -- heavily reduce high frequencies
eq.MidGain = -20   -- moderately reduce mids
eq.LowGain = 0     -- keep bass intact
eq.Parent = ambientSoundGroup  -- apply to all ambient sounds

-- Cave reverb on a specific sound
local reverb = Instance.new("ReverbSoundEffect")
reverb.DecayTime = 8.0     -- long decay for large cave
reverb.Density = 0.8
reverb.Diffusion = 0.6
reverb.WetLevel = -3
reverb.DryLevel = -10
reverb.Parent = caveAmbientSound

-- Radio/intercom distortion
local distortion = Instance.new("DistortionSoundEffect")
distortion.Level = 0.4
distortion.Parent = radioSound

local radioEq = Instance.new("EqualizerSoundEffect")
radioEq.LowGain = -40   -- cut bass (radios have no bass)
radioEq.HighGain = -20   -- reduce highs
radioEq.MidGain = 5      -- boost mids
radioEq.Parent = radioSound
```

### 6.4 New Audio API Effects

The new Audio API provides equivalent effect nodes that connect via `Wire`:

| New API Effect | Legacy Equivalent | Purpose |
|---|---|---|
| `AudioReverb` | `ReverbSoundEffect` | Room reflection simulation |
| `AudioEcho` | `EchoSoundEffect` | Delayed repetitions |
| `AudioDistortion` | `DistortionSoundEffect` | Overdrive/clipping |
| `AudioChorus` | `ChorusSoundEffect` | Multiple voice overlay |
| `AudioCompressor` | `CompressorSoundEffect` | Dynamic range compression |
| `AudioEqualizer` | `EqualizerSoundEffect` | Frequency band control |
| `AudioFlanger` | `FlangeSoundEffect` | Sweeping effect |
| `AudioPitchShifter` | `PitchShiftSoundEffect` | Pitch without speed change |
| `AudioTremolo` | `TremoloSoundEffect` | Rhythmic volume |
| `AudioFader` | (no direct equivalent) | Volume control node |
| `AudioLimiter` | (no direct equivalent) | Hard volume ceiling |
| `AudioAnalyzer` | (no direct equivalent) | Volume/frequency analysis |

#### Chaining Effects in the New API

Effects are connected in series via `Wire` instances. The order of effects matters.

```lua
-- AudioPlayer --> AudioReverb --> AudioEqualizer --> AudioEmitter
local player = Instance.new("AudioPlayer")
player.Asset = "rbxassetid://123456789"
player.Parent = workspace.SomePart

local reverb = Instance.new("AudioReverb")
reverb.Parent = workspace.SomePart

local eq = Instance.new("AudioEqualizer")
eq.Parent = workspace.SomePart

local emitter = Instance.new("AudioEmitter")
emitter.Parent = workspace.SomePart

-- Wire 1: Player -> Reverb
local wire1 = Instance.new("Wire")
wire1.SourceInstance = player
wire1.TargetInstance = reverb
wire1.Parent = player

-- Wire 2: Reverb -> EQ
local wire2 = Instance.new("Wire")
wire2.SourceInstance = reverb
wire2.TargetInstance = eq
wire2.Parent = reverb

-- Wire 3: EQ -> Emitter
local wire3 = Instance.new("Wire")
wire3.SourceInstance = eq
wire3.TargetInstance = emitter
wire3.Parent = eq

player:Play()
```

### 6.5 Using Audio from the Roblox Library

Roblox provides a set of built-in audio assets that are always available without uploading. These are commonly used for prototyping and default game functionality.

**Common Roblox library sound categories:**
- UI interaction sounds (clicks, hovers, toggles)
- Default character sounds (footsteps, jumping, landing, swimming, climbing, dying)
- Basic environmental sounds (wind, rain, fire)
- Simple musical loops

**Accessing default character sounds:**
The default character sound script is located at `StarterPlayer > StarterCharacterScripts > RbxCharacterSounds` (injected by the engine). It handles footstep, jumping, landing, swimming, climbing, and other movement sounds automatically. To customize:

1. **Override individual sounds:** Create a `Sound` instance named `Running`, `Jumping`, `Landing`, etc. inside the character's `HumanoidRootPart`. The default script checks for these before using built-in IDs.
2. **Replace entirely:** Disable the default script (`StarterPlayer.DevCharacterSoundsDisabled = true` or property in Studio) and implement your own system (see Section 3.3).

### 6.6 Legacy vs. New Audio API -- When to Use Which

| Scenario | Recommendation |
|---|---|
| Simple background music | Legacy `Sound` -- simpler setup, fewer objects |
| Basic 3D SFX | Legacy `Sound` parented to a BasePart |
| Complex effect chains | New Audio API -- modular wiring, more flexible |
| Voice chat integration | New Audio API -- `AudioDeviceInput` support |
| Audio ducking/sidechaining | Legacy `CompressorSoundEffect.SideChain` or New API routing |
| Acoustic simulation (occlusion/diffraction) | New Audio API with `AcousticSimulationEnabled` |
| Prototyping / quick iteration | Legacy `Sound` -- less boilerplate |
| Production game with complex audio needs | New Audio API -- future-proof, more control |

> **Note:** Roblox documentation states that `SoundGroup` objects are "now discouraged in favor of the more robust functionality of audio objects" for new projects, though legacy support remains. For new, complex projects, prefer the new Audio API.

---

## Quick Reference: Common Patterns

### Fade a Sound In
```lua
sound.Volume = 0
sound:Play()
TweenService:Create(sound, TweenInfo.new(1.5), { Volume = 0.5 }):Play()
```

### Fade a Sound Out and Destroy
```lua
local tween = TweenService:Create(sound, TweenInfo.new(1.5), { Volume = 0 })
tween:Play()
tween.Completed:Once(function()
    sound:Stop()
    sound:Destroy()
end)
```

### Play a One-Shot Sound at a Position
```lua
local function playSoundAtPosition(soundId: string, position: Vector3, volume: number?)
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanCollide = false
    part.Transparency = 1
    part.Size = Vector3.one
    part.Position = position
    part.Parent = workspace

    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Volume = volume or 0.5
    sound.RollOffMaxDistance = 80
    sound.Parent = part
    sound:Play()
    sound.Ended:Once(function()
        part:Destroy()
    end)
end
```

### Play a Random Sound from a Pool
```lua
local function playRandom(pool: { string }, parent: Instance, volume: number?)
    local id = pool[math.random(#pool)]
    local sound = Instance.new("Sound")
    sound.SoundId = id
    sound.Volume = volume or 0.5
    sound.PlaybackSpeed = 0.9 + math.random() * 0.2
    sound.Parent = parent
    sound:Play()
    sound.Ended:Once(function()
        sound:Destroy()
    end)
end
```

### Set Global Reverb for a Zone
```lua
local SoundService = game:GetService("SoundService")
SoundService.AmbientReverb = Enum.ReverbType.Cave  -- Options: NoReverb, Room, Bathroom, Hallway, Cave, Arena, Hangar, etc.
```

### Preload Sounds During Loading Screen
```lua
local ContentProvider = game:GetService("ContentProvider")
local soundsFolder = game.ReplicatedStorage:WaitForChild("GameSounds")
local allSounds = soundsFolder:GetDescendants()

local loaded, total = 0, #allSounds
ContentProvider:PreloadAsync(allSounds, function(_, status)
    loaded += 1
    -- Update loading bar: loaded / total
end)
```

---

## Sources

- [Sound Class Documentation](https://create.roblox.com/docs/reference/engine/classes/Sound)
- [SoundService Documentation](https://create.roblox.com/docs/reference/engine/classes/SoundService)
- [SoundGroup Documentation](https://create.roblox.com/docs/reference/engine/classes/SoundGroup)
- [SoundGroup Mixing Guide](https://create.roblox.com/docs/sound/groups)
- [RollOffMode Enum Reference](https://create.roblox.com/docs/reference/engine/enums/RollOffMode)
- [Dynamic Sound Effects (Legacy)](https://create.roblox.com/docs/sound/dynamic-effects)
- [Audio Effects (New API)](https://create.roblox.com/docs/audio/effects)
- [Audio Assets Management](https://create.roblox.com/docs/audio/assets)
- [ContentProvider:PreloadAsync](https://create.roblox.com/docs/reference/engine/classes/ContentProvider/PreloadAsync)
- [ReverbSoundEffect Documentation](https://create.roblox.com/docs/reference/engine/classes/ReverbSoundEffect)
- [EchoSoundEffect Documentation](https://create.roblox.com/docs/reference/engine/classes/EchoSoundEffect)
- [New Audio API Beta Announcement](https://devforum.roblox.com/t/new-audio-api-beta-elevate-sound-and-voice-in-your-experiences/2848873)
- [Audio API Exits Beta](https://devforum.roblox.com/t/roblox-audio-api-exits-beta-enhanced-sound-controls-now-available/3153454)
- [New Audio API Deep Dive](https://devforum.roblox.com/t/robloxs-new-audio-api-a-somewhat-deep-dive/3156011)
- [Simple Guide to the Audio API](https://devforum.roblox.com/t/a-simple-guide-to-the-audio-api/3132049)
- [New Audio API Features: Directional Audio, AudioLimiter](https://devforum.roblox.com/t/new-audio-api-features-directional-audio-audiolimiter-and-more/3282100)
- [Creating Compelling Environmental Audio](https://devforum.roblox.com/t/ambientsorcery%E2%80%99s-tutorial-1-creating-compelling-environmental-audio/3507022)
- [Dynamic Music Script Discussion](https://devforum.roblox.com/t/how-to-create-a-dynamic-music-script/2340513)
- [Material Footsteps System](https://devforum.roblox.com/t/new-version-smile4s-material-footsteps-simple-customizable/2725074)
- [ZonePlus Module](https://devforum.roblox.com/t/zoneplus-v320-construct-dynamic-zones-and-effectively-determine-players-and-parts-within-their-boundaries/1017701)
- [EasySFX Sound Management Module](https://devforum.roblox.com/t/easysfx-a-sound-effect-management-module/3630590)
- [SoundController Module](https://devforum.roblox.com/t/soundcontroller-a-sound-management-module/2428143)
- [Audio Privacy Changes Announcement](https://devforum.roblox.com/t/action-needed-upcoming-changes-to-asset-privacy-for-audio/1701697)
- [Roblox Audio Files Support](https://en.help.roblox.com/hc/en-us/articles/203314070-Audio-Files)
