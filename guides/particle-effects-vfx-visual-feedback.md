# Particle Effects, VFX & Visual Feedback in Roblox

> Comprehensive reference guide for AI agents building Roblox games.
> Covers ParticleEmitters, Beams, Trails, Post-Processing, and Programmatic VFX.

---

## Table of Contents

1. [Particle System (ParticleEmitter)](#1-particle-system-particleemitter)
2. [Beam Effects](#2-beam-effects)
3. [Trail Effects](#3-trail-effects)
4. [Screen Effects & Post-Processing](#4-screen-effects--post-processing)
5. [Programmatic VFX](#5-programmatic-vfx)
6. [Best Practices](#6-best-practices)

---

## 1. Particle System (ParticleEmitter)

A `ParticleEmitter` emits customizable 2D billboard images (particles) into the 3D world. It must be parented to either a `BasePart` (particles spawn randomly within the part's bounding box or defined shape) or an `Attachment` (particles spawn from the attachment's position).

### 1.1 Complete Property Reference

#### Emission Properties

| Property | Type | Description |
|---|---|---|
| `Rate` | `float` | Particles emitted per second. Max displayed: ~400/sec on desktop, ~100/sec on mobile. |
| `Enabled` | `boolean` | Whether the emitter is actively emitting. |
| `Speed` | `NumberRange` | Random velocity range (studs/sec) for new particles. Negative values reverse direction. |
| `SpreadAngle` | `Vector2` | Spread in degrees on X and Y axes from `EmissionDirection`. `(180, 180)` = emit in all directions. |
| `EmissionDirection` | `Enum.NormalId` | Face of the parent part particles emit from (`Top`, `Bottom`, `Front`, `Back`, `Left`, `Right`). |
| `Lifetime` | `NumberRange` | How long each particle lives in seconds. Max: 20 seconds. |
| `VelocityInheritance` | `float` | How much of the parent's velocity is inherited (0 = none, 1 = full). |

#### Shape Properties

| Property | Type | Description |
|---|---|---|
| `Shape` | `Enum.ParticleEmitterShape` | Emission shape: `Box`, `Sphere`, `Cylinder`, `Disc`. |
| `ShapeStyle` | `Enum.ParticleEmitterShapeStyle` | `Volume` (particles inside shape) or `Surface` (particles on shape exterior). |
| `ShapeInOut` | `Enum.ParticleEmitterShapeInOut` | Direction: `Outward`, `Inward`, or `InAndOut`. |
| `ShapePartial` | `float` | Modifies shape geometry. Cylinder: multiplies radius. Disc: inversely multiplies inner radius. Sphere: multiplies hemispherical angle. |

#### Appearance Properties

| Property | Type | Description |
|---|---|---|
| `Texture` | `ContentId` | Image rendered on each particle. Default: white sparkle. Use PNG with transparency. |
| `Color` | `ColorSequence` | Color gradient over particle lifetime. |
| `Size` | `NumberSequence` | World-space size (studs) over particle lifetime. Envelope allows randomization. |
| `Transparency` | `NumberSequence` | Transparency (0=opaque, 1=invisible) over particle lifetime. |
| `Squash` | `NumberSequence` | Non-uniform scaling. Positive = taller/thinner, negative = wider/shorter. |
| `Orientation` | `Enum.ParticleOrientation` | `FacingCamera`, `FacingCameraWorldUp`, `VelocityParallel`, `VelocityPerpendicular`. |
| `LightEmission` | `float` | 0 = normal blending, 1 = additive blending (glow effect, hides dark regions). |
| `LightInfluence` | `float` | 0 = unaffected by world lighting, 1 = fully lit by environment. |
| `Brightness` | `float` | Scales emitted light when `LightInfluence` < 1. |
| `ZOffset` | `float` | Forward/backward render offset in studs. Use to layer multiple emitters. |

#### Motion Properties

| Property | Type | Description |
|---|---|---|
| `Acceleration` | `Vector3` | Global-axis acceleration (studs/sec^2). Use `(0, -10, 0)` for gravity. |
| `Drag` | `float` | Exponential speed decay rate. Higher = particles slow faster. |
| `Rotation` | `NumberRange` | Initial rotation angle (degrees) for new particles. |
| `RotSpeed` | `NumberRange` | Angular velocity (degrees/sec). Negative = counter-clockwise. |
| `LockedToPart` | `boolean` | Whether particles move rigidly with the parent part. |
| `WindAffectsDrag` | `boolean` | Whether particles are affected by `Workspace.GlobalWind`. |
| `TimeScale` | `float` | 0 to 1. Slows down the entire particle effect. |

#### Flipbook Properties (Animated Textures)

| Property | Type | Description |
|---|---|---|
| `FlipbookLayout` | `Enum.ParticleFlipbookLayout` | `None`, `Grid2x2` (4 frames), `Grid4x4` (16), `Grid8x8` (64), `Custom`. |
| `FlipbookMode` | `Enum.ParticleFlipbookMode` | `Loop`, `OneShot`, `PingPong`, `Random`. |
| `FlipbookFramerate` | `NumberRange` | Animation speed in FPS. Max 30. |
| `FlipbookStartRandom` | `boolean` | Each particle begins at a random frame. |
| `FlipbookSizeX` / `FlipbookSizeY` | `int` | Grid dimensions for `Custom` layout. |
| `FlipbookBlendFrames` | `boolean` | Whether frames crossfade between each other. |

#### Methods

| Method | Signature | Description |
|---|---|---|
| `Emit` | `Emit(particleCount: number)` | Instantly emits the given number of particles (default 16). Works even when `Enabled = false`. |
| `Clear` | `Clear()` | Instantly removes all existing particles from this emitter. |

### 1.2 NumberSequence and ColorSequence

These datatypes define animated values over a particle's normalized lifetime (0 = birth, 1 = death).

#### NumberSequence

Used for `Size`, `Transparency`, `Squash`, and other float-over-lifetime properties.

```lua
-- Constant value (same at birth and death)
local constant = NumberSequence.new(2)

-- Linear interpolation from start to end
local linear = NumberSequence.new(0, 5) -- grows from 0 to 5

-- Multi-keypoint with custom curve
local curve = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),      -- time=0, value=0
    NumberSequenceKeypoint.new(0.3, 3),    -- time=0.3, value=3 (peak early)
    NumberSequenceKeypoint.new(1, 0),      -- time=1, value=0 (fade out)
})

-- With envelope (random range at each keypoint)
-- NumberSequenceKeypoint.new(time, value, envelope)
-- Actual value will be random in [value - envelope, value + envelope]
local randomized = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1, 0.5), -- value 0.5 to 1.5
    NumberSequenceKeypoint.new(1, 0, 0),
})
```

**Rules:**
- Must have at least 2 keypoints
- First keypoint time must be `0`, last must be `1`
- Keypoints must be in ascending time order
- Maximum 20 keypoints

#### ColorSequence

Used for the `Color` property on ParticleEmitters, Beams, and Trails.

```lua
-- Constant color
local solid = ColorSequence.new(Color3.fromRGB(255, 100, 0))

-- Two-color gradient
local gradient = ColorSequence.new(
    Color3.fromRGB(255, 255, 0),  -- yellow at birth
    Color3.fromRGB(255, 0, 0)     -- red at death
)

-- Multi-stop gradient
local multiColor = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),   -- white
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 200, 0)),   -- orange
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 0, 0)),       -- dark red
})
```

**Rules:**
- Same keypoint requirements as NumberSequence
- No envelope support (colors are exact, not randomized)

### 1.3 Texture Selection and Creation

**Default texture:** If no `Texture` is set, a white sparkle image is used.

**Recommended format:** PNG with transparent background. Grayscale textures work well when combined with `LightEmission = 1` (hides dark regions, letting color tinting work cleanly).

**Common community texture IDs:**

| Effect | Asset ID | Notes |
|---|---|---|
| Soft circle / glow | `rbxassetid://6823766871` | General purpose soft particle |
| Default sparkle | (built-in, no ID needed) | The default when Texture is empty |
| Fire sparks | `rbxasset://textures/particles/fire_sparks_main.dds` | Built-in engine texture |
| Square particle | `rbxassetid://2282042320` | Clean square by ejones808 |
| Smoke puff | `rbxassetid://1084981840` | Soft cloud shape |
| Star / sparkle | `rbxassetid://2273547790` | Star-shaped sparkle |

**Texture tips:**
- Use off-center, asymmetrical textures for more organic particle motion
- Add transparent padding around flipbook frames to avoid mip filtering artifacts
- Grayscale textures + `LightEmission = 1` + `Color` tinting = maximum flexibility from a single texture
- Smaller textures (128x128 or 256x256) save memory; only use 512x512 for hero effects

### 1.4 Performance Budgets

| Metric | Value |
|---|---|
| **Max particles on screen** | ~16,000 total across all emitters before flickering/culling |
| **Max emission Rate** | 400/sec desktop, ~100/sec mobile (engine throttles at low graphics) |
| **Lifetime cap** | 20 seconds |
| **Active particles per emitter** | `Rate * Lifetime` (e.g., Rate 50 + Lifetime 2 = ~100 active particles) |
| **Flipbook memory** | Grid8x8 textures consume significant memory; older devices may disable them |

**Performance rules of thumb:**
- Total active particles = sum of `(Rate * avg_Lifetime)` across all visible emitters
- Keep total under ~5,000 for stable mobile performance
- Larger particles are more expensive (GPU fill-rate / overdraw)
- Overlapping semi-transparent particles multiply overdraw cost
- Roblox auto-throttles particle rates at lower graphics quality levels
- Particles beyond ~800 studs from camera may be culled entirely

### 1.5 Common Particle Recipes

#### Fire

```lua
local fire = Instance.new("ParticleEmitter")
fire.Texture = "rbxassetid://2282042320" -- square particle
fire.Rate = 80
fire.Lifetime = NumberRange.new(0.4, 0.8)
fire.Speed = NumberRange.new(3, 6)
fire.SpreadAngle = Vector2.new(15, 15)
fire.EmissionDirection = Enum.NormalId.Top
fire.Acceleration = Vector3.new(0, 2, 0) -- slight upward push
fire.Size = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1.5),
    NumberSequenceKeypoint.new(0.3, 2.5),
    NumberSequenceKeypoint.new(1, 0),
})
fire.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.3),
    NumberSequenceKeypoint.new(0.8, 0.6),
    NumberSequenceKeypoint.new(1, 1),
})
fire.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 200)),   -- bright yellow-white
    ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 150, 0)),   -- orange
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 50, 0)),      -- dark red
})
fire.LightEmission = 1
fire.LightInfluence = 0
fire.RotSpeed = NumberRange.new(-40, 40)
fire.Rotation = NumberRange.new(0, 360)
fire.Squash = NumberSequence.new(0.1) -- slender flame shapes
fire.Parent = firePart
```

#### Smoke

```lua
local smoke = Instance.new("ParticleEmitter")
smoke.Texture = "rbxassetid://1084981840" -- cloud puff
smoke.Rate = 30
smoke.Lifetime = NumberRange.new(3, 5)
smoke.Speed = NumberRange.new(1, 3)
smoke.SpreadAngle = Vector2.new(30, 30)
smoke.EmissionDirection = Enum.NormalId.Top
smoke.Acceleration = Vector3.new(0, 1, 0)
smoke.Drag = 2
smoke.Size = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(1, 6),
})
smoke.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.5),
    NumberSequenceKeypoint.new(0.7, 0.8),
    NumberSequenceKeypoint.new(1, 1),
})
smoke.Color = ColorSequence.new(Color3.fromRGB(140, 140, 140))
smoke.LightEmission = 0
smoke.LightInfluence = 1
smoke.RotSpeed = NumberRange.new(-20, 20)
smoke.Rotation = NumberRange.new(0, 360)
smoke.Parent = smokePart
```

#### Dust / Ground Impact

```lua
local dust = Instance.new("ParticleEmitter")
dust.Texture = "rbxassetid://1084981840"
dust.Rate = 0 -- use Emit() for bursts
dust.Lifetime = NumberRange.new(0.8, 1.5)
dust.Speed = NumberRange.new(5, 12)
dust.SpreadAngle = Vector2.new(60, 60)
dust.EmissionDirection = Enum.NormalId.Top
dust.Acceleration = Vector3.new(0, -8, 0) -- gravity pulls dust down
dust.Drag = 3
dust.Size = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.5),
    NumberSequenceKeypoint.new(0.5, 2),
    NumberSequenceKeypoint.new(1, 3),
})
dust.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.3),
    NumberSequenceKeypoint.new(1, 1),
})
dust.Color = ColorSequence.new(Color3.fromRGB(180, 160, 130)) -- tan/brown
dust.LightInfluence = 1
dust.RotSpeed = NumberRange.new(-30, 30)
dust.Rotation = NumberRange.new(0, 360)
dust.Parent = dustAttachment

-- Trigger burst on impact:
dust:Emit(20)
```

#### Magic / Sparkle

```lua
local magic = Instance.new("ParticleEmitter")
magic.Texture = "rbxassetid://2273547790" -- star sparkle
magic.Rate = 25
magic.Lifetime = NumberRange.new(0.5, 1.2)
magic.Speed = NumberRange.new(2, 5)
magic.SpreadAngle = Vector2.new(180, 180) -- emit in all directions
magic.Size = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.2, 1.5),
    NumberSequenceKeypoint.new(1, 0),
})
magic.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(0.15, 0),
    NumberSequenceKeypoint.new(0.8, 0),
    NumberSequenceKeypoint.new(1, 1),
})
magic.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 100, 255)),  -- purple
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 200, 255)), -- cyan
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 150, 255)),   -- pink
})
magic.LightEmission = 1
magic.LightInfluence = 0
magic.Brightness = 3
magic.RotSpeed = NumberRange.new(-180, 180)
magic.Rotation = NumberRange.new(0, 360)
magic.Shape = Enum.ParticleEmitterShape.Sphere
magic.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
magic.Parent = magicPart
```

#### Rain

```lua
local rain = Instance.new("ParticleEmitter")
rain.Texture = "rbxassetid://6823766871" -- soft circle
rain.Rate = 200
rain.Lifetime = NumberRange.new(0.5, 1.0)
rain.Speed = NumberRange.new(60, 80)
rain.EmissionDirection = Enum.NormalId.Bottom
rain.SpreadAngle = Vector2.new(5, 5) -- nearly straight down
rain.Acceleration = Vector3.new(0, -50, 0) -- gravity
rain.Size = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.05),
    NumberSequenceKeypoint.new(1, 0.05),
})
rain.Squash = NumberSequence.new(-3) -- stretch into raindrops
rain.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.4),
    NumberSequenceKeypoint.new(1, 0.7),
})
rain.Color = ColorSequence.new(Color3.fromRGB(180, 200, 220))
rain.LightEmission = 0.2
rain.Orientation = Enum.ParticleOrientation.VelocityParallel
rain.Parent = rainPart -- large part above the play area
```

#### Snow

```lua
local snow = Instance.new("ParticleEmitter")
snow.Texture = "rbxassetid://6823766871"
snow.Rate = 80
snow.Lifetime = NumberRange.new(5, 10)
snow.Speed = NumberRange.new(2, 5)
snow.EmissionDirection = Enum.NormalId.Bottom
snow.SpreadAngle = Vector2.new(30, 30)
snow.Acceleration = Vector3.new(0, -2, 0)
snow.Drag = 1
snow.WindAffectsDrag = true -- snow drifts with global wind
snow.Size = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.2, 0.1), -- slight random size variation
    NumberSequenceKeypoint.new(1, 0.2, 0.1),
})
snow.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.8, 0),
    NumberSequenceKeypoint.new(1, 1),
})
snow.Color = ColorSequence.new(Color3.fromRGB(240, 245, 255))
snow.LightInfluence = 1
snow.RotSpeed = NumberRange.new(-30, 30)
snow.Rotation = NumberRange.new(0, 360)
snow.Parent = snowPart
```

#### Explosion Burst

```lua
-- Explosion uses Emit() for one-shot bursts, not continuous Rate
local explosion = Instance.new("ParticleEmitter")
explosion.Texture = "rbxassetid://6823766871"
explosion.Rate = 0 -- controlled via Emit()
explosion.Lifetime = NumberRange.new(0.3, 0.8)
explosion.Speed = NumberRange.new(20, 50)
explosion.SpreadAngle = Vector2.new(180, 180) -- omnidirectional
explosion.Drag = 5
explosion.Size = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 2),
    NumberSequenceKeypoint.new(0.3, 5),
    NumberSequenceKeypoint.new(1, 0),
})
explosion.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.5, 0.5),
    NumberSequenceKeypoint.new(1, 1),
})
explosion.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 200)),
    ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 130, 0)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 80, 80)),
})
explosion.LightEmission = 1
explosion.Rotation = NumberRange.new(0, 360)
explosion.RotSpeed = NumberRange.new(-100, 100)
explosion.Parent = explosionAttachment

-- Trigger:
explosion:Emit(50)

-- Auto-cleanup after particles die:
task.delay(1, function()
    explosion:Destroy()
end)
```

#### Sword / Weapon Trail Particles

```lua
local trail = Instance.new("ParticleEmitter")
trail.Texture = "rbxassetid://6823766871"
trail.Rate = 60
trail.Lifetime = NumberRange.new(0.15, 0.3)
trail.Speed = NumberRange.new(0, 1)
trail.Size = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(1, 0),
})
trail.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(1, 1),
})
trail.Color = ColorSequence.new(Color3.fromRGB(200, 220, 255))
trail.LightEmission = 1
trail.LockedToPart = false
trail.Parent = swordTipAttachment
```

---

## 2. Beam Effects

A `Beam` renders a textured plane between two `Attachment` instances, following a cubic Bezier curve. Beams are ideal for lasers, energy connections, lightning, and tether lines.

### 2.1 Complete Beam Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `Attachment0` | `Attachment` | nil | Origin point of the beam (first Bezier control point). |
| `Attachment1` | `Attachment` | nil | End point of the beam (fourth Bezier control point). |
| `Texture` | `ContentId` | `""` | Image rendered along the beam length. |
| `Color` | `ColorSequence` | White | Color gradient along beam from Attachment0 to Attachment1. |
| `Transparency` | `NumberSequence` | 0 (opaque) | Transparency gradient along beam length. |
| `Width0` | `float` | 1 | Beam width in studs at Attachment0. |
| `Width1` | `float` | 1 | Beam width in studs at Attachment1. |
| `CurveSize0` | `float` | 0 | Bezier control offset at Attachment0 (studs along facing direction). |
| `CurveSize1` | `float` | 0 | Bezier control offset at Attachment1 (studs along facing direction). |
| `Segments` | `int` | 10 | Number of straight segments composing the beam. Higher = smoother curve. |
| `TextureSpeed` | `float` | 0 | Speed texture scrolls along beam (studs/sec). Positive = 0-to-1 direction. |
| `TextureLength` | `float` | 1 | Length of one texture tile, behavior depends on `TextureMode`. |
| `TextureMode` | `Enum.TextureMode` | `Wrap` | `Wrap` (tiles), `Stretch` (single stretch), `Static` (fixed position). |
| `FaceCamera` | `boolean` | false | Beam always faces the current camera. |
| `LightEmission` | `float` | 0 | 0 = normal blending, 1 = additive blending (glow). |
| `LightInfluence` | `float` | 1 | How much environment lighting affects beam color. |
| `Brightness` | `float` | 1 | Light emission scale when `LightInfluence` < 1. |
| `ZOffset` | `float` | 0 | Render depth offset toward camera (studs). |
| `Enabled` | `boolean` | true | Whether the beam is visible. |

### 2.2 Laser / Energy Beam

```lua
-- Setup: Two Attachments on separate parts or one part
local startAtt = Instance.new("Attachment")
startAtt.Name = "StartAttachment"
startAtt.Parent = blasterPart

local endAtt = Instance.new("Attachment")
endAtt.Name = "EndAttachment"
endAtt.Position = Vector3.new(0, 0, -50) -- 50 studs forward
endAtt.Parent = blasterPart

local laser = Instance.new("Beam")
laser.Attachment0 = startAtt
laser.Attachment1 = endAtt
laser.Texture = "rbxassetid://6060542021" -- laser texture
laser.Color = ColorSequence.new(Color3.fromRGB(255, 47, 137)) -- hot pink
laser.Width0 = 4
laser.Width1 = 4
laser.LightEmission = 0.5
laser.FaceCamera = true
laser.TextureSpeed = 2 -- animated scrolling
laser.Segments = 1 -- straight line for laser
laser.Transparency = NumberSequence.new(0)
laser.Parent = blasterPart
```

### 2.3 Connection / Tether Line

```lua
local tether = Instance.new("Beam")
tether.Attachment0 = objectA:FindFirstChild("TetherPoint") -- Attachment
tether.Attachment1 = objectB:FindFirstChild("TetherPoint")
tether.Width0 = 0.3
tether.Width1 = 0.3
tether.Color = ColorSequence.new(Color3.fromRGB(100, 200, 255))
tether.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.2),
    NumberSequenceKeypoint.new(0.5, 0.5),
    NumberSequenceKeypoint.new(1, 0.2),
})
tether.Segments = 20 -- smooth curve
tether.CurveSize0 = -5 -- sag downward
tether.CurveSize1 = 5  -- creates arc
tether.FaceCamera = true
tether.LightEmission = 0.8
tether.Parent = objectA
```

### 2.4 Lightning Effect with Beams

Lightning requires rapidly changing beam control points to simulate jagged arcs. The community module "Lightning Beams" by Quasiduck (GitHub: `SamyBlue/Lightning-Beams`) is the standard solution.

**Manual approach using multiple beams:**

```lua
-- Lightning between two points using chained beam segments
local function createLightning(startPos, endPos, parent)
    local segmentCount = 8
    local offsetStrength = 4 -- studs of random displacement

    local attachments = {}
    local beams = {}

    for i = 0, segmentCount do
        local att = Instance.new("Attachment")
        local t = i / segmentCount
        local basePos = startPos:Lerp(endPos, t)

        -- Add random offset (except at endpoints)
        if i > 0 and i < segmentCount then
            basePos = basePos + Vector3.new(
                (math.random() - 0.5) * offsetStrength * 2,
                (math.random() - 0.5) * offsetStrength * 2,
                (math.random() - 0.5) * offsetStrength * 2
            )
        end

        att.WorldPosition = basePos
        att.Parent = parent
        table.insert(attachments, att)

        if i > 0 then
            local beam = Instance.new("Beam")
            beam.Attachment0 = attachments[i] -- previous
            beam.Attachment1 = att
            beam.Width0 = 1.5
            beam.Width1 = 1.5
            beam.Segments = 1
            beam.Color = ColorSequence.new(Color3.fromRGB(170, 200, 255))
            beam.LightEmission = 1
            beam.FaceCamera = true
            beam.Transparency = NumberSequence.new(0)
            beam.Parent = parent
            table.insert(beams, beam)
        end
    end

    -- Fade out and cleanup
    task.delay(0.15, function()
        for _, beam in beams do
            beam.Transparency = NumberSequence.new(1)
        end
        task.delay(0.1, function()
            for _, att in attachments do att:Destroy() end
            for _, beam in beams do beam:Destroy() end
        end)
    end)
end
```

**Using the Lightning Beams module (recommended):**
- Install from GitHub: `SamyBlue/Lightning-Beams`
- Uses Perlin noise for smooth, animated arcs
- Client-sided; broadcast via RemoteEvents for multiplayer
- Supports Bezier curves, ColorSequence, thickness control
- Uses PartCache for performance optimization

---

## 3. Trail Effects

A `Trail` draws a textured ribbon between two `Attachment` instances as they move through space. The ribbon fades over its `Lifetime`.

### 3.1 Complete Trail Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `Attachment0` | `Attachment` | nil | First edge of the trail cross-section. |
| `Attachment1` | `Attachment` | nil | Second edge. Distance between attachments = trail width. |
| `Lifetime` | `float` | 2 | How long each trail segment lasts (seconds). Range: 0.01-20. |
| `Texture` | `ContentId` | `""` | Image displayed on the trail surface. |
| `Color` | `ColorSequence` | White | Color gradient over the trail's lifetime. |
| `Transparency` | `NumberSequence` | 0 | Transparency over trail lifetime. |
| `WidthScale` | `NumberSequence` | 1 | Scales trail width over its lifetime (0 to 1 range). |
| `TextureMode` | `Enum.TextureMode` | `Wrap` | `Stretch`, `Wrap`, or `Static`. |
| `TextureLength` | `float` | 1 | Texture tile length, behavior depends on `TextureMode`. |
| `FaceCamera` | `boolean` | false | Trail always faces the camera. |
| `LightEmission` | `float` | 0 | 0 = normal blending, 1 = additive. |
| `LightInfluence` | `float` | 1 | Environmental lighting influence. |
| `Brightness` | `float` | 1 | Light scale when `LightInfluence` < 1. |
| `MinLength` | `float` | 0 | Minimum movement (studs) before a new segment is drawn. |
| `MaxLength` | `float` | 0 | Maximum trail length in studs (0 = unlimited). |
| `Enabled` | `boolean` | true | Whether the trail is drawn. |

### 3.2 Sword Trail Setup

```lua
-- Sword trail: attachments at blade base and tip
local sword = character:FindFirstChild("Sword") -- MeshPart or Model

-- Create attachments at the blade edges
local baseAtt = Instance.new("Attachment")
baseAtt.Name = "TrailAttachment0"
baseAtt.Position = Vector3.new(0, 0, 0) -- blade base
baseAtt.Parent = sword.Handle

local tipAtt = Instance.new("Attachment")
tipAtt.Name = "TrailAttachment1"
tipAtt.Position = Vector3.new(0, 4, 0) -- blade tip (4 studs up)
tipAtt.Parent = sword.Handle

local swordTrail = Instance.new("Trail")
swordTrail.Attachment0 = baseAtt
swordTrail.Attachment1 = tipAtt
swordTrail.Lifetime = 0.3 -- short, snappy trail
swordTrail.FaceCamera = true
swordTrail.LightEmission = 1
swordTrail.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 180, 255)),
})
swordTrail.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.5, 0.3),
    NumberSequenceKeypoint.new(1, 1),
})
swordTrail.WidthScale = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(1, 0.2),
})
swordTrail.MinLength = 0.1 -- avoid drawing when barely moving
swordTrail.Enabled = false -- start disabled, enable during swing
swordTrail.Parent = sword.Handle

-- Toggle during swing animation:
-- swordTrail.Enabled = true  (on AnimationTrack.KeyframeReached "SwingStart")
-- swordTrail.Enabled = false (on AnimationTrack.KeyframeReached "SwingEnd")
```

### 3.3 Character Movement Trail

```lua
-- Trail behind the character during a dash or sprint
local hrp = character:WaitForChild("HumanoidRootPart")

local att0 = Instance.new("Attachment")
att0.Position = Vector3.new(0, -2.5, 0) -- feet level, left
att0.Parent = hrp

local att1 = Instance.new("Attachment")
att1.Position = Vector3.new(0, 2.5, 0) -- head level, right
att1.Parent = hrp

local dashTrail = Instance.new("Trail")
dashTrail.Attachment0 = att0
dashTrail.Attachment1 = att1
dashTrail.Lifetime = 0.5
dashTrail.Color = ColorSequence.new(Color3.fromRGB(100, 150, 255))
dashTrail.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.3),
    NumberSequenceKeypoint.new(1, 1),
})
dashTrail.LightEmission = 0.8
dashTrail.FaceCamera = true
dashTrail.Enabled = false
dashTrail.Parent = hrp

-- Enable during dash:
dashTrail.Enabled = true
task.delay(0.5, function()
    dashTrail.Enabled = false
end)
```

### 3.4 Footprint / Static Trail

```lua
local footprintTrail = Instance.new("Trail")
footprintTrail.Attachment0 = leftFootAtt
footprintTrail.Attachment1 = rightFootAtt
footprintTrail.Lifetime = 5 -- persist for 5 seconds
footprintTrail.TextureMode = Enum.TextureMode.Static -- "stamped" appearance
footprintTrail.Texture = "rbxassetid://YOUR_FOOTPRINT_TEXTURE"
footprintTrail.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.8, 0),
    NumberSequenceKeypoint.new(1, 1), -- fade out at end
})
footprintTrail.Parent = character.HumanoidRootPart
```

---

## 4. Screen Effects & Post-Processing

Post-processing effects modify the final rendered image. They must be parented to either `Lighting` (global, affects all players) or `workspace.CurrentCamera` (local, per-client control). When under `CurrentCamera`, effects are client-only and ideal for dynamic gameplay feedback.

### 4.1 BloomEffect (Glow)

Simulates camera overexposure, making bright areas glow and bleed.

| Property | Type | Description |
|---|---|---|
| `Intensity` | `float` | Additive blending strength. Higher = brighter bloom. Range: 0-1+ |
| `Size` | `float` | Bloom radius in pixels. Larger = wider glow bleed. 0 = no bleed but color adjustment still applies. |
| `Threshold` | `float` | Minimum brightness to bloom. 1 = only pure white blooms. 0 = everything blooms. |
| `Enabled` | `boolean` | Toggle effect on/off. |

```lua
-- Subtle ambient glow
local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.5
bloom.Size = 24
bloom.Threshold = 0.8
bloom.Parent = game.Lighting -- global

-- Dynamic bloom for ability activation (client-side)
local heroBloom = Instance.new("BloomEffect")
heroBloom.Intensity = 0
heroBloom.Size = 40
heroBloom.Threshold = 0.3
heroBloom.Parent = workspace.CurrentCamera

-- Flash bright then fade
local TweenService = game:GetService("TweenService")
TweenService:Create(heroBloom, TweenInfo.new(0.1), {Intensity = 2}):Play()
task.delay(0.1, function()
    TweenService:Create(heroBloom, TweenInfo.new(0.5), {Intensity = 0}):Play()
end)
```

### 4.2 DepthOfFieldEffect (Focus)

Blurs objects outside a focus range, directing player attention.

| Property | Type | Description |
|---|---|---|
| `FocusDistance` | `float` | Distance from camera (studs) where objects are sharpest. |
| `InFocusRadius` | `float` | Studs on each side of `FocusDistance` where no blur is applied. |
| `NearIntensity` | `float` | Blur strength for objects closer than focus range. 0-1. |
| `FarIntensity` | `float` | Blur strength for objects farther than focus range. 0-1. |
| `Enabled` | `boolean` | Toggle effect. |

```lua
-- Shop / inspection focus: blur everything except item at 10 studs
local dof = Instance.new("DepthOfFieldEffect")
dof.FocusDistance = 10
dof.InFocusRadius = 5  -- sharp from 5-15 studs
dof.NearIntensity = 0.5
dof.FarIntensity = 1
dof.Parent = workspace.CurrentCamera

-- Cinematic opening: gradually shift focus
TweenService:Create(dof, TweenInfo.new(2, Enum.EasingStyle.Sine), {
    FocusDistance = 50,
    InFocusRadius = 20,
}):Play()
```

### 4.3 ColorCorrectionEffect (Mood / Tinting)

Adjusts overall color, brightness, contrast, and saturation of the rendered scene.

| Property | Type | Range | Description |
|---|---|---|---|
| `Brightness` | `float` | -1 to 1 | Shifts pixel brightness. -1 = black, 0 = normal, 1 = white. |
| `Contrast` | `float` | -1 to 1+ | Separation between dark and light. Negative = flat, positive = punchy. |
| `Saturation` | `float` | -1 to 1+ | Color intensity. -1 = grayscale, 0 = normal, >0 = vivid. |
| `TintColor` | `Color3` | Color3 | Multiplicative tint applied to all pixels. White = no change. |
| `Enabled` | `boolean` | -- | Toggle effect. |

```lua
-- Spooky desaturated atmosphere
local cc = Instance.new("ColorCorrectionEffect")
cc.Brightness = -0.05
cc.Contrast = 0.15
cc.Saturation = -0.4
cc.TintColor = Color3.fromRGB(200, 210, 255) -- slight blue tint
cc.Parent = game.Lighting

-- Damage red flash (client-side)
local damageCC = Instance.new("ColorCorrectionEffect")
damageCC.TintColor = Color3.fromRGB(255, 255, 255) -- start neutral
damageCC.Parent = workspace.CurrentCamera

local function flashRed()
    damageCC.TintColor = Color3.fromRGB(255, 100, 100)
    damageCC.Brightness = 0.1
    TweenService:Create(damageCC, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {
        TintColor = Color3.fromRGB(255, 255, 255),
        Brightness = 0,
    }):Play()
end

-- Night vision toggle
local function enableNightVision(enable)
    if enable then
        cc.Brightness = 0.15
        cc.Contrast = 0.3
        cc.TintColor = Color3.fromRGB(100, 255, 100)
    else
        cc.Brightness = 0
        cc.Contrast = 0
        cc.TintColor = Color3.fromRGB(255, 255, 255)
    end
end
```

### 4.4 SunRaysEffect (God Rays)

Creates a halo of light rays around the sun. Rays are shaped by objects between the camera and the sun.

| Property | Type | Range | Description |
|---|---|---|---|
| `Intensity` | `float` | 0-1 | Opacity of the sun rays. |
| `Spread` | `float` | 0-1 | How wide the rays spread across the sky. Values outside 0-1 are undefined. |
| `Enabled` | `boolean` | -- | Toggle effect. |

```lua
-- Atmospheric forest lighting
local sunRays = Instance.new("SunRaysEffect")
sunRays.Intensity = 0.15
sunRays.Spread = 0.6
sunRays.Parent = game.Lighting
```

### 4.5 BlurEffect (Transitions / Menus)

Applies Gaussian blur to the entire 3D world view. Only the instance with the greatest `Size` takes priority when multiple exist.

| Property | Type | Description |
|---|---|---|
| `Size` | `float` | Blur radius in pixels. Larger = blurrier. 0 = no blur. |
| `Enabled` | `boolean` | Toggle effect. |

```lua
-- Menu background blur
local menuBlur = Instance.new("BlurEffect")
menuBlur.Size = 0
menuBlur.Parent = workspace.CurrentCamera

local function openMenu()
    menuBlur.Enabled = true
    TweenService:Create(menuBlur, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
        Size = 20
    }):Play()
end

local function closeMenu()
    local tween = TweenService:Create(menuBlur, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
        Size = 0
    })
    tween:Play()
    tween.Completed:Connect(function()
        menuBlur.Enabled = false
    end)
end
```

### 4.6 ColorGradingEffect (Tone Mapping)

Controls how HDR color values map to screen display.

| Property | Type | Description |
|---|---|---|
| `TonemapperPreset` | Enum | `Default` (vivid post-2019) or `Retro` (muted pre-2019 look). |
| `Enabled` | `boolean` | Toggle effect. |

### 4.7 Custom Screen Shake Implementation

Screen shake is not a built-in post-processing effect; it requires manipulating the camera via a LocalScript.

```lua
-- Simple screen shake (LocalScript in StarterPlayerScripts)
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera

local shakeIntensity = 0
local shakeDuration = 0
local shakeTimer = 0

local function startShake(intensity, duration)
    shakeIntensity = intensity
    shakeDuration = duration
    shakeTimer = 0
end

RunService.RenderStepped:Connect(function(dt)
    if shakeTimer < shakeDuration then
        shakeTimer = shakeTimer + dt
        local progress = shakeTimer / shakeDuration
        local currentIntensity = shakeIntensity * (1 - progress) -- linear decay

        local offsetX = (math.random() - 0.5) * 2 * currentIntensity
        local offsetY = (math.random() - 0.5) * 2 * currentIntensity
        local offsetZ = (math.random() - 0.5) * currentIntensity * 0.5

        camera.CFrame = camera.CFrame * CFrame.new(offsetX, offsetY, offsetZ)
            * CFrame.Angles(
                math.rad(offsetY * 2),
                math.rad(offsetX * 2),
                0
            )
    end
end)

-- Usage: startShake(1.5, 0.4) for a moderate hit shake
-- Usage: startShake(4, 0.8) for an explosion
```

**Perlin noise-based shake (smoother):**

```lua
local function startPerlinShake(intensity, duration, roughness)
    roughness = roughness or 5
    local seed = math.random() * 1000
    local startTime = tick()

    local connection
    connection = RunService.RenderStepped:Connect(function(dt)
        local elapsed = tick() - startTime
        if elapsed >= duration then
            connection:Disconnect()
            return
        end

        local decay = 1 - (elapsed / duration)
        local t = elapsed * roughness

        local offsetX = (math.noise(t, seed, 0) * 2) * intensity * decay
        local offsetY = (math.noise(0, t, seed) * 2) * intensity * decay
        local rotZ = math.noise(seed, 0, t) * intensity * decay * 0.5

        camera.CFrame = camera.CFrame
            * CFrame.new(offsetX, offsetY, 0)
            * CFrame.Angles(0, 0, math.rad(rotZ))
    end)
end
```

**Third-person friendly shake using CameraOffset:**

```lua
-- Uses Humanoid.CameraOffset instead of modifying CFrame directly
-- Works consistently in both first-person and third-person
local humanoid = character:WaitForChild("Humanoid")

local function shakeWithOffset(intensity, duration)
    local startTime = tick()
    local seed = math.random() * 1000

    local connection
    connection = RunService.RenderStepped:Connect(function()
        local elapsed = tick() - startTime
        if elapsed >= duration then
            humanoid.CameraOffset = Vector3.zero
            connection:Disconnect()
            return
        end

        local decay = 1 - (elapsed / duration)
        local t = elapsed * 8

        humanoid.CameraOffset = Vector3.new(
            math.noise(t, seed, 0) * intensity * decay,
            math.noise(0, t, seed) * intensity * decay,
            math.noise(seed, 0, t) * intensity * decay * 0.3
        )
    end)
end
```

---

## 5. Programmatic VFX

### 5.1 TweenService for Smooth Animations

`TweenService` interpolates properties over time with configurable easing.

#### TweenInfo Constructor

```lua
TweenInfo.new(
    duration,        -- number: seconds
    easingStyle,     -- Enum.EasingStyle
    easingDirection, -- Enum.EasingDirection (In, Out, InOut)
    repeatCount,     -- int: -1 for infinite
    reverses,        -- boolean: play backward after forward
    delayTime        -- number: seconds before start
)
```

#### All EasingStyle Values

| Name | Description | Best For |
|---|---|---|
| `Linear` | Constant speed, no acceleration | Continuous scrolling, timers |
| `Sine` | Gentle ease, sine wave curve | Subtle UI motion, breathing |
| `Quad` | Quadratic acceleration, slightly sharper than Sine | General purpose easing |
| `Cubic` | Cubic acceleration | Moderate emphasis |
| `Quart` | Quartic, sharper curve | Strong emphasis on start/end |
| `Quint` | Quintic, very sharp curve | Dramatic snap-in/snap-out |
| `Exponential` | Sharpest curve | Extreme acceleration |
| `Circular` | Circular arc, sudden start, gradual stop | Physics-like motion |
| `Back` | Slightly overshoots, then settles | Bouncy UI, playful feel |
| `Bounce` | Bounces multiple times before settling | Impact effects, landing |
| `Elastic` | Rubber band overshoot | Springy UI, exaggerated reactions |

#### EasingDirection Values
- `In` -- Easing at the start
- `Out` -- Easing at the end (most common for "smooth stop")
- `InOut` -- Easing at both ends

#### Tweenable Property Types
`number`, `boolean`, `CFrame`, `Color3`, `UDim`, `UDim2`, `Vector2`, `Vector3`, `Rect`, `Vector2int16`, `EnumItem`

#### VFX Tween Examples

```lua
local TweenService = game:GetService("TweenService")

-- Part growing and fading (impact ring)
local function createImpactRing(position)
    local ring = Instance.new("Part")
    ring.Shape = Enum.PartType.Cylinder
    ring.Size = Vector3.new(0.2, 2, 2)
    ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
    ring.Anchored = true
    ring.CanCollide = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 200, 50)
    ring.Parent = workspace

    local expandTween = TweenService:Create(ring,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            Size = Vector3.new(0.2, 20, 20),
            Transparency = 1,
        }
    )
    expandTween:Play()
    expandTween.Completed:Connect(function()
        ring:Destroy()
    end)
end

-- Pulsing glow (looping aura)
local function createPulsingAura(part)
    local light = Instance.new("PointLight")
    light.Brightness = 1
    light.Range = 10
    light.Color = Color3.fromRGB(100, 150, 255)
    light.Parent = part

    local tween = TweenService:Create(light,
        TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Brightness = 3, Range = 20}
    )
    tween:Play()
    return tween -- caller can :Cancel() to stop
end
```

### 5.2 Procedural Mesh Deformation

Use `TweenService` or `RunService` to animate mesh/part properties for VFX.

```lua
-- Squash and stretch on landing
local function squashStretch(part, intensity, duration)
    local originalSize = part.Size
    intensity = intensity or 0.3

    -- Squash (compress Y, expand XZ)
    local squashTween = TweenService:Create(part,
        TweenInfo.new(duration * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            Size = Vector3.new(
                originalSize.X * (1 + intensity),
                originalSize.Y * (1 - intensity),
                originalSize.Z * (1 + intensity)
            )
        }
    )

    -- Recover (bounce back to normal)
    local recoverTween = TweenService:Create(part,
        TweenInfo.new(duration * 0.7, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
        {Size = originalSize}
    )

    squashTween:Play()
    squashTween.Completed:Connect(function()
        recoverTween:Play()
    end)
end

-- Mesh scale pulse on special ability
local function meshPulse(meshPart)
    local mesh = meshPart:FindFirstChildOfClass("SpecialMesh")
    if not mesh then return end

    local originalScale = mesh.Scale
    TweenService:Create(mesh,
        TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Scale = originalScale * 1.3}
    ):Play()

    task.delay(0.15, function()
        TweenService:Create(mesh,
            TweenInfo.new(0.3, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
            {Scale = originalScale}
        ):Play()
    end)
end
```

### 5.3 Dynamic Lighting Changes

```lua
-- Flash a PointLight for muzzle flare
local function muzzleFlash(attachmentOrPart)
    local light = Instance.new("PointLight")
    light.Brightness = 5
    light.Range = 30
    light.Color = Color3.fromRGB(255, 200, 100)
    light.Parent = attachmentOrPart

    TweenService:Create(light,
        TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Brightness = 0, Range = 0}
    ):Play()

    task.delay(0.2, function()
        light:Destroy()
    end)
end

-- Ambient lighting shift for day-night or event
local function shiftAmbient(color, duration)
    local lighting = game:GetService("Lighting")
    TweenService:Create(lighting,
        TweenInfo.new(duration, Enum.EasingStyle.Sine),
        {
            Ambient = color,
            OutdoorAmbient = color,
        }
    ):Play()
end
```

### 5.4 Hit Effects and Impact Feedback

A complete hit feedback system combines multiple visual cues:

```lua
-- Comprehensive hit feedback module (LocalScript)
local HitFeedback = {}

function HitFeedback.play(hitPosition, damage, isCritical)
    -- 1. Spawn particle burst at hit location
    local att = Instance.new("Attachment")
    att.WorldPosition = hitPosition
    att.Parent = workspace.Terrain

    local hitParticles = Instance.new("ParticleEmitter")
    hitParticles.Rate = 0
    hitParticles.Texture = "rbxassetid://6823766871"
    hitParticles.Lifetime = NumberRange.new(0.2, 0.4)
    hitParticles.Speed = NumberRange.new(10, 25)
    hitParticles.SpreadAngle = Vector2.new(180, 180)
    hitParticles.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, isCritical and 1.5 or 0.8),
        NumberSequenceKeypoint.new(1, 0),
    })
    hitParticles.Color = ColorSequence.new(
        isCritical and Color3.fromRGB(255, 200, 50) or Color3.fromRGB(255, 255, 255)
    )
    hitParticles.LightEmission = 1
    hitParticles.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    hitParticles.Parent = att
    hitParticles:Emit(isCritical and 30 or 15)

    -- 2. Camera shake
    local shakeIntensity = isCritical and 1.5 or 0.5
    -- (call your camera shake function here)

    -- 3. Screen flash
    -- (call flash function - see section 5.6)

    -- Cleanup
    task.delay(1, function()
        att:Destroy()
    end)
end

return HitFeedback
```

### 5.5 Damage Numbers and Floating Text

Damage numbers use either `BillboardGui` (world-space, visible to all nearby) or `ScreenGui` (screen-space, per-client).

#### Method A: BillboardGui (world-space)

```lua
local function showDamageNumber(position, damage, isCritical)
    -- Create a temporary part as adornee
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = nil -- will use WorldPosition-based approach
    billboard.Size = UDim2.new(4, 0, 2, 0)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 100

    -- Attach to terrain at world position
    local att = Instance.new("Attachment")
    att.WorldPosition = position + Vector3.new(
        (math.random() - 0.5) * 2, -- random offset
        1,
        (math.random() - 0.5) * 2
    )
    att.Parent = workspace.Terrain
    billboard.Adornee = att

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = tostring(math.floor(damage))
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.TextColor3 = isCritical
        and Color3.fromRGB(255, 200, 50)
        or Color3.fromRGB(255, 80, 80)
    label.TextStrokeTransparency = 0.5
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.Parent = billboard

    -- Size if critical
    if isCritical then
        billboard.Size = UDim2.new(6, 0, 3, 0)
        label.Text = damage .. "!"
    end

    billboard.Parent = att

    -- Animate: float upward and fade
    local startPos = att.WorldPosition
    local TweenService = game:GetService("TweenService")

    -- Float up
    local floatTween = TweenService:Create(att,
        TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {WorldPosition = startPos + Vector3.new(0, 4, 0)}
    )

    -- Fade out (slight delay)
    task.delay(0.3, function()
        TweenService:Create(label,
            TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {TextTransparency = 1, TextStrokeTransparency = 1}
        ):Play()
    end)

    floatTween:Play()
    floatTween.Completed:Connect(function()
        billboard:Destroy()
        att:Destroy()
    end)
end
```

#### Method B: ScreenGui (screen-space, more control)

```lua
local camera = workspace.CurrentCamera
local playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local damageGui = Instance.new("ScreenGui")
damageGui.Name = "DamageNumbers"
damageGui.IgnoreGuiInset = true
damageGui.Parent = playerGui

local function showScreenDamageNumber(worldPos, damage, numericType)
    -- Convert world position to screen position
    local screenPos, onScreen = camera:WorldToViewportPoint(worldPos)
    if not onScreen then return end

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 100, 0, 50)
    label.Position = UDim2.new(0, screenPos.X - 50 + math.random(-20, 20),
                                0, screenPos.Y - 25 + math.random(-10, 10))
    label.BackgroundTransparency = 1
    label.Text = tostring(math.floor(damage))
    label.Font = Enum.Font.GothamBold
    label.TextSize = numericType == "critical" and 36 or 24
    label.TextStrokeTransparency = 0.3
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.Parent = damageGui

    -- Color by type
    if numericType == "damage" then
        label.TextColor3 = Color3.fromRGB(255, 80, 80)
    elseif numericType == "critical" then
        label.TextColor3 = Color3.fromRGB(255, 200, 50)
        label.Text = damage .. "!"
    elseif numericType == "heal" then
        label.TextColor3 = Color3.fromRGB(80, 255, 80)
        label.Text = "+" .. damage
    end

    local TweenService = game:GetService("TweenService")

    -- Scale in
    label.TextTransparency = 1
    TweenService:Create(label,
        TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {TextTransparency = 0, TextStrokeTransparency = 0.3}
    ):Play()

    -- Float up after brief hold
    task.delay(0.25, function()
        TweenService:Create(label,
            TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {
                Position = label.Position + UDim2.new(0, 0, 0, -40),
                TextTransparency = 1,
                TextStrokeTransparency = 1,
            }
        ):Play()
    end)

    task.delay(0.7, function()
        label:Destroy()
    end)
end
```

### 5.6 Screen Flash on Damage

```lua
-- Red vignette/flash using a ScreenGui frame
local playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local flashGui = Instance.new("ScreenGui")
flashGui.Name = "DamageFlash"
flashGui.IgnoreGuiInset = true
flashGui.DisplayOrder = 100
flashGui.Parent = playerGui

local flashFrame = Instance.new("Frame")
flashFrame.Size = UDim2.new(1, 0, 1, 0)
flashFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
flashFrame.BackgroundTransparency = 1 -- start invisible
flashFrame.BorderSizePixel = 0
flashFrame.Parent = flashGui

local function screenFlash(color, intensity, duration)
    color = color or Color3.fromRGB(255, 0, 0)
    intensity = intensity or 0.4 -- 0 = opaque, 1 = invisible
    duration = duration or 0.3

    flashFrame.BackgroundColor3 = color
    flashFrame.BackgroundTransparency = 1 - intensity

    TweenService:Create(flashFrame,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {BackgroundTransparency = 1}
    ):Play()
end

-- Usage:
-- screenFlash() -- default red damage flash
-- screenFlash(Color3.fromRGB(255, 255, 255), 0.8, 0.1) -- bright white explosion flash
-- screenFlash(Color3.fromRGB(0, 255, 0), 0.3, 0.5) -- green heal flash
```

**Alternative using ColorCorrectionEffect (more cinematic):**

```lua
local damageTint = Instance.new("ColorCorrectionEffect")
damageTint.Parent = workspace.CurrentCamera
damageTint.Enabled = false

local function cinematicDamageFlash()
    damageTint.TintColor = Color3.fromRGB(255, 100, 100)
    damageTint.Brightness = 0.15
    damageTint.Saturation = -0.3
    damageTint.Enabled = true

    TweenService:Create(damageTint,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            TintColor = Color3.fromRGB(255, 255, 255),
            Brightness = 0,
            Saturation = 0,
        }
    ):Play()

    task.delay(0.6, function()
        damageTint.Enabled = false
    end)
end
```

### 5.7 Camera Effects (Shake, Zoom, FOV Punch)

#### FOV Punch (Impact Feel)

```lua
local camera = workspace.CurrentCamera
local defaultFOV = 70

local function fovPunch(amount, duration)
    amount = amount or 10
    duration = duration or 0.3

    -- Quickly widen FOV, then ease back
    camera.FieldOfView = defaultFOV + amount
    TweenService:Create(camera,
        TweenInfo.new(duration, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
        {FieldOfView = defaultFOV}
    ):Play()
end

-- Usage:
-- fovPunch(8, 0.25) -- subtle hit
-- fovPunch(15, 0.4) -- heavy slam
-- fovPunch(-10, 0.5) -- zoom-in for sniper scope effect
```

#### Cinematic Zoom

```lua
local function cinematicZoom(targetFOV, duration)
    TweenService:Create(camera,
        TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        {FieldOfView = targetFOV}
    ):Play()
end

-- Zoom in for dramatic moment
cinematicZoom(30, 1.5)
-- Zoom back out
task.delay(3, function()
    cinematicZoom(70, 1.0)
end)
```

#### Speed Lines / Sprint FOV

```lua
-- Gradually widen FOV during sprint
local humanoid = character:WaitForChild("Humanoid")

humanoid.Running:Connect(function(speed)
    local targetFOV = 70 + (speed / humanoid.WalkSpeed) * 10 -- up to +10 FOV
    TweenService:Create(camera,
        TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {FieldOfView = targetFOV}
    ):Play()
end)
```

#### Combined Impact Feedback

```lua
-- Full impact feedback: shake + flash + FOV punch + particles
local function fullImpactFeedback(hitPosition, damage, isCritical)
    local intensity = isCritical and 1.5 or 0.7

    -- Camera shake (Perlin-based)
    startPerlinShake(intensity, 0.3, 8)

    -- FOV punch
    fovPunch(intensity * 5, 0.25)

    -- Screen flash
    if isCritical then
        screenFlash(Color3.fromRGB(255, 200, 50), 0.3, 0.2)
    else
        screenFlash(Color3.fromRGB(255, 50, 50), 0.2, 0.15)
    end

    -- Damage number
    showScreenDamageNumber(hitPosition, damage, isCritical and "critical" or "damage")

    -- Hit particles (at world position)
    HitFeedback.play(hitPosition, damage, isCritical)
end
```

---

## 6. Best Practices

### 6.1 Particle Pooling and Reuse

Creating and destroying `ParticleEmitter` instances rapidly causes garbage collection pressure. Pool them instead.

```lua
local ParticlePool = {}
ParticlePool.__index = ParticlePool

function ParticlePool.new(template, poolSize)
    local self = setmetatable({}, ParticlePool)
    self.pool = {}
    self.template = template

    for i = 1, poolSize do
        local emitter = template:Clone()
        emitter.Enabled = false
        emitter.Rate = 0
        emitter.Parent = workspace.Terrain -- park somewhere
        table.insert(self.pool, {emitter = emitter, inUse = false})
    end

    return self
end

function ParticlePool:get()
    for _, entry in self.pool do
        if not entry.inUse then
            entry.inUse = true
            return entry.emitter
        end
    end
    -- Pool exhausted: recycle oldest or return nil
    warn("ParticlePool exhausted")
    return nil
end

function ParticlePool:release(emitter)
    for _, entry in self.pool do
        if entry.emitter == emitter then
            entry.inUse = false
            emitter.Enabled = false
            emitter:Clear()
            return
        end
    end
end

-- Usage:
-- local explosionPool = ParticlePool.new(explosionTemplate, 20)
-- local emitter = explosionPool:get()
-- emitter.Parent = targetAttachment
-- emitter:Emit(30)
-- task.delay(1, function() explosionPool:release(emitter) end)
```

### 6.2 LOD (Level of Detail) for Effects

Roblox automatically throttles particle rates based on graphics quality and camera distance. You can supplement this with your own LOD system.

```lua
-- Distance-based LOD for particles
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera

local function updateParticleLOD(emitters, baseRates)
    RunService.Heartbeat:Connect(function()
        local camPos = camera.CFrame.Position
        for i, emitter in emitters do
            local dist = (emitter.Parent.Position - camPos).Magnitude
            local lodScale
            if dist < 50 then
                lodScale = 1.0   -- full quality
            elseif dist < 150 then
                lodScale = 0.5   -- half rate
            elseif dist < 300 then
                lodScale = 0.2   -- minimal
            else
                lodScale = 0     -- disable
            end
            emitter.Rate = baseRates[i] * lodScale
            emitter.Enabled = lodScale > 0
        end
    end)
end

-- Adapt to graphics quality level
local function getQualityScale()
    local qualityLevel = UserSettings().GameSettings.SavedQualityLevel.Value
    if qualityLevel == 0 then
        return 0.5 -- automatic mode, assume medium
    end
    return math.clamp(qualityLevel / 10, 0.1, 1)
end

local function applyQualityScaling(emitter, baseRate)
    emitter.Rate = baseRate * getQualityScale()
end
```

### 6.3 When to Use Particles vs Mesh Animations

| Use Case | Use Particles | Use Mesh/Tween Animation |
|---|---|---|
| Fire, smoke, fog, dust | Yes | No |
| Sparkles, magic aura | Yes | No |
| Explosion debris (few pieces) | No | Yes (tween individual parts) |
| Shockwave ring | No | Yes (cylinder part + tween) |
| Slash arc | Maybe (trail) | Yes (mesh + tween for precise shape) |
| Blood/liquid splash | Yes | No |
| Laser beam | No | Use Beam instance |
| Sword trail | No | Use Trail instance |
| Character afterimage | No | Yes (clone mesh, tween transparency) |
| UI sparkle | No | Use UI tween or UIParticle module |

**Decision criteria:**
- **Particles** when you need many small, random, organic elements
- **Meshes/Tweens** when you need precise shapes, timing, or control
- **Beams** for continuous lines between two points
- **Trails** for motion ribbons behind moving objects

### 6.4 Memory and GPU Considerations

**GPU Fill Rate (the primary particle bottleneck):**
- Each particle draws a textured quad on screen
- Larger particles cover more pixels = more GPU work
- Overlapping transparent particles multiply the overdraw
- Keep particle `Size` as small as visually acceptable
- Use `Transparency` to fade particles early rather than keeping large opaque particles

**Memory:**
- Each ParticleEmitter instance uses memory even when not emitting
- Flipbook textures (especially `Grid8x8`) consume significant texture memory
- Destroy unused emitters rather than just disabling them for long periods
- Pool and reuse emitters for frequently-created effects

**CPU:**
- Particle simulation runs on the client CPU
- `Rate * Lifetime` = active particles per emitter
- Keep total active particles across all emitters under ~5,000 on mobile
- `Acceleration`, `Drag`, and `WindAffectsDrag` add per-particle physics cost
- `LockedToPart = true` is cheaper than `false` for moving emitters

**Rendering pipeline:**
- Roblox auto-throttles particle rendering at lower graphics quality
- Particles beyond ~800 studs from camera are progressively culled
- The engine enforces a ~16,000 particle hard cap across all visible emitters

### 6.5 Balancing Visual Quality with Performance on Mobile

| Strategy | Implementation |
|---|---|
| **Scale Rate by quality level** | `emitter.Rate = baseRate * (qualityLevel / 10)` |
| **Reduce particle count per burst** | `emitter:Emit(baseCount * qualityScale)` |
| **Shrink particle size** | Smaller particles = less fill-rate cost |
| **Shorter lifetimes** | Fewer active particles at any time |
| **Disable non-essential effects** | Skip ambient particles on low quality |
| **Use simpler textures** | Smaller resolution (64x64 or 128x128) for mobile |
| **Avoid flipbooks on mobile** | Engine may disable them anyway on low memory |
| **Limit simultaneous emitters** | Cap to 3-5 active burst emitters on mobile |
| **Use LOD distance culling** | Disable effects beyond 100 studs on mobile |
| **Replace particles with static meshes** | A neon-material mesh can suggest fire/glow cheaply |

**Detecting device capability:**

```lua
-- Approximate device tier detection
local function getDeviceTier()
    local qualityLevel = UserSettings().GameSettings.SavedQualityLevel.Value
    local isMobile = game:GetService("UserInputService").TouchEnabled
        and not game:GetService("UserInputService").KeyboardEnabled

    if isMobile then
        return "low"
    elseif qualityLevel >= 7 then
        return "high"
    elseif qualityLevel >= 4 then
        return "medium"
    else
        return "low"
    end
end

-- Apply tier-based VFX settings
local tier = getDeviceTier()
local VFX_CONFIG = {
    low = {
        particleRateMultiplier = 0.3,
        maxBurstParticles = 10,
        enableAmbientParticles = false,
        enablePostProcessing = false,
        maxSimultaneousEmitters = 3,
    },
    medium = {
        particleRateMultiplier = 0.6,
        maxBurstParticles = 25,
        enableAmbientParticles = true,
        enablePostProcessing = true,
        maxSimultaneousEmitters = 8,
    },
    high = {
        particleRateMultiplier = 1.0,
        maxBurstParticles = 50,
        enableAmbientParticles = true,
        enablePostProcessing = true,
        maxSimultaneousEmitters = 20,
    },
}

local config = VFX_CONFIG[tier]
```

### 6.6 VFX Architecture Pattern

For production games, centralize VFX through a module:

```lua
-- ReplicatedStorage/Modules/VFXManager.lua
local VFXManager = {}

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

-- Pre-made emitter templates stored in ReplicatedStorage
local templates = game.ReplicatedStorage:WaitForChild("VFXTemplates")

function VFXManager.playAtPosition(effectName, position, overrides)
    local template = templates:FindFirstChild(effectName)
    if not template then
        warn("VFX template not found: " .. effectName)
        return
    end

    local att = Instance.new("Attachment")
    att.WorldPosition = position
    att.Parent = workspace.Terrain

    -- Clone all particle emitters from template
    for _, child in template:GetChildren() do
        if child:IsA("ParticleEmitter") then
            local emitter = child:Clone()
            -- Apply overrides
            if overrides then
                for prop, val in overrides do
                    emitter[prop] = val
                end
            end
            emitter.Parent = att
            emitter:Emit(emitter:GetAttribute("BurstCount") or 20)
        end
    end

    -- Auto-cleanup based on longest lifetime
    local maxLifetime = 2
    for _, emitter in att:GetChildren() do
        if emitter:IsA("ParticleEmitter") then
            maxLifetime = math.max(maxLifetime, emitter.Lifetime.Max)
        end
    end
    Debris:AddItem(att, maxLifetime + 0.5)
end

function VFXManager.playOnPart(effectName, part, duration)
    local template = templates:FindFirstChild(effectName)
    if not template then return end

    local emitters = {}
    for _, child in template:GetChildren() do
        if child:IsA("ParticleEmitter") then
            local emitter = child:Clone()
            emitter.Parent = part
            table.insert(emitters, emitter)
        end
    end

    if duration then
        task.delay(duration, function()
            for _, emitter in emitters do
                emitter.Enabled = false
            end
            -- Wait for particles to die, then cleanup
            task.delay(3, function()
                for _, emitter in emitters do
                    emitter:Destroy()
                end
            end)
        end)
    end

    return emitters
end

return VFXManager
```

### 6.7 Server vs Client VFX

| Concern | Server-Side VFX | Client-Side VFX |
|---|---|---|
| **Visibility** | All players see it automatically | Must broadcast via RemoteEvent |
| **Performance** | Wastes server resources | Distributed across clients |
| **Latency** | Delayed by network ping | Instant response |
| **Recommendation** | Avoid for visual-only effects | Always preferred for VFX |

**Pattern: Server broadcasts position, clients render VFX locally.**

```lua
-- Server Script (handles game logic)
local VFXRemote = game.ReplicatedStorage.Remotes.PlayVFX

local function onPlayerAttack(player, hitPosition, damage)
    -- Server handles damage logic...

    -- Broadcast VFX to all clients
    VFXRemote:FireAllClients("Explosion", hitPosition, {isCritical = damage > 50})
end

-- LocalScript (handles rendering)
local VFXManager = require(game.ReplicatedStorage.Modules.VFXManager)

VFXRemote.OnClientEvent:Connect(function(effectName, position, data)
    VFXManager.playAtPosition(effectName, position, data)
end)
```

---

## Quick Reference: Common Property Value Ranges

| Property | Subtle Effect | Moderate | Intense |
|---|---|---|---|
| ParticleEmitter.Rate | 5-15 | 30-60 | 100-200 |
| ParticleEmitter.Lifetime | 0.5-1.0 | 1.0-3.0 | 3.0-10.0 |
| ParticleEmitter.Speed | 1-3 | 5-15 | 20-60 |
| ParticleEmitter.Size | 0.2-0.5 | 1-3 | 5-10 |
| ParticleEmitter.Drag | 0-1 | 2-5 | 8-15 |
| Beam.Segments | 1-3 | 8-12 | 20-40 |
| Trail.Lifetime | 0.1-0.3 | 0.5-1.0 | 2.0-5.0 |
| BloomEffect.Threshold | 0.8-1.0 | 0.5-0.8 | 0-0.3 |
| BlurEffect.Size | 1-5 | 10-20 | 24-56 |
| Camera shake intensity | 0.2-0.5 | 0.5-1.5 | 2.0-4.0 |
| FOV punch | 3-5 degrees | 8-12 degrees | 15-25 degrees |

---

## Sources

- [ParticleEmitter API Reference](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter)
- [Particle Emitters Guide](https://create.roblox.com/docs/effects/particle-emitters)
- [Beam API Reference](https://create.roblox.com/docs/reference/engine/classes/Beam)
- [Trail API Reference](https://create.roblox.com/docs/reference/engine/classes/Trail)
- [Trail Creation Guide](https://create.roblox.com/docs/effects/trails)
- [NumberSequence Documentation](https://create.roblox.com/docs/reference/engine/datatypes/NumberSequence)
- [ColorSequence Documentation](https://create.roblox.com/docs/reference/engine/datatypes/ColorSequence)
- [Post-Processing Effects Guide](https://create.roblox.com/docs/environment/post-processing-effects)
- [BloomEffect API](https://create.roblox.com/docs/reference/engine/classes/BloomEffect)
- [BlurEffect API](https://create.roblox.com/docs/reference/engine/classes/BlurEffect)
- [DepthOfFieldEffect API](https://create.roblox.com/docs/reference/engine/classes/DepthOfFieldEffect)
- [ColorCorrectionEffect API](https://create.roblox.com/docs/reference/engine/classes/ColorCorrectionEffect)
- [SunRaysEffect API](https://create.roblox.com/docs/reference/engine/classes/SunRaysEffect)
- [TweenService API](https://create.roblox.com/docs/reference/engine/classes/TweenService)
- [EasingStyle Enum](https://create.roblox.com/docs/reference/engine/enums/EasingStyle)
- [Laser Traps with Beams Tutorial](https://create.roblox.com/docs/tutorials/use-case-tutorials/vfx/laser-traps-with-beams)
- [Lightning Beams Module](https://devforum.roblox.com/t/effect-v11-lightning-beams-seamless-smooth-and-procedurally-animated-with-beam-like-properties/843534)
- [VFX Scripting Guide](https://devforum.roblox.com/t/full-beginners-guide-on-scripting-animefighting-vfxvisual-effects-part-1/1610853)
- [Damage Indication System](https://devforum.roblox.com/t/how-to-implement-a-damage-indication-system/483161)
- [CameraShakeUpdated Module](https://devforum.roblox.com/t/camerashakeupdated-simple-camerascreen-shaking-module/3621709)
- [Particle Performance Discussion](https://devforum.roblox.com/t/does-the-particleemitter-rate-have-a-significant-affect-on-performance/3006334)
- [VFX Optimization at Low Graphics](https://devforum.roblox.com/t/how-to-optimize-vfx-and-retain-quality-at-low-graphics/2804870)
- [Particle LOD Rate Throttle](https://devforum.roblox.com/t/bypassing-particle-lod-rate-throttle/2446042)
- [Campfire Particle Tutorial](https://devforum.roblox.com/t/using-particles-to-make-a-campfire/1750488)
- [Advanced Particle Tutorial](https://devforum.roblox.com/t/advanced-particle-tutorial/19165)
- [Particle Emitter Shape Announcement](https://devforum.roblox.com/t/new-procedural-particle-emitter-shapes/1517642)
