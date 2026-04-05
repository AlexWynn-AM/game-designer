# Visual Design, Art Styles & Lighting in Roblox

> Comprehensive reference guide for AI agents building Roblox games.

---

## Table of Contents

1. [Art Style Approaches](#1-art-style-approaches)
2. [Materials & Textures](#2-materials--textures)
3. [Lighting System](#3-lighting-system)
4. [Terrain & Environment](#4-terrain--environment)
5. [Camera Systems](#5-camera-systems)

---

## 1. Art Style Approaches

### 1.1 Low-Poly Stylized (Dominant Roblox Aesthetic)

The low-poly stylized approach is the most successful and widely used visual style on Roblox. Top games like Adopt Me!, Brookhaven RP, Tower of Hell, and Blox Fruits all use optimized, stylized low-poly environments that are efficient yet visually appealing.

**Why low-poly dominates on Roblox:**

- **Performance**: Roblox targets a massive range of devices, from high-end PCs to low-end mobile phones. Low-poly models keep triangle counts small, reducing GPU load and ensuring stable frame rates across all hardware.
- **Aesthetic cohesion**: The Roblox avatar system is inherently stylized and blocky. Low-poly environments complement the character art rather than creating a jarring mismatch.
- **Fast iteration**: Simpler geometry means faster build times, allowing rapid prototyping and map expansion.
- **Broad appeal**: The clean, colorful look appeals to Roblox's young and diverse audience.

**Key techniques:**

- **Flat colors and gradients**: Use `SmoothPlastic` material with bold, saturated `BasePart.Color` values. Avoid noisy textures; let color do the work.
- **Simplified geometry**: Keep models under 500-2000 triangles for props. Use basic Part primitives (Block, Cylinder, Sphere, Wedge) combined with Unions or imported low-poly MeshParts.
- **"Bake and fake" method**: Project high-resolution detail onto low-poly meshes using normal maps via `SurfaceAppearance.NormalMap`, retaining visual richness while keeping geometry minimal.
- **Consistent silhouettes**: Focus on clean, readable shapes. Objects should be identifiable from a distance by silhouette alone.
- **Material as accent**: Use materials like `Enum.Material.SmoothPlastic` as a base and selectively apply materials like `Wood`, `Concrete`, or `Grass` only where surface texture adds essential readability.

**Recommended materials for low-poly**: `SmoothPlastic` (clean, cartoon-like surfaces), `Plastic` (subtle texture grain), `Neon` (accent lighting and UI elements).

### 1.2 Realistic / PBR Approaches

Use realistic/PBR when building showcase environments, horror games (like Doors), simulators aiming for immersion, or narrative-driven experiences where atmosphere is critical.

**When to use PBR:**

- Horror and atmospheric games where surface detail drives immersion
- Showcase/portfolio environments
- Games targeting older audiences (16+) on higher-end hardware
- Specific hero assets (vehicles, weapons) that need material fidelity even in otherwise stylized games

**Implementation approach:**

```
MeshPart
  └── SurfaceAppearance
        ColorMap = "rbxassetid://XXXXX"     -- Albedo/diffuse texture
        NormalMap = "rbxassetid://XXXXX"     -- Surface detail bumps
        RoughnessMap = "rbxassetid://XXXXX"  -- Glossy (0) to matte (1)
        MetalnessMap = "rbxassetid://XXXXX"  -- Non-metal (0) to metal (1)
```

**PBR best practices:**

- Base material values on physical characteristics, not specific lighting conditions
- For metalness, use binary values: `0.0` (non-metal) or `1.0` (metal). Partial values are only for uncommon surfaces like satin.
- Increase roughness by approximately 0.1 from your intended value for consistent Fresnel effects under varying lighting.
- Keep texture seams hidden, especially on tiling materials.
- Use the `MaterialVariant` system for tiling PBR materials on standard Parts; reserve `SurfaceAppearance` for unique UV-mapped meshes.
- Set `Lighting.LightingStyle` to `Realistic` and `Lighting.EnvironmentSpecularScale` near `1` to properly showcase PBR metals and reflections.

**Performance caution**: PBR textures consume significantly more memory than flat-color approaches. Use them strategically on hero assets rather than blanketing an entire map. See texture resolution guidelines in Section 2.6.

### 1.3 Cartoon / Cel-Shaded Looks

True cel-shading requires workarounds since Roblox does not expose custom shader pipelines to developers.

**Technique 1 -- Fog-based cel shading (lighting hack):**

This exploits HDR behavior in the lighting pipeline:

```lua
-- Remove any Atmosphere instance first (Fog settings conflict with Atmosphere)
local Lighting = game:GetService("Lighting")

Lighting.FogStart = 100000
Lighting.FogEnd = 100000
Lighting.FogColor = Color3.new(250000, 250000, 250000) -- Vary +/- 50000 for different intensities

-- Adjustable intensity function
local function setCelShadeIntensity(intensity)
    local mult = intensity * 5998
    Lighting.FogStart = 100000
    Lighting.FogEnd = 100000
    Lighting.FogColor = Color3.new(mult, mult, mult)
end
```

- Works best with `SmoothPlastic` or `Plastic` materials
- Does NOT work reliably across all graphics APIs (Vulkan, OpenGL, Metal)
- Can produce a black screen on some mobile devices
- Works better with Part-based maps than terrain-based maps

**Technique 2 -- Outline effects for cartoon style:**

Create visible black outlines around objects to simulate a hand-drawn cartoon look:

- **ForceField method**: Duplicate the mesh, apply `Enum.Material.ForceField` with a black color to the duplicate, and scale it slightly larger than the original. The ForceField material produces an inherent outline effect.
- **Scaled duplicate method**: Duplicate an object, make the duplicate slightly larger (e.g., scale 1.02x), set its color to black and material to `SmoothPlastic`, then place the original inside. This creates a visible black border.
- **ViewportFrame method**: Render a scene within a ViewportFrame to gain more control over the rendering pipeline.

**Technique 3 -- Flat-color art style (achievable natively):**

The most reliable "cartoon" look on Roblox uses flat, saturated colors without complex textures:

- Set all parts to `Enum.Material.SmoothPlastic`
- Use bold, saturated colors from a limited palette
- Set `Lighting.LightingStyle = "Soft"` for flatter, more diffused shadows
- Reduce `Lighting.EnvironmentDiffuseScale` and `EnvironmentSpecularScale` to minimize environmental lighting complexity
- Use `ColorCorrectionEffect` with increased `Saturation` (e.g., 0.2-0.4) for vivid colors

### 1.4 Pixel Art / Retro Aesthetics in 3D Space

**ViewportFrame pixelation technique:**

The primary method for achieving retro pixelation in Roblox:

1. Attach a Part to the player's camera
2. Add a `SurfaceGui` with a `ViewportFrame` child to that Part
3. Set the ViewportFrame's `CurrentCamera` to match the player's camera
4. Clone relevant workspace content into the ViewportFrame
5. Control pixelation via the SurfaceGui's `CanvasSize` property -- lower values create more pixelation (e.g., `Vector2.new(320, 240)` for a retro 320x240 look)

**Limitations**: ViewportFrames do not support ForceFields, skyboxes, or some lighting effects. Use `BackgroundColor3` as a skybox substitute.

**Voxel aesthetic approach:**

- Use MagicaVoxel or similar tools to create voxel-based assets and export as MeshParts
- Keep all parts on a strict grid alignment (1x1x1 or 2x2x2 stud grid)
- Use only `Enum.Material.SmoothPlastic` with a limited color palette (16-32 colors max)
- Apply `ColorGradingEffect` with `TonemapperPreset = Retro` for the pre-2019 Roblox look with reduced saturation

**ImageLabel pixel art display:**

For flat pixel art on surfaces:

```lua
local imageLabel = Instance.new("ImageLabel")
imageLabel.Image = "rbxassetid://XXXXX"
imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated  -- Prevents bilinear smoothing
imageLabel.ScaleType = Enum.ScaleType.Stretch
```

### 1.5 Color Theory for Game Environments

**The color wheel fundamentals:**

- **Primary colors**: Red, Yellow, Blue
- **Secondary colors**: Green, Orange, Purple (mixing two primaries)
- **Tertiary colors**: Yellow-Green, Blue-Green, Blue-Purple, Red-Purple, Red-Orange, Yellow-Orange

**Color harmony schemes:**

| Scheme | Definition | Best For |
|---|---|---|
| **Complementary** | Opposite colors on the wheel (red/green, blue/orange) | High contrast, drawing attention, action scenes, UI highlights |
| **Analogous** | Adjacent colors (blue, blue-green, green) | Natural, harmonious environments; peaceful areas; nature scenes |
| **Triadic** | Three evenly-spaced colors (red, yellow, blue) | Vibrant, balanced scenes; playful/cartoon environments |

**Warm vs. cool contrast:**

- **Warm colors** (red, orange, yellow): Energy, danger, intimacy, urgency. Use for lava, fire, interiors, combat zones, UI warnings.
- **Cool colors** (blue, green, purple): Calm, distance, mystery, tranquility. Use for water, forests, night scenes, safe zones.
- **Warm/cool juxtaposition**: The most powerful environmental contrast. Example: warm interior lamplight against cool moonlit exteriors. This naturally guides player attention toward warm areas.

**The 60/30/10 rule:**

- **60%** dominant/base color (walls, floors, terrain)
- **30%** secondary color (furniture, foliage, secondary structures)
- **10%** accent color (interactive objects, UI elements, collectibles)

**Practical Roblox application:**

- Stick to 2-4 core colors per zone/biome
- Use `Color3.fromHSV()` for systematic palette generation -- keep hue consistent, vary saturation and value for depth
- Test palettes under multiple lighting conditions; colors shift dramatically between `ClockTime = 12` (noon) and `ClockTime = 0` (midnight)
- Use `ColorCorrectionEffect.TintColor` to unify disparate color palettes across zones
- A snowy biome might use analogous cool colors (blues and purples) with tertiary warm accents (yellow-orange torchlight) for contrast

**Saturation guidelines:**

- Full saturation for cartoon/stylized games
- Reduced saturation (desaturated palette) for horror, realism, or moody atmospheres
- Use `ColorCorrectionEffect.Saturation` (range -1 to 1+) to globally adjust; -0.3 to -0.5 creates a desaturated horror feel

### 1.6 Visual Design of Top Roblox Games

**Adopt Me! (Pet simulation / Social)**

- **Style**: Bright, cheerful, low-poly with rounded shapes
- **Palette**: Saturated pastels -- pinks, light blues, mint greens, warm yellows
- **Materials**: Primarily `SmoothPlastic` with minimal texture complexity
- **Key choices**: Maximum readability for a young audience; pets and items use simple, cute geometry with bold outlines of color; environment is secondary to collectible appeal
- **Performance priority**: Extremely optimized for mobile; minimal part counts, instanced models

**Blox Fruits (Action RPG / Anime-inspired)**

- **Style**: Semi-stylized with anime/manga influence (One Piece inspiration)
- **Palette**: Rich, saturated colors organized by island biomes -- each area has a distinct hue identity
- **Materials**: Mix of `SmoothPlastic` and terrain materials; ability VFX use `Neon`, `ForceField`, and `ParticleEmitter` systems
- **Key choices**: Visual clarity for combat -- enemy silhouettes, attack indicators, and fruit powers use high contrast; environments are broad and open with clear sight lines

**Brookhaven RP (Social simulation / Roleplay)**

- **Style**: Clean, blocky suburban aesthetic; Sims-like environment
- **Palette**: Neutral, realistic tones -- whites, grays, greens, browns for architecture; accent colors for vehicles and customization
- **Materials**: Mix of `Brick`, `Concrete`, `Wood`, `SmoothPlastic`, `Glass`
- **Key choices**: Heavy focus on customizable assets (houses, cars, outfits); visual design serves social expression rather than atmosphere; environments are functional backdrops for player-driven stories

**Doors (Horror / Roguelike)**

- **Style**: Dark, atmospheric with limited visibility; hotel corridors as the core visual motif
- **Palette**: Very desaturated -- deep browns, blacks, muted reds, sickly yellows from dim lighting
- **Lighting approach**: `Lighting.LightingStyle = "Realistic"` with very low `Brightness`, dark `Ambient` and `OutdoorAmbient` colors; heavy use of `SpotLight` and `PointLight` with `Shadows = true` for dramatic cast shadows
- **Key choices**:
  - Narrow corridors with limited sightlines create claustrophobia
  - Flickering lights via scripted `PointLight.Brightness` oscillation
  - `ColorCorrectionEffect` with reduced saturation and slight warm tint
  - `DepthOfFieldEffect` to blur distant objects, heightening uncertainty
  - Minimal use of `Neon` material for critical interactive elements (guiding the player)
  - Environmental storytelling through scattered props (skeletons, broken furniture, notes)

---

## 2. Materials & Textures

### 2.1 Roblox Material System (Enum.Material)

Every `BasePart` has a `Material` property accepting an `Enum.Material` value. Materials affect both visual appearance and physical properties (friction, density).

**Complete Enum.Material list (48 values):**

| Category | Material | Enum Value | Visual Character |
|---|---|---|---|
| **Synthetic** | `Plastic` | 256 | Default; subtle surface grain |
| | `SmoothPlastic` | 272 | Clean, flat surface; ideal for stylized art |
| | `Neon` | 288 | Self-illuminating; fullbright rendering; triggers bloom |
| | `ForceField` | 1584 | Animated energy field with outline effect |
| **Wood** | `Wood` | 512 | Natural wood grain |
| | `WoodPlanks` | 528 | Plank pattern with visible seams |
| **Stone/Rock** | `Marble` | 784 | Polished stone with veining |
| | `Basalt` | 788 | Dark volcanic rock |
| | `Slate` | 800 | Layered sedimentary stone |
| | `CrackedLava` | 804 | Glowing cracked volcanic surface |
| | `Concrete` | 816 | Gray poured concrete |
| | `Limestone` | 820 | Light sedimentary rock |
| | `Granite` | 832 | Speckled igneous rock |
| | `Pavement` | 836 | Flat paved surface |
| | `Brick` | 848 | Red/brown brick pattern |
| | `Pebble` | 864 | Small rounded stones |
| | `Cobblestone` | 880 | Irregular fitted stones |
| | `Rock` | 896 | Natural rough rock |
| | `Sandstone` | 912 | Light sandy stone |
| **Metal** | `CorrodedMetal` | 1040 | Rusted, weathered metal |
| | `DiamondPlate` | 1056 | Industrial tread plate |
| | `Foil` | 1072 | Thin reflective metal |
| | `Metal` | 1088 | Clean brushed metal |
| **Natural** | `Grass` | 1280 | Short grass texture |
| | `LeafyGrass` | 1284 | Taller, more detailed grass |
| | `Sand` | 1296 | Granular sand surface |
| | `Fabric` | 1312 | Woven cloth texture |
| | `Snow` | 1328 | White snow surface |
| | `Mud` | 1344 | Wet earth |
| | `Ground` | 1360 | Packed dirt |
| | `Asphalt` | 1376 | Dark road surface |
| | `Salt` | 1392 | Crystalline white surface |
| **Ice/Glass** | `Ice` | 1536 | Smooth frozen surface |
| | `Glacier` | 1552 | Dense blue ice |
| | `Glass` | 1568 | Transparent/reflective glass |
| **Special** | `Air` | 1792 | Invisible (terrain only) |
| | `Water` | 2048 | Animated water (terrain only) |
| **New (2024)** | `Cardboard` | 2304 | Brown corrugated cardboard |
| | `Carpet` | 2305 | Soft floor covering |
| | `CeramicTiles` | 2306 | Glazed tile pattern |
| | `ClayRoofTiles` | 2307 | Terracotta roof tiles |
| | `RoofShingles` | 2308 | Asphalt shingle pattern |
| | `Leather` | 2309 | Animal hide texture |
| | `Plaster` | 2310 | Smooth wall plaster |
| | `Rubber` | 2311 | Matte rubber surface |

**Setting material in code:**

```lua
local part = Instance.new("Part")
part.Material = Enum.Material.SmoothPlastic
part.Color = Color3.fromRGB(120, 180, 255)
part.Parent = workspace
```

### 2.2 Custom Materials with MaterialVariant

`MaterialVariant` instances extend the built-in material system with custom PBR textures that tile across surfaces. They must be parented to `MaterialService`.

**Creating a MaterialVariant:**

```lua
local materialVariant = Instance.new("MaterialVariant")
materialVariant.Name = "CustomBrick"
materialVariant.BaseMaterial = Enum.Material.Brick  -- Category this variant belongs to
materialVariant.StudsPerTile = 8                    -- Texture scale (larger = bigger pattern)

-- Texture maps (Asset IDs)
materialVariant.ColorMap = "rbxassetid://XXXXX"          -- Albedo/diffuse
materialVariant.NormalMap = "rbxassetid://XXXXX"          -- Bump detail
materialVariant.RoughnessMap = "rbxassetid://XXXXX"       -- Surface smoothness
materialVariant.MetalnessMap = "rbxassetid://XXXXX"       -- Metal vs non-metal

-- Emissive properties
materialVariant.EmissiveMaskContent = "rbxassetid://XXXXX"  -- Grayscale glow mask
materialVariant.EmissiveStrength = 1.0                       -- Glow intensity multiplier
materialVariant.EmissiveTint = Color3.fromRGB(255, 200, 100) -- Glow color

materialVariant.Parent = game:GetService("MaterialService")
```

**MaterialVariant properties reference:**

| Property | Type | Description |
|---|---|---|
| `BaseMaterial` | `Enum.Material` | The built-in material this variant overrides |
| `ColorMap` / `ColorMapContent` | `string` / `Content` | Albedo/diffuse texture asset |
| `NormalMap` / `NormalMapContent` | `string` / `Content` | Tangent-space normal map (OpenGL format) |
| `MetalnessMap` / `MetalnessMapContent` | `string` / `Content` | Grayscale metal vs non-metal |
| `RoughnessMap` / `RoughnessMapContent` | `string` / `Content` | Grayscale smooth-to-rough |
| `EmissiveMaskContent` | `Content` | Grayscale emissive glow mask |
| `EmissiveStrength` | `number` | Multiplier for emissive intensity |
| `EmissiveTint` | `Color3` | Color tint applied to emissive areas |
| `StudsPerTile` | `number` | Scale of texture tiling (higher = larger pattern) |
| `MaterialPattern` | `Enum.MaterialPattern` | Controls tiling method |
| `AlphaMode` | `Enum.AlphaMode` | How ColorMap alpha channel is interpreted |
| `CustomPhysicalProperties` | `PhysicalProperties` | Optional physics override |

**Applying MaterialVariants:**

```lua
-- Method 1: Override globally (all Brick parts become CustomBrick)
-- Set the MaterialVariant name in MaterialService to match the BaseMaterial

-- Method 2: Apply to specific parts
part.Material = Enum.Material.Brick
part.MaterialVariant = "CustomBrick"  -- References MaterialVariant.Name
```

**Free PBR texture sources**: ambientCG (CC0 licensed) provides color, normal, roughness, and ambient occlusion maps ready for use in Roblox.

### 2.3 SurfaceAppearance for PBR Textures

`SurfaceAppearance` applies PBR textures to individual `MeshPart` instances using UV mapping. Unlike `MaterialVariant` (which tiles), `SurfaceAppearance` maps textures precisely to mesh UVs.

**Properties reference:**

| Property | Type | Description |
|---|---|---|
| `ColorMap` | `string` (Asset ID) | Albedo/diffuse texture; RGB = color, Alpha = transparency |
| `NormalMap` | `string` (Asset ID) | Tangent-space normal map (OpenGL format only); flat = RGB(127, 127, 255) |
| `RoughnessMap` | `string` (Asset ID) | Grayscale: 0 = glossy mirror, 1 = fully matte |
| `MetalnessMap` | `string` (Asset ID) | Grayscale: 0 = non-metal, 1 = metal |
| `AlphaMode` | `Enum.AlphaMode` | Controls transparency behavior (see below) |
| `Color` | `Color3` | Tint multiplier applied to ColorMap |

**AlphaMode options:**

| Mode | Behavior |
|---|---|
| `Overlay` (default) | Transparent areas reveal the underlying MeshPart color |
| `Opaque` | Ignores alpha channel entirely; full opacity |
| `Transparency` | Removes mesh geometry based on alpha. Set `MeshPart.Transparency = 0` for opaque objects, `>= 0.02` for semi-transparent |
| `TintMask` | Alpha controls blend between tinted and untinted ColorMap; tinting strongest where alpha is visible |

**Usage:**

```lua
local meshPart = workspace.MyMesh
local sa = Instance.new("SurfaceAppearance")
sa.ColorMap = "rbxassetid://123456"
sa.NormalMap = "rbxassetid://234567"
sa.RoughnessMap = "rbxassetid://345678"
sa.MetalnessMap = "rbxassetid://456789"
sa.AlphaMode = Enum.AlphaMode.Opaque
sa.Parent = meshPart
```

**Key differences from MaterialVariant:**

| Aspect | MaterialVariant | SurfaceAppearance |
|---|---|---|
| **Target** | Any `BasePart` (Part, MeshPart, Union) | `MeshPart` only |
| **Mapping** | Tiling via `StudsPerTile` | UV-mapped to mesh |
| **Scope** | Can override globally via MaterialService | Per-instance only |
| **Use case** | Repeating surfaces (walls, floors, terrain) | Unique assets (characters, props, vehicles) |
| **Emissive** | Supports `EmissiveMask` | No emissive support (use Neon material overlay) |

### 2.4 Texture and Decal Application

**Decal vs Texture:**

| Feature | `Decal` | `Texture` |
|---|---|---|
| **Behavior** | Stretches single image across the face | Repeats/tiles image across the face |
| **Scaling** | Scales when part is resized | Repeats when part is resized |
| **Use case** | Signs, posters, unique markings | Floor tiles, wallpaper, brick patterns |

Both are children of `BasePart` and use the `Face` property (`Enum.NormalId`: Top, Bottom, Front, Back, Left, Right) to specify which surface they appear on.

**Common properties:**

```lua
-- Decal
local decal = Instance.new("Decal")
decal.Texture = "rbxassetid://XXXXX"
decal.Face = Enum.NormalId.Front
decal.Color3 = Color3.new(1, 1, 1)      -- Tint color
decal.Transparency = 0                    -- 0 = opaque, 1 = invisible
decal.ZIndex = 1                          -- Layer order for overlapping decals
decal.Parent = part

-- Texture (repeating)
local texture = Instance.new("Texture")
texture.Texture = "rbxassetid://XXXXX"
texture.Face = Enum.NormalId.Top
texture.StudsPerTileU = 4                 -- Horizontal repeat frequency
texture.StudsPerTileV = 4                 -- Vertical repeat frequency
texture.OffsetStudsU = 0                  -- Horizontal offset
texture.OffsetStudsV = 0                  -- Vertical offset
texture.Parent = part
```

**SurfaceGui for advanced surface rendering:**

For interactive or dynamic surface content (screens, billboards, HUD elements on parts):

```lua
local surfaceGui = Instance.new("SurfaceGui")
surfaceGui.Face = Enum.NormalId.Front
surfaceGui.LightInfluence = 0  -- 0 = not affected by lighting (always readable)
                                -- 1 = fully affected by scene lighting
surfaceGui.Parent = part
```

### 2.5 MeshPart vs Union for Custom Geometry

**MeshPart (recommended for complex/optimized geometry):**

- Created in external tools (Blender, Maya, 3ds Max) and imported as `.fbx` or `.obj`
- Full control over vertex count, UV layout, and normal direction
- Supports `SurfaceAppearance` for PBR textures
- Reusable: identical `MeshId` references share GPU memory (instancing)
- Supports LOD (Level of Detail) through `RenderFidelity` property:
  - `Enum.RenderFidelity.Automatic` -- engine chooses LOD based on distance
  - `Enum.RenderFidelity.Precise` -- always render full detail
  - `Enum.RenderFidelity.Performance` -- always use simplified collision mesh for rendering
- Collision via `CollisionFidelity`:
  - `Enum.CollisionFidelity.Default` -- convex decomposition
  - `Enum.CollisionFidelity.Hull` -- single convex hull (cheapest)
  - `Enum.CollisionFidelity.PreciseConvexDecomposition` -- most accurate
  - `Enum.CollisionFidelity.Box` -- bounding box (fastest)

**Union (UnionOperation) for in-Studio prototyping:**

- Created by combining Parts in Studio using Solid Modeling (Union, Negate, Intersect, Separate)
- No external tools required
- Less controllable vertex counts -- complex unions can generate excessive geometry
- Cannot apply `SurfaceAppearance`
- Higher memory overhead per instance than MeshParts
- As of 2025, improved CSG APIs (`GeometryService`) enable runtime boolean operations

**Best practice recommendation:**

| Scenario | Use |
|---|---|
| Final production assets | `MeshPart` (optimized in Blender) |
| Rapid prototyping / blockout | `Union` or primitive `Part` composition |
| Runtime-generated geometry | `GeometryService` CSG APIs |
| Simple shapes | Primitive `Part` (always cheapest) |
| Reused assets (trees, rocks, furniture) | `MeshPart` with shared `MeshId` |

**Consolidation tip**: Merge dozens of small Parts into a single Union or MeshPart to reduce instance count. Each separate instance carries CPU overhead in the data model. A building made of 200 Parts should be consolidated into a handful of MeshParts or Unions.

### 2.6 Texture Resolution and Memory Best Practices

**Resolution guidelines by object size:**

| Object Size | Recommended Resolution | Memory Impact |
|---|---|---|
| Small props (1-2 studs) | 256x256 | ~256 KB |
| Medium objects (6-8 studs) | 512x512 | ~1 MB |
| Large/hero objects (15+ studs) | 1024x1024 | ~4 MB |
| Maximum supported | 1024x1024 | Roblox cap |

**Rules of thumb:**

- Use **powers of two** for texture dimensions (128, 256, 512, 1024) for efficient GPU compression and mipmapping
- Keep individual texture files under **1 MB after compression**
- Limit textures per mesh to **2-3** to reduce draw calls
- Use **texture atlases** to combine smaller textures into a single 1024x1024 image, minimizing texture swaps
- Monitor texture memory via **Shift+F3** in Roblox Studio (performance stats overlay)
- For `MaterialVariant.StudsPerTile`, larger values create larger patterns with less visible repetition; start at 4-8 and adjust
- Reuse textures across assets wherever possible -- identical `AssetId` references share GPU memory

**Format recommendations:**

- **PNG** for textures needing alpha transparency
- **JPEG** for opaque color maps (smaller file size)
- Normal maps must be **tangent-space, OpenGL format** (green channel pointing up)

---

## 3. Lighting System

### 3.1 Lighting Technology / Style Options

As of the Unified Lighting update (mid-2025), Roblox replaced the old `Lighting.Technology` property with two new properties:

**`Lighting.LightingStyle`** (Enum):

| Value | Description | Use Case |
|---|---|---|
| `Realistic` | High-fidelity lighting with detailed shadows, per-pixel local lighting, specular highlights, approximate global illumination | Horror, showcases, immersive sims, PBR environments |
| `Soft` | Flatter lighting with diffused shadows and lower contrast; classic Roblox aesthetic | Cartoon, stylized, low-poly, casual games |

**`Lighting.PrioritizeLightingQuality`** (boolean):

| Value | Behavior |
|---|---|
| `true` | Preserves lighting quality first; reduces draw distance when GPU-constrained |
| `false` | Reduces lighting quality first to maintain draw distance and other rendering |

**Migration from legacy Technology:**

| Old Technology | New Mapping |
|---|---|
| `Future` | `Realistic` + `PrioritizeLightingQuality = true` |
| `ShadowMap` | `Soft` + `PrioritizeLightingQuality = true` |
| `Voxel` | `Soft` + `PrioritizeLightingQuality = false` |
| `Compatibility` | Deprecated / auto-mapped |

**Performance notes:**

- `Realistic` produces approximately 30% higher GPU load than `Soft`
- `Soft` with `PrioritizeLightingQuality = false` is the most performant option
- For mobile-first games, prefer `Soft` style
- Note: Players on lower graphics quality settings may see `Soft` even if you set `Realistic`

### 3.2 Core Lighting Properties

**`Lighting` service properties:**

```lua
local Lighting = game:GetService("Lighting")

-- Style (replaces old Technology)
Lighting.LightingStyle = Enum.LightingStyle.Realistic
Lighting.PrioritizeLightingQuality = true

-- Time of day
Lighting.ClockTime = 14.5              -- 0-24 numeric (14.5 = 2:30 PM)
Lighting.TimeOfDay = "14:30:00"        -- String format (equivalent)
Lighting.GeographicLatitude = 41.7     -- Affects sun/moon arc angle

-- Ambient light
Lighting.Ambient = Color3.fromRGB(50, 50, 60)        -- Universal ambient (indoor + outdoor)
Lighting.OutdoorAmbient = Color3.fromRGB(80, 90, 100) -- Outdoor-only ambient; ignored if GlobalShadows=false
Lighting.Brightness = 2                                -- Sun/moon intensity (default 1)
Lighting.ExposureCompensation = 0                      -- Exposure adjustment (-5 to 5 range useful)

-- Color shifts
Lighting.ColorShift_Top = Color3.fromRGB(255, 240, 220)    -- Tint on sun-facing surfaces
Lighting.ColorShift_Bottom = Color3.fromRGB(50, 50, 80)    -- Tint on shadow-facing surfaces

-- Environment reflections
Lighting.EnvironmentDiffuseScale = 1    -- 0-1: ambient light from environment (default 0)
Lighting.EnvironmentSpecularScale = 1   -- 0-1: specular reflections from environment (crucial for metals)

-- Shadows
Lighting.GlobalShadows = true           -- Enable/disable shadow rendering
Lighting.ShadowSoftness = 0.5          -- 0 = hard edges, 1 = soft blur (Realistic mode only)
```

**Important notes:**

- When `GlobalShadows = false`, there is no distinction between indoor and outdoor areas; `OutdoorAmbient` is ignored and `Ambient` applies everywhere.
- `EnvironmentSpecularScale` near 1 is essential for realistic metal reflections. Set this high for PBR workflows.
- `ExposureCompensation` applies a global exposure offset. Negative values darken the scene (good for horror); positive values brighten it.

### 3.3 Atmosphere Instance

The `Atmosphere` object (child of `Lighting`) controls volumetric haze, fog, and atmospheric scattering.

```lua
local atmosphere = Instance.new("Atmosphere")
atmosphere.Density = 0.3        -- 0 = clear, higher = more fog/particles (default 0.395)
atmosphere.Offset = 0.25        -- 0-1: controls horizon silhouette vs blending (default 0)
atmosphere.Color = Color3.fromRGB(200, 210, 230)   -- Haze color near camera
atmosphere.Decay = Color3.fromRGB(120, 100, 140)   -- Haze color away from sun
atmosphere.Glare = 0.5          -- 0-1: sun glare intensity (requires Haze > 0)
atmosphere.Haze = 1.5           -- Controls haze visibility above horizon and into distance
atmosphere.Parent = Lighting
```

**Property details:**

| Property | Type | Range | Effect |
|---|---|---|---|
| `Density` | `number` | 0+ | Particle density; higher values obstruct player's view like thick fog |
| `Offset` | `number` | 0-1 | Higher = stronger horizon silhouette; lower = smoother blending of distant objects |
| `Color` | `Color3` | -- | Haze color. Combine with high `Haze` value to see effect clearly |
| `Decay` | `Color3` | -- | Color shift away from the sun direction. Requires `Haze > 0` and `Glare > 0` |
| `Glare` | `number` | 0-1+ | Sun glare halo. Requires `Haze > 0` |
| `Haze` | `number` | 0+ | Overall haze intensity. Values 0-3 are typical |

**Atmosphere presets:**

```lua
-- Clear daytime
atmosphere.Density = 0.2
atmosphere.Offset = 0.25
atmosphere.Color = Color3.fromRGB(200, 215, 235)
atmosphere.Decay = Color3.fromRGB(180, 170, 200)
atmosphere.Glare = 0.2
atmosphere.Haze = 0.5

-- Foggy/mysterious
atmosphere.Density = 0.8
atmosphere.Offset = 0.0
atmosphere.Color = Color3.fromRGB(180, 180, 190)
atmosphere.Decay = Color3.fromRGB(150, 150, 160)
atmosphere.Glare = 0.0
atmosphere.Haze = 2.5

-- Golden sunset
atmosphere.Density = 0.35
atmosphere.Offset = 0.5
atmosphere.Color = Color3.fromRGB(255, 180, 100)
atmosphere.Decay = Color3.fromRGB(200, 100, 50)
atmosphere.Glare = 0.8
atmosphere.Haze = 2.0
```

**Important**: `Atmosphere` conflicts with legacy `Lighting.FogStart`/`FogEnd`/`FogColor` properties. If an `Atmosphere` instance is present, the fog properties are overridden. Remove `Atmosphere` to use legacy fog.

### 3.4 Sky and Skybox Setup

The `Sky` object (child of `Lighting`) defines the skybox using six cube-map images.

**Sky properties:**

```lua
local sky = Instance.new("Sky")
sky.SkyboxBk = "rbxassetid://XXXXX"  -- Back face
sky.SkyboxDn = "rbxassetid://XXXXX"  -- Down face
sky.SkyboxFt = "rbxassetid://XXXXX"  -- Front face
sky.SkyboxLf = "rbxassetid://XXXXX"  -- Left face
sky.SkyboxRt = "rbxassetid://XXXXX"  -- Right face
sky.SkyboxUp = "rbxassetid://XXXXX"  -- Up face

-- Celestial bodies
sky.CelestialBodiesShown = true   -- Show/hide sun, moon, stars
sky.StarCount = 3000              -- Number of stars visible at night
sky.MoonAngularSize = 11          -- Angular diameter of the moon
sky.SunAngularSize = 21           -- Angular diameter of the sun
sky.MoonTextureId = ""            -- Custom moon texture
sky.SunTextureId = ""             -- Custom sun texture

sky.Parent = Lighting
```

**Skybox creation tips:**

- All six images must be seamless along edges when "folded" into a cube
- Import images to Roblox first, then reference their Asset IDs
- Tools like **Blockade Labs Skybox AI** can generate seamless skybox sets
- Skybox resolution: 1024x1024 per face is typical; higher resolutions increase memory
- The sun, moon, and stars dynamically appear based on `Lighting.ClockTime`/`TimeOfDay`

### 3.5 Local Light Sources

Three local light types emit light from `BasePart` or `Attachment` parents.

**PointLight** -- Emits light spherically from a single point:

```lua
local pointLight = Instance.new("PointLight")
pointLight.Brightness = 1        -- Light intensity (default 1)
pointLight.Color = Color3.fromRGB(255, 240, 200)  -- Warm white
pointLight.Range = 16            -- Illumination radius in studs (default 16)
pointLight.Shadows = true        -- Cast shadows (default false; performance cost)
pointLight.Enabled = true
pointLight.Parent = part          -- Or an Attachment
```

**SpotLight** -- Emits a directional cone of light:

```lua
local spotLight = Instance.new("SpotLight")
spotLight.Brightness = 1
spotLight.Color = Color3.fromRGB(255, 255, 255)
spotLight.Range = 24             -- How far the cone extends
spotLight.Angle = 45             -- Cone angle from apex (0-180; 180 = hemisphere)
spotLight.Face = Enum.NormalId.Bottom  -- Direction light emits from parent part
spotLight.Shadows = true
spotLight.Parent = part
```

**SurfaceLight** -- Emits light from a face of a part (ideal for screens, panels, fluorescent fixtures):

```lua
local surfaceLight = Instance.new("SurfaceLight")
surfaceLight.Brightness = 0.5
surfaceLight.Color = Color3.fromRGB(200, 220, 255)  -- Cool white/blue
surfaceLight.Range = 16
surfaceLight.Angle = 90          -- 0 = perpendicular to face, 180 = parallel spread
surfaceLight.Face = Enum.NormalId.Front
surfaceLight.Shadows = false     -- Usually disabled for ambient fill lights
surfaceLight.Parent = part
```

**Shared Light class properties:**

| Property | Type | Default | Description |
|---|---|---|---|
| `Brightness` | `number` | 1 | Intensity of emitted light |
| `Color` | `Color3` | (1,1,1) white | Color of emitted light |
| `Enabled` | `boolean` | true | Toggle light on/off |
| `Shadows` | `boolean` | false | Cast shadows (significant performance cost) |

**Performance tip**: Enable `Shadows` sparingly. Each shadow-casting light adds significant GPU overhead. Use 2-4 shadow-casting lights per visible area maximum. Use non-shadow lights as fill.

### 3.6 Post-Processing Effects

All post-processing effects can be parented to either `Lighting` (affects all players) or `Camera` (per-player control).

#### ColorCorrectionEffect

Adjusts global color grading:

```lua
local cc = Instance.new("ColorCorrectionEffect")
cc.Brightness = 0        -- -1 (black) to 1 (white); default 0
cc.Contrast = 0          -- Negative = flatter, Positive = more contrast; default 0
cc.Saturation = 0        -- -1 (grayscale) to 1+ (vivid); default 0
cc.TintColor = Color3.fromRGB(255, 255, 255)  -- RGB tint multiplier; default white
cc.Enabled = true
cc.Parent = Lighting
```

**Use cases:**

- Horror: `Brightness = -0.05`, `Contrast = 0.1`, `Saturation = -0.4`, `TintColor = Color3.fromRGB(200, 200, 220)` (desaturated, slightly cool)
- Warm sunset: `TintColor = Color3.fromRGB(255, 230, 200)`, `Saturation = 0.15`
- Cartoon vibrant: `Saturation = 0.3`, `Contrast = 0.15`

#### ColorGradingEffect

Controls tonemapping:

```lua
local cg = Instance.new("ColorGradingEffect")
cg.TonemapperPreset = Enum.TonemapperPreset.Default  -- Post-2019 vivid look
-- OR
cg.TonemapperPreset = Enum.TonemapperPreset.Retro    -- Pre-2019 desaturated look
cg.Parent = Lighting
```

#### BloomEffect

Creates light bleed/glow around bright areas:

```lua
local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.5     -- Glow intensity (how much bright areas bleed)
bloom.Size = 24           -- Radius of bloom in pixels
bloom.Threshold = 0.8     -- Minimum brightness to trigger bloom (0-1+)
bloom.Enabled = true
bloom.Parent = Lighting
```

**Interaction with Neon material**: Parts using `Enum.Material.Neon` are fullbright (unaffected by shadows). At graphics quality > 7, they naturally trigger bloom. Use `BloomEffect.Threshold` to control how easily Neon parts glow: lower threshold = more glow.

#### DepthOfFieldEffect

Blurs objects outside a focal range:

```lua
local dof = Instance.new("DepthOfFieldEffect")
dof.FocusDistance = 20      -- Distance from camera to focal point (studs); range 0.05-200
dof.InFocusRadius = 10      -- Radius around FocusDistance with no blur
dof.FarIntensity = 0.75     -- Blur intensity for far objects (0-1)
dof.NearIntensity = 0.5     -- Blur intensity for near objects (0-1)
dof.Enabled = true
dof.Parent = Lighting
```

**Use cases:**

- Cinematic cutscene focus: `FocusDistance = 15`, `InFocusRadius = 5`, `FarIntensity = 1`, `NearIntensity = 0.75`
- Subtle background blur: `FocusDistance = 50`, `InFocusRadius = 30`, `FarIntensity = 0.3`, `NearIntensity = 0`
- Menu/dialogue focus: Tween `FocusDistance` to the NPC's distance, keep `InFocusRadius` small

#### SunRaysEffect

Creates god-ray streaks from the sun, blocked by geometry:

```lua
local sunRays = Instance.new("SunRaysEffect")
sunRays.Intensity = 0.25    -- Ray opacity (0-1; default 0.25)
sunRays.Spread = 1           -- How wide rays fan out (0 = sharp needles, higher = soft glow)
sunRays.Enabled = true
sunRays.Parent = Lighting
```

Objects between the camera and the sun naturally occlude rays, creating realistic light-shaft silhouettes.

#### BlurEffect

Full-screen Gaussian blur:

```lua
local blur = Instance.new("BlurEffect")
blur.Size = 10              -- Blur radius in pixels (0-56)
blur.Enabled = true
blur.Parent = Lighting       -- Or Camera for per-player
```

**Common use**: Tween `blur.Size` from 0 to 24 when opening a menu/pause screen, then back to 0 on close.

### 3.7 Time of Day Systems

**Properties controlling time:**

```lua
Lighting.ClockTime = 14      -- Numeric: 0 (midnight) to 24 (midnight), 12 = noon
Lighting.TimeOfDay = "14:00:00"  -- String: 24-hour format "HH:MM:SS"
```

`ClockTime` is preferred for scripting because it is a simple number. `TimeOfDay` is a string requiring formatting.

**Basic day/night cycle (server-side):**

```lua
-- ServerScriptService/DayNightCycle (Script)
local Lighting = game:GetService("Lighting")

local MINUTES_PER_DAY = 12  -- Real-time minutes for one full in-game day

while true do
    -- Increment time: 24 hours / (MINUTES_PER_DAY * 60 seconds) per second
    local increment = 24 / (MINUTES_PER_DAY * 60)
    Lighting.ClockTime = (Lighting.ClockTime + increment) % 24
    task.wait(1)
end
```

**Smoother cycle:**

```lua
-- Smoother with smaller steps and shorter waits
while true do
    Lighting.ClockTime = (Lighting.ClockTime + 0.001) % 24
    task.wait(0.05)  -- 20 updates per second
end
```

**Dynamic lighting adjustments with time of day:**

```lua
local Lighting = game:GetService("Lighting")

local function updateLightingForTime()
    local t = Lighting.ClockTime

    if t >= 6 and t < 18 then
        -- Daytime
        Lighting.Ambient = Color3.fromRGB(40, 40, 50)
        Lighting.OutdoorAmbient = Color3.fromRGB(100, 110, 120)
        Lighting.Brightness = 2
    elseif t >= 18 and t < 20 then
        -- Sunset
        Lighting.Ambient = Color3.fromRGB(60, 40, 30)
        Lighting.OutdoorAmbient = Color3.fromRGB(180, 120, 60)
        Lighting.Brightness = 1.5
    else
        -- Night
        Lighting.Ambient = Color3.fromRGB(20, 20, 40)
        Lighting.OutdoorAmbient = Color3.fromRGB(30, 30, 60)
        Lighting.Brightness = 0.5
    end
end

Lighting:GetPropertyChangedSignal("ClockTime"):Connect(updateLightingForTime)
```

**Server vs client**: Place day/night scripts in `ServerScriptService` so all players see synchronized time. Use `Lighting:GetPropertyChangedSignal("ClockTime")` on the client for reactive visual updates.

### 3.8 Neon Material for Self-Illumination

The `Neon` material (`Enum.Material.Neon`) makes parts render as fullbright (unaffected by scene lighting and shadows).

**Key behaviors:**

- Neon parts are rendered **without shadows** -- they appear the same brightness regardless of whether they are in shadow or sunlight
- At graphics quality level > 7, Neon parts trigger the **bloom threshold**, creating a visible glow halo
- Glow intensity is controlled by **HSV Value** of the part's Color:
  ```lua
  part.Material = Enum.Material.Neon
  part.Color = Color3.fromHSV(0.6, 0.8, 1.0)  -- V=1.0: maximum glow
  part.Color = Color3.fromHSV(0.6, 0.8, 0.3)  -- V=0.3: dim, minimal glow
  ```
- **HDR color trick** for decals/textures: Setting Color3 values above 255 makes channels glow:
  ```lua
  decal.Color3 = Color3.fromRGB(900, 900, 900)  -- Intense white glow
  decal.Color3 = Color3.fromRGB(2000, 0, 0)     -- Intense red glow
  ```

**Emissive textures (newer approach):**

As of 2025, `MaterialVariant` and `SurfaceAppearance` support emissive maps:

```lua
-- MaterialVariant with emissive
materialVariant.EmissiveMaskContent = "rbxassetid://XXXXX"  -- Grayscale: white = glow
materialVariant.EmissiveStrength = 2.0                       -- Intensity multiplier
materialVariant.EmissiveTint = Color3.fromRGB(0, 200, 255)   -- Glow color
```

**Limitations of Neon:**

- Cannot control glow radius or intensity directly (only via HSV Value and BloomEffect)
- Does not work on parts with `SpecialMesh` applied (use MeshPart instead)
- The glow effect is camera-relative (bloom), not actual light emission -- Neon parts do NOT illuminate nearby surfaces
- For actual light emission, combine Neon material with a `PointLight` or `SpotLight` child

**Common Neon patterns:**

```lua
-- Glowing strip/accent light
local strip = Instance.new("Part")
strip.Size = Vector3.new(10, 0.2, 0.2)
strip.Material = Enum.Material.Neon
strip.Color = Color3.fromRGB(0, 180, 255)  -- Cyan glow
strip.Parent = workspace

-- Add actual light emission
local light = Instance.new("PointLight")
light.Color = strip.Color
light.Brightness = 1
light.Range = 12
light.Parent = strip
```

---

## 4. Terrain & Environment

### 4.1 Roblox Terrain System

Roblox terrain uses a voxel grid with 4x4x4 stud cells, supporting smooth organic landscapes that would be impractical to build with Parts.

**Terrain materials (23 available):**

| Category | Materials |
|---|---|
| **Vegetation** | Grass, LeafyGrass |
| **Earth** | Sand, Mud, Ground, Salt |
| **Rock** | Rock, Basalt, Limestone, Sandstone, Slate, Glacier |
| **Ice/Snow** | Ice, Snow |
| **Urban** | Asphalt, Concrete, Brick, Cobblestone, Pavement, WoodPlanks |
| **Special** | CrackedLava, Water, Air (empty) |

**Terrain editor tools:**

| Tool | Description |
|---|---|
| **Draw** | Paints terrain material in 3D space |
| **Sculpt** | Adds/removes terrain volume |
| **Smooth** | Softens sharp edges between terrain features |
| **Flatten** | Creates flat planes at a target height |
| **Paint** | Changes material without altering geometry |
| **Region** | Select, copy, paste, delete terrain regions |

Brush shapes: Sphere, Box, Cylinder. Brush size: 1-64 studs.

**Procedural terrain generation:**

The built-in Generate tool creates biomes across a selected region:

- Biome types: `Arctic`, `Dunes`, `Canyons`, `Mountains`, `Hills`, `Plains`, `Lavascape`, `Marsh`, `Water`
- Seed value controls procedural variation

**Heightmap import:**

- Accepts images up to 4096x4096 pixels (.png or .jpg)
- Brighter pixels = higher terrain elevation
- Optional colormap image assigns materials based on color

**Scripting terrain:**

```lua
local terrain = workspace.Terrain

-- Fill a block region with material
terrain:FillBlock(
    CFrame.new(0, 10, 0),       -- Center position
    Vector3.new(100, 20, 100),   -- Size
    Enum.Material.Grass           -- Material
)

-- Fill a sphere
terrain:FillBall(
    Vector3.new(50, 5, 50),      -- Center
    20,                           -- Radius
    Enum.Material.Rock
)

-- Fill a cylinder
terrain:FillCylinder(
    CFrame.new(0, 0, 0),         -- CFrame of center
    30,                           -- Height
    15,                           -- Radius
    Enum.Material.Sand
)

-- Fill a wedge
terrain:FillWedge(
    CFrame.new(0, 0, 0),         -- CFrame
    Vector3.new(20, 10, 20),     -- Size
    Enum.Material.Rock
)

-- Read/write terrain voxels
local materials, occupancies = terrain:ReadVoxels(
    Region3.new(Vector3.new(0,0,0), Vector3.new(64,64,64)),
    4  -- Resolution (must be 4)
)
-- materials and occupancies are 3D arrays

terrain:WriteVoxels(region, 4, materials, occupancies)

-- Clear all terrain
terrain:Clear()
```

### 4.2 Water Rendering

Terrain water is a special material with built-in wave animation, reflections, refraction, and underwater fog.

**Water customization properties (on `workspace.Terrain`):**

```lua
local terrain = workspace.Terrain

terrain.WaterColor = Color3.fromRGB(0, 100, 170)    -- Overall water hue
terrain.WaterReflectance = 0.5                        -- Sky reflection (0 = none, 1 = full mirror)
terrain.WaterTransparency = 0.7                       -- Clarity (0 = opaque, 1 = crystal clear)
terrain.WaterWaveSize = 0.5                           -- Wave magnitude (0 = flat, 1 = large waves)
terrain.WaterWaveSpeed = 10                           -- Animation speed (0 = still, 100 = turbulent)
```

**Preset examples:**

```lua
-- Tropical ocean
terrain.WaterColor = Color3.fromRGB(0, 150, 200)
terrain.WaterTransparency = 0.9
terrain.WaterReflectance = 0.6
terrain.WaterWaveSize = 0.3
terrain.WaterWaveSpeed = 8

-- Murky swamp
terrain.WaterColor = Color3.fromRGB(40, 60, 30)
terrain.WaterTransparency = 0.15
terrain.WaterReflectance = 0.1
terrain.WaterWaveSize = 0.05
terrain.WaterWaveSpeed = 2

-- Frozen lake (minimal waves)
terrain.WaterColor = Color3.fromRGB(100, 140, 180)
terrain.WaterTransparency = 0.5
terrain.WaterReflectance = 0.8
terrain.WaterWaveSize = 0.01
terrain.WaterWaveSpeed = 1
```

**Underwater behavior:**

- When the camera submerges, an automatic underwater fog is applied using `WaterColor` as the fog color and `WaterTransparency` controlling visibility distance
- Underwater fog **overrides** `Atmosphere` settings -- this is a known limitation
- For custom underwater effects, consider disabling terrain water and using Part-based water with scripted fog transitions

**Part-based water alternative:**

For more control (e.g., rivers, waterfalls, puddles), use transparent Parts with custom materials:

```lua
local waterSurface = Instance.new("Part")
waterSurface.Size = Vector3.new(100, 0.5, 100)
waterSurface.Material = Enum.Material.Glass
waterSurface.Color = Color3.fromRGB(0, 120, 200)
waterSurface.Transparency = 0.5
waterSurface.CanCollide = false
waterSurface.Parent = workspace
```

### 4.3 Fog and Atmospheric Effects

**Atmosphere-based fog** (preferred modern approach):

Use the `Atmosphere` instance (see Section 3.3). Increase `Density` for thicker fog, adjust `Color` for mood.

**Legacy fog properties** (on Lighting; overridden by Atmosphere):

```lua
Lighting.FogStart = 50       -- Distance from camera where fog begins (studs)
Lighting.FogEnd = 300        -- Distance where fog is fully opaque
Lighting.FogColor = Color3.fromRGB(180, 180, 200)  -- Fog color
```

**Dynamic fog for gameplay:**

```lua
-- Gradually increase fog density for a horror sequence
local TweenService = game:GetService("TweenService")
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")

TweenService:Create(atmosphere, TweenInfo.new(5, Enum.EasingStyle.Sine), {
    Density = 0.9,
    Haze = 3.0,
}):Play()
```

**Clouds instance** (child of `workspace.Terrain`):

```lua
local clouds = Instance.new("Clouds")
clouds.Cover = 0.6           -- 0 (sparse) to 1 (full cover)
clouds.Density = 0.5         -- 0 (translucent) to 1 (thick/dark)
clouds.Color = Color3.fromRGB(255, 255, 255)  -- Cloud color
clouds.Enabled = true
clouds.Parent = workspace.Terrain
```

Clouds are volumetric (3D with depth), respond to lighting in real-time, and drift slowly across the sky.

**Cloud presets:**

```lua
-- Partly cloudy
clouds.Cover = 0.4
clouds.Density = 0.3
clouds.Color = Color3.fromRGB(255, 255, 255)

-- Stormy overcast
clouds.Cover = 0.95
clouds.Density = 0.8
clouds.Color = Color3.fromRGB(120, 120, 130)

-- Alien atmosphere
clouds.Cover = 0.7
clouds.Density = 0.6
clouds.Color = Color3.fromRGB(200, 150, 255)
```

### 4.4 Skybox Creation

See Section 3.4 for the `Sky` object API. Additional guidance:

**Generating skybox images:**

1. **AI generation**: Tools like Blockade Labs Skybox AI produce seamless six-face cube maps from text prompts
2. **HDRI conversion**: Convert HDRI panoramas to cube map faces using tools like `cmftStudio` or online converters
3. **Manual painting**: Create in Photoshop/GIMP as a cross-shaped cube map unfold, then split into six faces
4. **In-game photography**: Use high-FOV screenshots from games/3D tools and convert to cube maps

**Dynamic skybox swapping:**

```lua
-- Switch skybox (e.g., for entering a different dimension)
local sky = Lighting:FindFirstChildOfClass("Sky")
sky.SkyboxBk = "rbxassetid://NEW_BK"
sky.SkyboxDn = "rbxassetid://NEW_DN"
sky.SkyboxFt = "rbxassetid://NEW_FT"
sky.SkyboxLf = "rbxassetid://NEW_LF"
sky.SkyboxRt = "rbxassetid://NEW_RT"
sky.SkyboxUp = "rbxassetid://NEW_UP"
```

**Skybox + time-of-day interaction**: By default, the Sky shows sun, moon, and stars that move based on `ClockTime`. Set `Sky.CelestialBodiesShown = false` to use purely static skyboxes.

### 4.5 Environmental Storytelling Through Visual Design

Environmental storytelling uses the physical space to communicate narrative without dialogue or text.

**Core principles:**

1. **Show, don't tell**: An overgrown city tells of abandonment. Crumbling structures convey disaster or battle. Glowing orbs and skeletons in a cave imply magic and danger.

2. **"Set dressing"**: Add props that imply activity:
   - An overturned chair near a table with scattered papers = hasty departure
   - Cobwebs on unused doors = long-abandoned area
   - Fresh footprints in dust = someone was recently here

3. **Forced perspective**: Manipulate scale and positioning to make spaces feel larger or more dramatic than they are. Scale distant objects slightly larger; use lighting to draw the eye.

4. **Variation creates realism**: Real-world objects are imperfect. Vary colors slightly between repeated elements (e.g., wooden planks with slightly different Color3 values). Rotate props randomly. Add small imperfections.

5. **Color as narrative**: Safe zones use warm, well-lit palettes. Danger zones shift toward dark, desaturated tones. Transition zones gradually shift color temperature.

6. **Layered detail**:
   - **Background layer**: Skybox, distant terrain, far buildings (low detail)
   - **Mid-ground layer**: Main environment geometry (medium detail)
   - **Foreground layer**: Interactive objects, props, particle effects (highest detail)

7. **Consistent visual language**: If glowing blue means "interactive" in your game, maintain that consistently. If red means danger, never use red for friendly NPCs.

**Implementation in Roblox:**

```lua
-- Example: flickering light for abandoned room atmosphere
local light = workspace.AbandonedRoom.CeilingLight.PointLight

task.spawn(function()
    while true do
        light.Brightness = math.random() * 0.5 + 0.2  -- Flicker between 0.2 and 0.7
        light.Enabled = math.random() > 0.05           -- Occasional total blackout (5% chance)
        task.wait(math.random() * 0.15 + 0.05)         -- Random timing
    end
end)
```

---

## 5. Camera Systems

### 5.1 Camera Fundamentals

The `Camera` object is accessed via `workspace.CurrentCamera` on the client.

**Key properties:**

| Property | Type | Description |
|---|---|---|
| `CameraType` | `Enum.CameraType` | Controls camera behavior mode |
| `CFrame` | `CFrame` | Camera position and orientation in world space |
| `Focus` | `CFrame` | Point the camera is focused on (affects LOD and detail rendering) |
| `FieldOfView` | `number` | Vertical FOV in degrees (default 70; range 1-120) |
| `CameraSubject` | `Instance` | What the camera follows (usually Humanoid or Part) |
| `ViewportSize` | `Vector2` | Read-only; screen resolution in pixels |
| `NearPlaneZ` | `number` | Read-only; near clipping plane distance |
| `DiagonalFieldOfView` | `number` | Diagonal FOV (alternative to FieldOfView) |

**CameraType enum values:**

| Type | Value | Behavior |
|---|---|---|
| `Fixed` | 0 | Stationary; no movement |
| `Attach` | 1 | Moves with subject at fixed offset; rotates with subject |
| `Watch` | 2 | Stationary but rotates to keep subject centered |
| `Track` | 3 | Moves with subject; does NOT auto-rotate |
| `Follow` | 4 | Moves with subject and rotates to keep subject centered |
| `Custom` | 5 | Default Roblox behavior; core scripts control the camera |
| `Scriptable` | 6 | No default behavior; fully developer-controlled |
| `Orbital` | 7 | Fixed Y position; can be rotated around the player |

### 5.2 Custom Camera Controllers

To take full control of the camera, set `CameraType = Scriptable`:

```lua
-- LocalScript in StarterPlayerScripts
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera

camera.CameraType = Enum.CameraType.Scriptable

-- Position camera at a fixed point looking at a target
local cameraPosition = Vector3.new(0, 50, 100)
local lookAtTarget = Vector3.new(0, 0, 0)

camera.CFrame = CFrame.lookAt(cameraPosition, lookAtTarget)
```

**Third-person camera with offset:**

```lua
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local camera = workspace.CurrentCamera

local player = Players.LocalPlayer
local offset = Vector3.new(5, 8, 15)  -- Right, Up, Back from character

RunService.RenderStepped:Connect(function()
    local character = player.Character
    if character and character:FindFirstChild("HumanoidRootPart") then
        local rootCF = character.HumanoidRootPart.CFrame
        local targetPos = rootCF.Position + rootCF:VectorToWorldSpace(offset)
        camera.CFrame = CFrame.lookAt(targetPos, rootCF.Position)
    end
end)
```

**Top-down / isometric camera:**

```lua
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local camera = workspace.CurrentCamera

camera.CameraType = Enum.CameraType.Scriptable

local HEIGHT = 60
local ANGLE = math.rad(60)  -- 60 degrees from horizontal

RunService.RenderStepped:Connect(function()
    local char = Players.LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local pos = char.HumanoidRootPart.Position
        local cameraPos = pos + Vector3.new(0, HEIGHT, HEIGHT / math.tan(ANGLE))
        camera.CFrame = CFrame.lookAt(cameraPos, pos)
    end
end)
```

**Side-scroller camera:**

```lua
camera.CameraType = Enum.CameraType.Scriptable

RunService.RenderStepped:Connect(function()
    local char = Players.LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local pos = char.HumanoidRootPart.Position
        -- Camera offset to the side (Z axis); lock X to player, Y slightly above
        camera.CFrame = CFrame.lookAt(
            Vector3.new(pos.X, pos.Y + 5, pos.Z + 30),
            Vector3.new(pos.X, pos.Y + 2, pos.Z)
        )
    end
end)
```

### 5.3 Cinematic Camera for Cutscenes

**TweenService approach (most common):**

```lua
local TweenService = game:GetService("TweenService")
local camera = workspace.CurrentCamera

camera.CameraType = Enum.CameraType.Scriptable

-- Define camera waypoints
local waypoints = {
    {
        CFrame = CFrame.lookAt(Vector3.new(0, 10, 50), Vector3.new(0, 5, 0)),
        Duration = 3,
        EasingStyle = Enum.EasingStyle.Sine,
        EasingDirection = Enum.EasingDirection.InOut,
    },
    {
        CFrame = CFrame.lookAt(Vector3.new(20, 15, 30), Vector3.new(0, 5, 0)),
        Duration = 4,
        EasingStyle = Enum.EasingStyle.Quad,
        EasingDirection = Enum.EasingDirection.InOut,
    },
    {
        CFrame = CFrame.lookAt(Vector3.new(-10, 8, 15), Vector3.new(0, 5, 0)),
        Duration = 2,
        EasingStyle = Enum.EasingStyle.Cubic,
        EasingDirection = Enum.EasingDirection.Out,
    },
}

-- Play through waypoints sequentially
for _, wp in ipairs(waypoints) do
    local tweenInfo = TweenInfo.new(wp.Duration, wp.EasingStyle, wp.EasingDirection)
    local tween = TweenService:Create(camera, tweenInfo, {CFrame = wp.CFrame})
    tween:Play()
    tween.Completed:Wait()
end

-- Return to player camera
camera.CameraType = Enum.CameraType.Custom
```

**Part-based cutscene path:**

Place Parts in the workspace named `CameraPart1`, `CameraPart2`, etc. with positions/orientations defining the camera path:

```lua
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable

local cameraParts = workspace.CutsceneParts:GetChildren()
table.sort(cameraParts, function(a, b) return a.Name < b.Name end)

for i, part in ipairs(cameraParts) do
    local duration = part:GetAttribute("Duration") or 2
    local tween = TweenService:Create(camera, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
        CFrame = part.CFrame
    })
    tween:Play()
    tween.Completed:Wait()
end
```

**Camera:Interpolate method (built-in linear interpolation):**

```lua
-- Linear tween to target CFrame and Focus over duration
camera:Interpolate(
    targetCFrame,    -- End CFrame
    targetFocus,     -- End Focus
    duration         -- Seconds
)
camera.InterpolationFinished:Wait()  -- Yields until complete
```

### 5.4 Camera Shake Effects

**Basic sine-wave shake:**

```lua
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
        shakeTimer += dt
        local progress = 1 - (shakeTimer / shakeDuration)  -- Fade out
        local magnitude = shakeIntensity * progress

        local offsetX = (math.random() - 0.5) * 2 * magnitude
        local offsetY = (math.random() - 0.5) * 2 * magnitude
        local offsetZ = (math.random() - 0.5) * 0.5 * magnitude

        -- Apply as offset to existing camera CFrame
        camera.CFrame = camera.CFrame * CFrame.new(offsetX, offsetY, offsetZ)
            * CFrame.Angles(
                math.rad(offsetX * 0.5),
                math.rad(offsetY * 0.5),
                math.rad(offsetZ * 0.2)
            )
    end
end)

-- Usage: trigger shake on explosion
startShake(2, 0.5)  -- intensity 2 studs, 0.5 seconds
```

**Perlin noise shake (smoother):**

```lua
local function perlinShake(intensity, duration)
    local startTime = tick()
    local seed = math.random() * 1000

    local connection
    connection = RunService.RenderStepped:Connect(function()
        local elapsed = tick() - startTime
        if elapsed > duration then
            connection:Disconnect()
            return
        end

        local progress = 1 - (elapsed / duration)
        local t = elapsed * 15  -- Frequency

        local x = (math.noise(t, seed, 0) * 2) * intensity * progress
        local y = (math.noise(0, t, seed) * 2) * intensity * progress
        local roll = math.noise(seed, 0, t) * intensity * progress * 0.5

        camera.CFrame = camera.CFrame
            * CFrame.new(x, y, 0)
            * CFrame.Angles(0, 0, math.rad(roll))
    end)
end
```

**Important note on shake + tweens**: CFrame tweens and shake both modify `camera.CFrame`. They conflict if applied simultaneously. For shake during a cutscene tween, use a lerp-based approach instead of TweenService:

```lua
-- Manually lerp camera position, then add shake offset
local baseCFrame = -- calculated via lerp between waypoints
camera.CFrame = baseCFrame * CFrame.new(shakeOffsetX, shakeOffsetY, 0)
```

### 5.5 FOV Manipulation for Speed and Impact

**Field of View (FOV)** controls how much of the scene is visible. Default is 70 degrees.

| FOV Value | Effect | Use Case |
|---|---|---|
| 40-50 | Narrow/zoomed in; telephoto feel | Scoped weapons, focus on distant objects |
| 70 | Default; natural perspective | Normal gameplay |
| 90-100 | Wide angle; exaggerated depth | Speed effect, running, dashing |
| 110-120 | Ultra-wide; fisheye distortion | Extreme speed, disorientation, shock |

**Speed-based FOV:**

```lua
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera
local player = game.Players.LocalPlayer

local BASE_FOV = 70
local MAX_FOV = 100
local MAX_SPEED = 80  -- Stud/s at which FOV maxes out

RunService.RenderStepped:Connect(function()
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local velocity = char.HumanoidRootPart.AssemblyLinearVelocity
        local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
        local t = math.clamp(speed / MAX_SPEED, 0, 1)
        camera.FieldOfView = BASE_FOV + (MAX_FOV - BASE_FOV) * t
    end
end)
```

**Impact FOV punch (zoom in then reset):**

```lua
local TweenService = game:GetService("TweenService")
local camera = workspace.CurrentCamera

local function fovPunch(targetFOV, duration)
    -- Punch to target
    local punchTween = TweenService:Create(camera, TweenInfo.new(
        duration * 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out
    ), {FieldOfView = targetFOV})

    -- Return to normal
    local returnTween = TweenService:Create(camera, TweenInfo.new(
        duration * 0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out
    ), {FieldOfView = 70})

    punchTween:Play()
    punchTween.Completed:Connect(function()
        returnTween:Play()
    end)
end

-- Usage: on heavy attack hit
fovPunch(55, 0.4)   -- Zoom in to 55 FOV over 0.4 seconds
-- Usage: on dash start
fovPunch(95, 0.6)   -- Zoom out to 95 FOV over 0.6 seconds
```

**Combining FOV with other effects for maximum impact:**

```lua
-- "Hit freeze" combo: FOV punch + slight blur + camera shake
local function impactEffect()
    fovPunch(55, 0.3)
    perlinShake(0.5, 0.3)

    local blur = Instance.new("BlurEffect")
    blur.Size = 6
    blur.Parent = camera
    task.delay(0.15, function()
        TweenService:Create(blur, TweenInfo.new(0.3), {Size = 0}):Play()
        task.delay(0.3, function() blur:Destroy() end)
    end)
end
```

---

## Quick Reference: Lighting Presets

### Bright Cartoon Daytime

```lua
Lighting.LightingStyle = Enum.LightingStyle.Soft
Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(60, 60, 70)
Lighting.OutdoorAmbient = Color3.fromRGB(120, 130, 140)
Lighting.GlobalShadows = true
Lighting.EnvironmentDiffuseScale = 0.5
Lighting.EnvironmentSpecularScale = 0.2

-- Atmosphere
atmosphere.Density = 0.15
atmosphere.Haze = 0
atmosphere.Glare = 0

-- Post-processing
bloom.Intensity = 0.3
bloom.Size = 24
bloom.Threshold = 1.2
cc.Saturation = 0.2
cc.Contrast = 0.05
```

### Moody Horror Night

```lua
Lighting.LightingStyle = Enum.LightingStyle.Realistic
Lighting.PrioritizeLightingQuality = true
Lighting.ClockTime = 0
Lighting.Brightness = 0.3
Lighting.Ambient = Color3.fromRGB(15, 15, 25)
Lighting.OutdoorAmbient = Color3.fromRGB(20, 20, 35)
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.2
Lighting.EnvironmentDiffuseScale = 0.1
Lighting.EnvironmentSpecularScale = 0.3

-- Atmosphere
atmosphere.Density = 0.6
atmosphere.Haze = 2.0
atmosphere.Color = Color3.fromRGB(40, 40, 60)
atmosphere.Decay = Color3.fromRGB(20, 20, 30)

-- Post-processing
cc.Brightness = -0.05
cc.Contrast = 0.15
cc.Saturation = -0.4
cc.TintColor = Color3.fromRGB(200, 195, 220)
dof.FocusDistance = 30
dof.InFocusRadius = 15
dof.FarIntensity = 0.5
```

### Golden Hour Sunset

```lua
Lighting.LightingStyle = Enum.LightingStyle.Realistic
Lighting.ClockTime = 18.5
Lighting.Brightness = 1.5
Lighting.Ambient = Color3.fromRGB(60, 40, 30)
Lighting.OutdoorAmbient = Color3.fromRGB(200, 130, 70)
Lighting.ColorShift_Top = Color3.fromRGB(255, 200, 120)
Lighting.ColorShift_Bottom = Color3.fromRGB(80, 50, 60)
Lighting.EnvironmentDiffuseScale = 0.8
Lighting.EnvironmentSpecularScale = 0.6

-- Atmosphere
atmosphere.Density = 0.35
atmosphere.Offset = 0.5
atmosphere.Color = Color3.fromRGB(255, 180, 100)
atmosphere.Decay = Color3.fromRGB(200, 100, 50)
atmosphere.Glare = 0.8
atmosphere.Haze = 2.0

-- Post-processing
cc.TintColor = Color3.fromRGB(255, 235, 210)
cc.Saturation = 0.15
sunRays.Intensity = 0.4
sunRays.Spread = 0.8
bloom.Threshold = 0.9
bloom.Intensity = 0.4
```

### Underwater / Deep Sea

```lua
Lighting.LightingStyle = Enum.LightingStyle.Realistic
Lighting.ClockTime = 12
Lighting.Brightness = 0.5
Lighting.Ambient = Color3.fromRGB(10, 30, 50)
Lighting.OutdoorAmbient = Color3.fromRGB(20, 50, 80)

-- Atmosphere
atmosphere.Density = 0.8
atmosphere.Color = Color3.fromRGB(0, 60, 100)
atmosphere.Haze = 2.5

-- Post-processing
cc.TintColor = Color3.fromRGB(150, 200, 255)
cc.Saturation = -0.2
cc.Brightness = -0.1
bloom.Intensity = 0.3
bloom.Threshold = 0.7
```

---

## Sources

- [PBR textures / SurfaceAppearance Documentation](https://create.roblox.com/docs/art/modeling/surface-appearance)
- [MaterialVariant Documentation](https://create.roblox.com/docs/reference/engine/classes/MaterialVariant)
- [Atmospheric Effects Documentation](https://create.roblox.com/docs/environment/atmosphere)
- [Enum.Material Documentation](https://create.roblox.com/docs/reference/engine/enums/Material)
- [Post-Processing Effects Documentation](https://create.roblox.com/docs/environment/post-processing-effects)
- [Global Lighting Documentation](https://create.roblox.com/docs/environment/lighting)
- [Environmental Terrain Documentation](https://create.roblox.com/docs/parts/terrain)
- [Dynamic Clouds Documentation](https://create.roblox.com/docs/environment/clouds)
- [Skybox Documentation](https://create.roblox.com/docs/environment/skybox)
- [CameraType Enum Documentation](https://create.roblox.com/docs/reference/engine/enums/CameraType)
- [PointLight Documentation](https://create.roblox.com/docs/reference/engine/classes/PointLight)
- [SpotLight Documentation](https://create.roblox.com/docs/reference/engine/classes/SpotLight)
- [SurfaceLight Documentation](https://create.roblox.com/docs/reference/engine/classes/SurfaceLight)
- [BloomEffect Documentation](https://create.roblox.com/docs/reference/engine/classes/BloomEffect)
- [SunRaysEffect Documentation](https://create.roblox.com/docs/reference/engine/classes/SunRaysEffect)
- [ColorCorrectionEffect Documentation](https://create.roblox.com/docs/reference/engine/classes/ColorCorrectionEffect)
- [DepthOfFieldEffect Documentation](https://create.roblox.com/docs/reference/engine/classes/DepthOfFieldEffect)
- [Unified Lighting Announcement](https://devforum.roblox.com/t/let-there-be-unified-light-unified-lighting-is-fully-live/3401512)
- [Everything About Neon Shader](https://devforum.roblox.com/t/everything-about-neon-shader-in-roblox/4053408)
- [Emissive Masks Announcement](https://devforum.roblox.com/t/emissive-masks-are-now-live-for-published-experiences/4357705)
- [Cel-Shading Effect Tutorial](https://devforum.roblox.com/t/how-to-cel-shading-effect/1472627)
- [Creating Immersive Environments (Roblox Developer Blog)](https://medium.com/roblox-developer/creating-immersive-environments-2506729f62bb)
- [Color Theory for Beginners (DevForum)](https://devforum.roblox.com/t/comprehensive-guide-to-color-theory-for-beginners/2294740)
- [The Importance of Color and How to Use Color (DevForum)](https://devforum.roblox.com/t/the-importance-of-color-and-how-to-use-color/222075)
- [Why Low-Poly Graphics Style Is Common (DevForum)](https://devforum.roblox.com/t/why-the-low-poly-graphics-style-is-so-common/511551)
- [MeshPart vs Union Performance](https://grokipedia.com/page/MeshPart_vs_UnionOperation_vs_Part_performance_in_Roblox)
- [Why Meshes Are Superior to Unions (DevForum)](https://devforum.roblox.com/t/why-meshes-are-superior-to-unions-and-how-to-easily-convert-them/625585)
- [Retro Pixelated Visual Effect (DevForum)](https://devforum.roblox.com/t/how-to-achieve-a-retro-pixelated-visual-effect/367170)
- [Roblox Texture Optimization Best Practices](https://www.alivegames.io/posts/roblox-texture-optimization-best-practices)
- [CameraService (Open Source)](https://github.com/rduoDevs/CameraService)
- [Doors Deep Dive (Dread Archives)](https://dreadarchives.com/2024/07/26/a-deep-dive-into-doors-robloxs-horror-sensation/)
- [Color Theory in Game Art (Pixune)](https://pixune.com/blog/color-theory-in-game-art-basics-and-complementary/)
- [Roblox Environmental Art Curriculum](https://create.roblox.com/docs/en-us/tutorials/curriculums/environmental-art/construct-your-world)
