# UI/UX Design for Roblox Games

> Comprehensive reference guide for AI agents building Roblox game user interfaces. Covers the GUI system, responsive design, animation, HUD patterns, menu design, accessibility, and UI architecture frameworks.

---

## Table of Contents

1. [Roblox GUI System](#1-roblox-gui-system)
2. [Responsive Design](#2-responsive-design)
3. [UI Animation](#3-ui-animation)
4. [HUD Design](#4-hud-design)
5. [Menu Design](#5-menu-design)
6. [Accessibility](#6-accessibility)
7. [UI Architecture in Code](#7-ui-architecture-in-code)

---

## 1. Roblox GUI System

### 1.1 GUI Containers

Roblox provides three primary GUI containers, each serving a distinct rendering context.

#### ScreenGui

`ScreenGui` renders 2D UI elements on screen, independent of the 3D world. It must be parented to `PlayerGui` to display.

```
Hierarchy: Players > [Player] > PlayerGui > ScreenGui
```

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `ScreenInsets` | `Enum.ScreenInsets` | Controls safe area insets applied to contents. Values: `CoreUISafeInsets` (default, avoids Roblox top bar and notches), `DeviceSafeInsets` (avoids only hardware cutouts), `None` (full screen) |
| `IgnoreGuiInset` | `bool` | Legacy property. When `true`, sets `ScreenInsets` to `DeviceSafeInsets`. Use `ScreenInsets` directly for new work |
| `DisplayOrder` | `int` | Controls layering order among multiple ScreenGuis. Higher values render on top |
| `Enabled` | `bool` | Toggles visibility of the entire ScreenGui and all descendants |
| `ResetOnSpawn` | `bool` | When `true`, the ScreenGui is recreated from `StarterGui` each time the player respawns. Set to `false` for persistent menus |
| `ZIndexBehavior` | `Enum.ZIndexBehavior` | `Global` uses ZIndex across all descendants; `Sibling` (default) uses ZIndex only among siblings |
| `ClipToDeviceSafeArea` | `bool` | When `true`, clips descendants to the device safe area |

```lua
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GameHUD"
screenGui.ResetOnSpawn = false
screenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player.PlayerGui
```

#### BillboardGui

`BillboardGui` renders 2D UI in 3D space, always facing the camera. Common uses include nameplates, health bars above characters, and floating labels.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `Adornee` | `Instance` | The 3D object (Part or Attachment) the GUI is attached to |
| `Size` | `UDim2` | Size using offset for world-scaled pixels or scale for proportional sizing |
| `StudsOffset` | `Vector3` | Offset in studs from the adornee's position |
| `StudsOffsetWorldSpace` | `Vector3` | Offset in world-space studs |
| `MaxDistance` | `float` | Maximum distance from the camera before the GUI becomes invisible. `0` = infinite |
| `AlwaysOnTop` | `bool` | When `true`, renders on top of 3D objects regardless of depth |
| `LightInfluence` | `float` | 0-1, how much in-game lighting affects the GUI appearance |

```lua
local billboardGui = Instance.new("BillboardGui")
billboardGui.Name = "Nameplate"
billboardGui.Adornee = character.Head
billboardGui.Size = UDim2.new(0, 200, 0, 50)
billboardGui.StudsOffset = Vector3.new(0, 2, 0)
billboardGui.AlwaysOnTop = true
billboardGui.MaxDistance = 50
billboardGui.Parent = character.Head
```

#### SurfaceGui

`SurfaceGui` renders 2D UI onto a Part's surface in the 3D world. Used for in-world screens, signs, control panels, and interactive displays.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `Adornee` | `BasePart` | The Part whose surface displays the GUI (can also be set by parenting directly to the Part) |
| `Face` | `Enum.NormalId` | Which face of the Part to render on (`Front`, `Back`, `Top`, `Bottom`, `Left`, `Right`) |
| `CanvasSize` | `Vector2` | Resolution of the GUI canvas in pixels |
| `PixelsPerStud` | `float` | Density of the rendering. Higher values = sharper but more expensive |
| `LightInfluence` | `float` | 0-1, how much in-game lighting affects the GUI |
| `MaxDistance` | `float` | Maximum viewing distance |
| `AlwaysOnTop` | `bool` | Renders on top of 3D geometry when `true` |

```lua
local surfaceGui = Instance.new("SurfaceGui")
surfaceGui.Name = "ScreenDisplay"
surfaceGui.Face = Enum.NormalId.Front
surfaceGui.CanvasSize = Vector2.new(1024, 768)
surfaceGui.PixelsPerStud = 50
surfaceGui.Parent = workspace.DisplayPart
```

### 1.2 GUI Elements

#### Frame

A rectangular container used to group and organize other UI elements. Has no inherent visual content beyond its background.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `BackgroundColor3` | `Color3` | Background fill color |
| `BackgroundTransparency` | `float` | 0 (opaque) to 1 (invisible) |
| `BorderSizePixel` | `int` | Border thickness in pixels. Set to `0` to remove default border |
| `ClipsDescendants` | `bool` | When `true`, clips child elements that extend beyond the frame's bounds |
| `Size` | `UDim2` | Width and height |
| `Position` | `UDim2` | Position relative to parent |
| `AnchorPoint` | `Vector2` | Origin point for position/size calculations (0-1 range per axis) |
| `Visible` | `bool` | Toggles visibility |
| `ZIndex` | `int` | Layer order among siblings |
| `Rotation` | `float` | Rotation in degrees around the AnchorPoint |

```lua
local frame = Instance.new("Frame")
frame.Name = "Container"
frame.Size = UDim2.new(0.3, 0, 0.4, 0) -- 30% width, 40% height
frame.Position = UDim2.new(0.5, 0, 0.5, 0) -- centered (with AnchorPoint)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 0
frame.Parent = screenGui
```

#### TextLabel

Displays non-interactive text. Cannot be edited by players at runtime.

**Key Properties (in addition to Frame properties):**

| Property | Type | Description |
|---|---|---|
| `Text` | `string` | The displayed text content |
| `TextColor3` | `Color3` | Text color |
| `TextSize` | `int` | Font size in pixels. Ignored if `TextScaled` is `true` |
| `TextScaled` | `bool` | When `true`, text auto-scales to fill the label. **Note:** Disables `GuiService.PreferredTextSize` accessibility |
| `Font` | `Enum.Font` | Font family (legacy). Use `FontFace` for modern font selection |
| `FontFace` | `Font` | Modern font specification with family, weight, and style |
| `TextWrapped` | `bool` | Wraps text to multiple lines when `true` |
| `TextXAlignment` | `Enum.TextXAlignment` | Horizontal alignment: `Left`, `Center`, `Right` |
| `TextYAlignment` | `Enum.TextYAlignment` | Vertical alignment: `Top`, `Center`, `Bottom` |
| `TextTransparency` | `float` | 0 (opaque) to 1 (invisible) |
| `TextTruncate` | `Enum.TextTruncate` | Truncation behavior: `None`, `AtEnd` (adds "...") |
| `MaxVisibleGraphemes` | `int` | Number of visible characters. Use `-1` for all. Useful for typewriter effects |
| `RichText` | `bool` | Enables rich text markup (`<b>`, `<i>`, `<font color="">`, etc.) |
| `TextStrokeColor3` | `Color3` | Text outline color (legacy; prefer `UIStroke`) |
| `TextStrokeTransparency` | `float` | Text outline transparency (legacy; prefer `UIStroke`) |

```lua
local label = Instance.new("TextLabel")
label.Name = "TitleText"
label.Size = UDim2.new(0.5, 0, 0.08, 0)
label.Position = UDim2.new(0.5, 0, 0.05, 0)
label.AnchorPoint = Vector2.new(0.5, 0)
label.BackgroundTransparency = 1
label.Text = "Game Title"
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold) -- Gotham Bold
label.TextSize = 36
label.Parent = frame
```

#### TextButton

An interactive text element that responds to clicks and taps. Fires `Activated`, `MouseButton1Click`, and `MouseButton1Down` events.

**Key Properties (inherits all TextLabel properties plus):**

| Property | Type | Description |
|---|---|---|
| `AutoButtonColor` | `bool` | When `true`, automatically darkens on hover/press |
| `Modal` | `bool` | Prevents input from passing through to the 3D world on mobile |

**Key Events:**

| Event | Description |
|---|---|
| `Activated` | Fires on click/tap. **Preferred** over MouseButton1Click for cross-platform compatibility |
| `MouseButton1Click` | Fires on left mouse click release |
| `MouseButton1Down` | Fires on left mouse button press |
| `MouseEnter` | Fires when cursor enters the button bounds |
| `MouseLeave` | Fires when cursor leaves the button bounds |

```lua
local button = Instance.new("TextButton")
button.Name = "PlayButton"
button.Size = UDim2.new(0.2, 0, 0.06, 0)
button.Position = UDim2.new(0.5, 0, 0.5, 0)
button.AnchorPoint = Vector2.new(0.5, 0.5)
button.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
button.BorderSizePixel = 0
button.Text = "PLAY"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
button.TextSize = 24
button.Parent = frame

button.Activated:Connect(function()
    -- Handle button press
end)
```

#### ImageLabel and ImageButton

Display images. `ImageButton` adds interactivity (same events as `TextButton`).

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `Image` | `string` | Asset ID of the image (e.g., `"rbxassetid://123456789"`) |
| `ImageColor3` | `Color3` | Tint multiplied with the image |
| `ImageTransparency` | `float` | 0 (opaque) to 1 (invisible) |
| `ImageRectOffset` | `Vector2` | Top-left corner of a sprite sheet sub-region |
| `ImageRectSize` | `Vector2` | Size of the sprite sheet sub-region. `(0,0)` uses the full image |
| `ScaleType` | `Enum.ScaleType` | `Stretch` (default), `Tile`, `Slice`, `Fit`, `Crop` |
| `SliceCenter` | `Rect` | Nine-slice center rectangle when `ScaleType` is `Slice` |
| `SliceScale` | `float` | Scale factor for the nine-slice borders |
| `TileSize` | `UDim2` | Tile dimensions when `ScaleType` is `Tile` |
| `ResampleMode` | `Enum.ResamplerMode` | `Default` (bilinear) or `Pixelated` for pixel art |

```lua
-- Nine-slice button background
local bg = Instance.new("ImageLabel")
bg.Name = "ButtonBG"
bg.Image = "rbxassetid://123456789"
bg.ScaleType = Enum.ScaleType.Slice
bg.SliceCenter = Rect.new(12, 12, 52, 52)
bg.SliceScale = 1
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundTransparency = 1
bg.Parent = button

-- Sprite sheet icon
local icon = Instance.new("ImageLabel")
icon.Image = "rbxassetid://987654321"
icon.ImageRectOffset = Vector2.new(64, 0)  -- 2nd sprite in row
icon.ImageRectSize = Vector2.new(64, 64)
icon.Size = UDim2.new(0, 32, 0, 32)
icon.BackgroundTransparency = 1
icon.Parent = frame
```

### 1.3 Layout Modifiers

Layout modifiers are single-instance children that automatically control the position and size of sibling `GuiObject` elements within a parent container. **Only one layout modifier should exist per parent.**

#### UIListLayout

Arranges siblings in a horizontal row or vertical column.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `FillDirection` | `Enum.FillDirection` | `Vertical` (default) or `Horizontal` |
| `SortOrder` | `Enum.SortOrder` | `LayoutOrder` (numeric) or `Name` (alphabetical) |
| `HorizontalAlignment` | `Enum.HorizontalAlignment` | `Left`, `Center`, `Right` |
| `VerticalAlignment` | `Enum.VerticalAlignment` | `Top`, `Center`, `Bottom` |
| `Padding` | `UDim` | Spacing between items |
| `Wraps` | `bool` | When `true`, items wrap to the next line when exceeding container width |
| `HorizontalFlex` | `Enum.UIFlexAlignment` | Controls horizontal flex distribution (`None`, `Fill`, `SpaceAround`, `SpaceBetween`, `SpaceEvenly`) |
| `VerticalFlex` | `Enum.UIFlexAlignment` | Controls vertical flex distribution |
| `ItemLineAlignment` | `Enum.ItemLineAlignment` | Cross-axis alignment within a line (`Automatic`, `Start`, `Center`, `End`, `Stretch`) |

**Important:** Once inserted, UIListLayout overrides the `Position`, `Rotation`, and `Size` (if flex is active) of sibling GuiObjects.

```lua
local listLayout = Instance.new("UIListLayout")
listLayout.FillDirection = Enum.FillDirection.Vertical
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.Padding = UDim.new(0, 8) -- 8px between items
listLayout.Parent = containerFrame
```

**Flex Layout Example (equal-width tab bar):**

```lua
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, 0, 0, 48)
tabBar.Parent = screenGui

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalFlex = Enum.UIFlexAlignment.Fill -- Distribute space equally
layout.Padding = UDim.new(0, 2)
layout.Parent = tabBar

-- Each tab button automatically fills equal width
for i, tabName in {"Home", "Shop", "Inventory", "Settings"} do
    local tab = Instance.new("TextButton")
    tab.Name = tabName
    tab.Text = tabName
    tab.LayoutOrder = i
    tab.Size = UDim2.new(0, 0, 1, 0) -- Height fills parent, width managed by flex
    tab.Parent = tabBar
end
```

#### UIGridLayout

Arranges siblings in a grid with uniform cell sizes.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `CellSize` | `UDim2` | Size of each grid cell |
| `CellPadding` | `UDim2` | Spacing between cells (X = horizontal, Y = vertical) |
| `FillDirection` | `Enum.FillDirection` | Primary fill direction |
| `FillDirectionMaxCells` | `int` | Maximum cells per row/column. `0` = unlimited |
| `SortOrder` | `Enum.SortOrder` | Ordering method |
| `StartCorner` | `Enum.StartCorner` | Which corner to begin filling from |
| `HorizontalAlignment` | `Enum.HorizontalAlignment` | Alignment of the grid within the parent |
| `VerticalAlignment` | `Enum.VerticalAlignment` | Alignment of the grid within the parent |

```lua
-- Inventory grid: 5 columns, 64x64 cells
local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0, 64, 0, 64)
gridLayout.CellPadding = UDim2.new(0, 4, 0, 4)
gridLayout.FillDirection = Enum.FillDirection.Horizontal
gridLayout.FillDirectionMaxCells = 5
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = inventoryFrame
```

#### UIPageLayout

Creates a paginated view where only one sibling page is visible at a time. Useful for multi-step menus, tutorials, and tabbed interfaces.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `Animated` | `bool` | Whether to animate page transitions |
| `Circular` | `bool` | Whether navigation wraps around from last to first page |
| `EasingDirection` | `Enum.EasingDirection` | Direction of transition easing |
| `EasingStyle` | `Enum.EasingStyle` | Style of transition easing |
| `TweenTime` | `float` | Duration of page transition in seconds |
| `Padding` | `UDim` | Space between pages |
| `FillDirection` | `Enum.FillDirection` | Direction pages are arranged |
| `GamepadInputEnabled` | `bool` | Whether gamepad can navigate pages |
| `ScrollWheelInputEnabled` | `bool` | Whether scroll wheel navigates pages |
| `TouchInputEnabled` | `bool` | Whether swipe gestures navigate pages |

**Key Methods:**

| Method | Description |
|---|---|
| `JumpTo(page: GuiObject)` | Navigates to a specific page |
| `JumpToIndex(index: int)` | Navigates to a page by index |
| `Next()` | Advances to the next page |
| `Previous()` | Returns to the previous page |

```lua
local pageLayout = Instance.new("UIPageLayout")
pageLayout.Animated = true
pageLayout.TweenTime = 0.3
pageLayout.EasingStyle = Enum.EasingStyle.Quad
pageLayout.EasingDirection = Enum.EasingDirection.InOut
pageLayout.Circular = false
pageLayout.FillDirection = Enum.FillDirection.Horizontal
pageLayout.Parent = pagesContainer

-- Navigate between pages
nextButton.Activated:Connect(function()
    pageLayout:Next()
end)
prevButton.Activated:Connect(function()
    pageLayout:Previous()
end)
```

#### UITableLayout

Arranges siblings in a table with rows and columns. Each direct child of the parent acts as a row, and the children of each row act as cells.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `FillEmptySpaceColumns` | `bool` | Expands columns to fill parent width |
| `FillEmptySpaceRows` | `bool` | Expands rows to fill parent height |
| `Padding` | `UDim2` | Spacing between cells |
| `SortOrder` | `Enum.SortOrder` | Ordering method |

### 1.4 Appearance Modifiers

These are added as children of `GuiObject` elements to modify their visual appearance.

#### UICorner

Rounds the corners of the parent `GuiObject`.

```lua
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8) -- 8px radius
-- OR
corner.CornerRadius = UDim.new(0.5, 0) -- Pill shape (50% of shortest edge)
corner.Parent = frame
```

**Best Practice:** Use `UDim.new(scale, 0)` with scale values for responsive corner radii that scale with screen size. Offset-based radii look inconsistent across devices.

#### UIStroke

Adds outlines to GUI elements or text.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `Color` | `Color3` | Stroke color |
| `Thickness` | `float` | Stroke width in pixels |
| `Transparency` | `float` | 0 (opaque) to 1 (invisible) |
| `ApplyStrokeMode` | `Enum.ApplyStrokeMode` | `Contextual` (outlines text on TextLabels) or `Border` (outlines the element's border) |
| `LineJoinMode` | `Enum.LineJoinMode` | `Round`, `Bevel`, or `Miter` |

```lua
-- Border stroke on a frame
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(100, 100, 120)
stroke.Thickness = 2
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = frame

-- Text outline stroke
local textStroke = Instance.new("UIStroke")
textStroke.Color = Color3.fromRGB(0, 0, 0)
textStroke.Thickness = 1.5
textStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
textStroke.Parent = textLabel
```

**Performance Warning:** Avoid tweening the `Thickness` property of UIStroke on text objects. Each frame renders and stores many glyph sizes, causing performance degradation.

#### UIGradient

Applies color and transparency gradients to the parent element.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `Color` | `ColorSequence` | Gradient colors from start to end |
| `Transparency` | `NumberSequence` | Gradient transparency from start to end |
| `Offset` | `Vector2` | Shifts gradient position (-1 to 1 range) |
| `Rotation` | `float` | Gradient angle in degrees |

```lua
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 120, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 60, 180))
})
gradient.Rotation = 90 -- top to bottom
gradient.Parent = frame

-- Fade-out effect
local fadeGradient = Instance.new("UIGradient")
fadeGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.8, 0),
    NumberSequenceKeypoint.new(1, 1) -- fades to transparent at the bottom
})
fadeGradient.Rotation = 90
fadeGradient.Parent = scrollContent
```

**Tip:** A `UIGradient` can be parented to a `UIStroke` to create gradient outlines independently of the element's own gradient.

#### UIPadding

Adds internal spacing between the parent element's borders and its content.

```lua
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 12)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 16)
padding.PaddingRight = UDim.new(0, 16)
padding.Parent = frame
```

**Tip:** Use `UDim.new(scale, 0)` for responsive padding that adapts to screen size.

#### UIScale

Uniformly scales the parent element and all descendants without changing their `Size` or `Position` values.

```lua
local scale = Instance.new("UIScale")
scale.Scale = 1.0 -- 1.0 = normal, 0.5 = half size, 2.0 = double size
scale.Parent = frame
```

**Use Case:** Useful for scaling entire UI trees during animation or for quick responsive adjustments.

#### UIFlexItem

Controls how individual items behave within a flex-enabled `UIListLayout`. Added as a child of the item (not the container).

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `FlexMode` | `Enum.UIFlexMode` | `None`, `Grow`, `Shrink`, `Fill`, `Custom` |
| `GrowRatio` | `float` | How much this item grows relative to siblings (when `Custom`) |
| `ShrinkRatio` | `float` | How much this item shrinks relative to siblings (when `Custom`) |
| `ItemLineAlignment` | `Enum.ItemLineAlignment` | Overrides the layout's `ItemLineAlignment` for this specific item |

```lua
-- Slider: fixed label, flexible bar, fixed value
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 80, 1, 0) -- fixed 80px
label.LayoutOrder = 1
label.Parent = sliderRow

local bar = Instance.new("Frame")
bar.Size = UDim2.new(0, 0, 1, 0) -- width managed by flex
bar.LayoutOrder = 2
bar.Parent = sliderRow

local flexItem = Instance.new("UIFlexItem")
flexItem.FlexMode = Enum.UIFlexMode.Fill -- takes remaining space
flexItem.Parent = bar

local valueLabel = Instance.new("TextLabel")
valueLabel.Size = UDim2.new(0, 50, 1, 0) -- fixed 50px
valueLabel.LayoutOrder = 3
valueLabel.Parent = sliderRow
```

### 1.5 Constraints

#### UISizeConstraint

Limits the minimum and maximum pixel size of a GUI element. Essential when using Scale-based sizing to prevent elements from becoming too small on mobile or too large on desktop.

```lua
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(200, 40)   -- never smaller than 200x40 px
sizeConstraint.MaxSize = Vector2.new(600, 120)   -- never larger than 600x120 px
sizeConstraint.Parent = button
```

#### UIAspectRatioConstraint

Maintains a consistent width-to-height ratio regardless of parent size.

**Key Properties:**

| Property | Type | Description |
|---|---|---|
| `AspectRatio` | `float` | The width/height ratio (e.g., 1.0 = square, 1.778 = 16:9) |
| `AspectType` | `Enum.AspectType` | `FitWithinMaxSize` or `ScaleWithParentSize` |
| `DominantAxis` | `Enum.DominantAxis` | `Width` or `Height` -- which axis controls the other |

```lua
local aspectRatio = Instance.new("UIAspectRatioConstraint")
aspectRatio.AspectRatio = 1 -- square
aspectRatio.AspectType = Enum.AspectType.FitWithinMaxSize
aspectRatio.DominantAxis = Enum.DominantAxis.Width
aspectRatio.Parent = inventorySlot
```

### 1.6 UDim2 Size and Position Best Practices

`UDim2` is composed of two `UDim` values (X and Y), where each `UDim` has a `Scale` component (0-1 proportion of parent) and an `Offset` component (absolute pixels).

```lua
-- Constructor: UDim2.new(xScale, xOffset, yScale, yOffset)
UDim2.new(0.5, 0, 0.5, 0)    -- 50% of parent in both dimensions
UDim2.new(0, 200, 0, 50)      -- 200px wide, 50px tall (fixed)
UDim2.new(0.3, 10, 0.1, 5)    -- 30% + 10px wide, 10% + 5px tall (mixed)

-- Convenience constructors
UDim2.fromScale(0.5, 0.5)     -- purely scale-based
UDim2.fromOffset(200, 50)     -- purely offset-based
```

**Rules of thumb:**

1. **Prefer Scale for sizing and positioning** -- adapts to all screen sizes automatically
2. **Use Offset only for fixed-pixel elements** -- icons, strokes, small padding values
3. **Never mix Scale and Offset in Size** unless intentional -- it makes responsive behavior unpredictable
4. **Combine Scale positioning with Offset padding** -- `UDim2.new(0.5, 0, 0, 16)` places an element at 50% X with 16px from top

### 1.7 AnchorPoint for Responsive Design

`AnchorPoint` defines the origin point for position and size transformations. It uses a `Vector2` with values from 0 to 1 per axis.

```
(0, 0) = top-left       (0.5, 0) = top-center       (1, 0) = top-right
(0, 0.5) = middle-left  (0.5, 0.5) = center          (1, 0.5) = middle-right
(0, 1) = bottom-left    (0.5, 1) = bottom-center     (1, 1) = bottom-right
```

**Common patterns:**

```lua
-- Center an element on screen
element.AnchorPoint = Vector2.new(0.5, 0.5)
element.Position = UDim2.fromScale(0.5, 0.5)

-- Pin to top-right corner
element.AnchorPoint = Vector2.new(1, 0)
element.Position = UDim2.fromScale(1, 0)

-- Pin to bottom-center
element.AnchorPoint = Vector2.new(0.5, 1)
element.Position = UDim2.fromScale(0.5, 1)

-- Grow outward from center when tweening Size
element.AnchorPoint = Vector2.new(0.5, 0.5)
```

**Key insight:** When tweening `Size`, the element expands from its AnchorPoint. Setting `AnchorPoint` to `(0.5, 0.5)` makes size changes grow/shrink symmetrically from center, which is essential for button press animations and popup scaling.

---

## 2. Responsive Design

### 2.1 Platform Landscape

Roblox games must support a wide range of devices:

| Platform | Screen Characteristics | Input Method |
|---|---|---|
| **Mobile phones** | 5"-7" screens, portrait or landscape, notches/Dynamic Island | Touch, accelerometer |
| **Tablets** | 8"-13" screens, landscape preferred | Touch |
| **Desktop** | 13"+ monitors, various aspect ratios | Mouse, keyboard |
| **Console (Xbox)** | TV screens, viewed from distance | Gamepad |
| **VR** | Head-mounted display | VR controllers |

### 2.2 Scale vs. Offset Strategy

**Scale** (proportional) should be the default for nearly everything:

```lua
-- GOOD: Adapts to all screen sizes
frame.Size = UDim2.fromScale(0.25, 0.08)
frame.Position = UDim2.fromScale(0.5, 0.05)

-- BAD: Fixed pixels, too large on mobile, too small on desktop
frame.Size = UDim2.fromOffset(300, 60)
frame.Position = UDim2.fromOffset(540, 30)
```

**When Offset is appropriate:**
- Icon sizes that must remain pixel-sharp (e.g., `UDim2.fromOffset(32, 32)`)
- Padding and margins in combination with UIPadding
- `UIStroke.Thickness` (does not support Scale natively)
- Fine adjustments added to Scale values

**Mixed approach for robust sizing:**

```lua
-- Element takes 80% width but never less than 200px or more than 800px
element.Size = UDim2.fromScale(0.8, 0.06)
local constraint = Instance.new("UISizeConstraint")
constraint.MinSize = Vector2.new(200, 36)
constraint.MaxSize = Vector2.new(800, 60)
constraint.Parent = element
```

### 2.3 Safe Zones and Notch Avoidance

Modern phones have notches, camera cutouts (Dynamic Island), and rounded corners that can obscure UI elements.

**ScreenInsets enum values:**

| Value | Behavior |
|---|---|
| `CoreUISafeInsets` | Default. Avoids both Roblox top bar (36px) and device cutouts. Use for gameplay HUD elements |
| `DeviceSafeInsets` | Avoids only hardware cutouts (notch, Dynamic Island). Use for backgrounds or decorative elements that can overlap the Roblox top bar |
| `None` | Full screen with no insets. Use only for full-screen backgrounds or overlays |

**Best practice: Use multiple ScreenGuis with different inset settings:**

```lua
-- Background layer (full screen)
local bgGui = Instance.new("ScreenGui")
bgGui.Name = "BackgroundLayer"
bgGui.ScreenInsets = Enum.ScreenInsets.None
bgGui.DisplayOrder = 1
bgGui.Parent = playerGui

-- HUD layer (respects all safe areas)
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "HUDLayer"
hudGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
hudGui.DisplayOrder = 10
hudGui.Parent = playerGui
```

**Reserved zones on mobile:**
- **Bottom-left corner:** Virtual thumbstick/D-pad for movement
- **Bottom-right corner:** Jump button
- **Top area:** Roblox top bar (36px from top)

Avoid placing interactive UI elements in these zones, or position custom buttons relative to the default controls.

### 2.4 Touch-Friendly Hit Targets

Touch targets must be large enough for reliable tapping. The minimum recommended size follows platform guidelines:

| Guideline | Minimum Size |
|---|---|
| Apple HIG | 44x44 points |
| Material Design | 48x48 dp |
| **Roblox recommendation** | ~0.08 Y-scale height, ~0.15 X-scale width minimum |

```lua
-- Ensure buttons are tappable on all devices
local button = Instance.new("TextButton")
button.Size = UDim2.fromScale(0.2, 0.08) -- comfortably tappable

-- Add minimum size constraint as safety net
local minSize = Instance.new("UISizeConstraint")
minSize.MinSize = Vector2.new(44, 44) -- absolute minimum
minSize.Parent = button
```

**Spacing between touch targets:** Maintain at least 8px equivalent spacing between adjacent interactive elements to prevent misclicks.

### 2.5 Adaptive Layouts Based on Screen Size

Detect screen dimensions and adapt layouts at runtime:

```lua
local Players = game:GetService("Players")
local camera = workspace.CurrentCamera

local function getDeviceType(): string
    local viewportSize = camera.ViewportSize
    local aspectRatio = viewportSize.X / viewportSize.Y
    local shortSide = math.min(viewportSize.X, viewportSize.Y)

    if shortSide < 600 then
        return "phone"
    elseif shortSide < 1024 then
        return "tablet"
    else
        return "desktop"
    end
end

local function adaptUI(deviceType: string)
    if deviceType == "phone" then
        -- Simplified layout, larger touch targets, stacked vertical layout
        inventoryGrid.CellSize = UDim2.fromOffset(56, 56)
        inventoryGrid.FillDirectionMaxCells = 4
    elseif deviceType == "tablet" then
        inventoryGrid.CellSize = UDim2.fromOffset(64, 64)
        inventoryGrid.FillDirectionMaxCells = 6
    else
        inventoryGrid.CellSize = UDim2.fromOffset(72, 72)
        inventoryGrid.FillDirectionMaxCells = 8
    end
end

camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    adaptUI(getDeviceType())
end)
adaptUI(getDeviceType())
```

**Console/gamepad considerations:**
- Buttons must be navigable with D-pad (set `Selectable = true` and configure `NextSelectionUp/Down/Left/Right`)
- Display button prompts using gamepad glyphs (A/B/X/Y)
- Increase text sizes since TVs are viewed from a distance
- Respect TV safe area (typically 90% of screen, inner 10% margins)

**VR considerations:**
- Use `SurfaceGui` and `BillboardGui` for world-space UI instead of `ScreenGui`
- Keep UI at comfortable reading distance (1-3 meters in virtual space)
- Avoid UI in the far periphery of the visual field
- Larger text sizes (minimum 24px equivalent)

---

## 3. UI Animation

### 3.1 TweenService Fundamentals

`TweenService` creates smooth interpolations between property values. It is the primary built-in animation system for UI in Roblox.

```lua
local TweenService = game:GetService("TweenService")

-- TweenInfo constructor:
-- TweenInfo.new(time, easingStyle, easingDirection, repeatCount, reverses, delayTime)
local tweenInfo = TweenInfo.new(
    0.3,                             -- duration in seconds
    Enum.EasingStyle.Quad,           -- easing curve
    Enum.EasingDirection.Out,        -- easing direction
    0,                               -- repeat count (0 = no repeat, -1 = infinite)
    false,                           -- reverses back to start
    0                                -- delay before starting
)

local goals = { Position = UDim2.fromScale(0.5, 0.5) }
local tween = TweenService:Create(frame, tweenInfo, goals)
tween:Play()
```

**Animatable UI properties:**

| Property | Type | Notes |
|---|---|---|
| `Position` | `UDim2` | Element expands from AnchorPoint |
| `Size` | `UDim2` | Pair with `UIAspectRatioConstraint` to maintain ratio |
| `Rotation` | `float` | Rotates around AnchorPoint |
| `BackgroundTransparency` | `float` | Fade in/out |
| `BackgroundColor3` | `Color3` | Color transitions |
| `ImageTransparency` | `float` | For ImageLabel/ImageButton |
| `ImageColor3` | `Color3` | Tint changes |
| `TextTransparency` | `float` | For TextLabel/TextButton |
| `TextColor3` | `Color3` | Text color changes |
| `GroupTransparency` | `float` | On `CanvasGroup`, fades all descendants |
| `GroupColor3` | `Color3` | On `CanvasGroup`, tints all descendants |
| `ScrollBarImageTransparency` | `float` | For ScrollingFrame |
| `CanvasPosition` | `Vector2` | Animated scrolling |

**Easing styles reference:**

| Style | Behavior |
|---|---|
| `Linear` | Constant speed, no acceleration |
| `Sine` | Gentle acceleration/deceleration |
| `Quad` | Moderate curve (most common for UI) |
| `Cubic` | Sharper curve |
| `Quart` | Even sharper |
| `Quint` | Very sharp |
| `Exponential` | Extreme acceleration |
| `Circular` | Circular interpolation |
| `Back` | Slight overshoot past target then settle |
| `Elastic` | Rubber-band oscillation |
| `Bounce` | Multiple bounces at the target |

**Easing directions:**
- `In` -- slow start, fast end
- `Out` -- fast start, slow end (most natural for UI appearances)
- `InOut` -- slow start and end, fast middle

### 3.2 Spring-Based Animation

Springs provide physics-based motion that feels natural and responsive. Unlike tweens, springs do not have a fixed duration -- they settle naturally based on physics parameters.

**Popular spring libraries for Roblox:**

| Library | Description | Status |
|---|---|---|
| **spr** | Small, fast spring motion library by Fraktality | Active, widely used |
| **Otter** | Declarative spring animation library by Roblox | Active, pairs with React-lua |
| **Flipper** | Motor-based animation library by Reselim | Stable |
| **react-spring / roact-spring** | React/Roact integration for spring animations | Active |

**spr usage pattern:**

```lua
local spr = require(ReplicatedStorage.Packages.spr)

-- spr.target(instance, dampingRatio, frequency, properties)
-- dampingRatio: 1 = critically damped (no overshoot), <1 = underdamped (bouncy)
-- frequency: higher = faster motion

-- Smooth button hover
button.MouseEnter:Connect(function()
    spr.target(button, 0.8, 6, {
        Size = UDim2.fromScale(0.22, 0.09),
        BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    })
end)

button.MouseLeave:Connect(function()
    spr.target(button, 0.8, 6, {
        Size = UDim2.fromScale(0.2, 0.08),
        BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    })
end)
```

**Why springs over tweens for interactive UI:**
- Springs handle rapid state changes gracefully (hovering on/off quickly)
- Tweens can stack or conflict when interrupted mid-animation
- Springs naturally interpolate from the current position, no matter when interrupted
- Springs feel more responsive and physically grounded

### 3.3 Micro-Interactions

Micro-interactions provide tactile feedback that makes UI feel alive and responsive.

#### Button Hover Effect

```lua
local TweenService = game:GetService("TweenService")

local function setupButtonHover(button: TextButton)
    local originalSize = button.Size
    local hoverSize = UDim2.new(
        originalSize.X.Scale * 1.05, originalSize.X.Offset,
        originalSize.Y.Scale * 1.05, originalSize.Y.Offset
    )

    -- Ensure AnchorPoint is centered for symmetric scaling
    button.AnchorPoint = Vector2.new(0.5, 0.5)

    local hoverTween = TweenService:Create(button,
        TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = hoverSize }
    )
    local leaveTween = TweenService:Create(button,
        TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = originalSize }
    )

    button.MouseEnter:Connect(function()
        hoverTween:Play()
    end)
    button.MouseLeave:Connect(function()
        leaveTween:Play()
    end)
end
```

#### Button Press Feedback

```lua
local function setupButtonPress(button: TextButton)
    local originalSize = button.Size
    local pressedSize = UDim2.new(
        originalSize.X.Scale * 0.95, originalSize.X.Offset,
        originalSize.Y.Scale * 0.95, originalSize.Y.Offset
    )

    button.AnchorPoint = Vector2.new(0.5, 0.5)

    button.MouseButton1Down:Connect(function()
        TweenService:Create(button,
            TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Size = pressedSize }
        ):Play()
    end)

    button.MouseButton1Up:Connect(function()
        TweenService:Create(button,
            TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Size = originalSize }
        ):Play()
    end)
end
```

#### Color Highlight on Hover

```lua
local function setupColorHover(button: TextButton, normalColor: Color3, hoverColor: Color3)
    button.MouseEnter:Connect(function()
        TweenService:Create(button,
            TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { BackgroundColor3 = hoverColor }
        ):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button,
            TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { BackgroundColor3 = normalColor }
        ):Play()
    end)
end
```

### 3.4 Page Transitions

#### Slide Transition

```lua
local function slideTransition(currentPage: Frame, nextPage: Frame, direction: string)
    local slideOffset = direction == "left" and -1 or 1

    -- Position next page off-screen on the incoming side
    nextPage.Position = UDim2.fromScale(-slideOffset, 0)
    nextPage.Visible = true

    local slideOut = TweenService:Create(currentPage,
        TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
        { Position = UDim2.fromScale(slideOffset, 0) }
    )
    local slideIn = TweenService:Create(nextPage,
        TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
        { Position = UDim2.fromScale(0, 0) }
    )

    slideOut:Play()
    slideIn:Play()

    slideOut.Completed:Connect(function()
        currentPage.Visible = false
    end)
end
```

#### Fade Transition

```lua
local function fadeTransition(currentPage: Frame, nextPage: Frame)
    -- Wrap in CanvasGroup for GroupTransparency
    nextPage.GroupTransparency = 1
    nextPage.Visible = true

    local fadeOut = TweenService:Create(currentPage,
        TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { GroupTransparency = 1 }
    )
    local fadeIn = TweenService:Create(nextPage,
        TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { GroupTransparency = 0 }
    )

    fadeOut:Play()
    fadeOut.Completed:Connect(function()
        currentPage.Visible = false
        fadeIn:Play()
    end)
end
```

**Note:** `GroupTransparency` requires the parent to be a `CanvasGroup` instead of a regular `Frame`. `CanvasGroup` fades all descendants as a single unit, preventing the "skeleton effect" where individual elements fade independently.

#### Scale/Pop-In Transition

```lua
local function popIn(element: GuiObject)
    element.AnchorPoint = Vector2.new(0.5, 0.5)
    element.Position = UDim2.fromScale(0.5, 0.5)
    element.Size = UDim2.fromScale(0, 0)
    element.GroupTransparency = 1
    element.Visible = true

    local tween = TweenService:Create(element,
        TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {
            Size = UDim2.fromScale(0.6, 0.7), -- target size
            GroupTransparency = 0
        }
    )
    tween:Play()
end

local function popOut(element: GuiObject)
    local tween = TweenService:Create(element,
        TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        {
            Size = UDim2.fromScale(0, 0),
            GroupTransparency = 1
        }
    )
    tween:Play()
    tween.Completed:Connect(function()
        element.Visible = false
    end)
end
```

### 3.5 Loading Screens and Progress Bars

#### Animated Loading Screen

```lua
local function createLoadingScreen(playerGui: PlayerGui)
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LoadingScreen"
    screenGui.ScreenInsets = Enum.ScreenInsets.None
    screenGui.DisplayOrder = 100
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = playerGui

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    bg.BorderSizePixel = 0
    bg.Parent = screenGui

    -- Progress bar container
    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.fromScale(0.4, 0.01)
    barBg.Position = UDim2.fromScale(0.5, 0.7)
    barBg.AnchorPoint = Vector2.new(0.5, 0.5)
    barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    barBg.BorderSizePixel = 0
    barBg.Parent = bg

    Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

    -- Progress bar fill
    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.fromScale(0, 1)
    barFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg

    Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

    -- Status text
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.fromScale(0.4, 0.04)
    statusLabel.Position = UDim2.fromScale(0.5, 0.66)
    statusLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Loading..."
    statusLabel.TextColor3 = Color3.fromRGB(200, 200, 220)
    statusLabel.TextSize = 18
    statusLabel.FontFace = Font.new("rbxassetid://12187365364")
    statusLabel.Parent = bg

    return {
        gui = screenGui,
        setProgress = function(ratio: number, text: string?)
            TweenService:Create(barFill,
                TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1) }
            ):Play()
            if text then
                statusLabel.Text = text
            end
        end,
        dismiss = function()
            local fadeOut = TweenService:Create(bg,
                TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { BackgroundTransparency = 1 }
            )
            TweenService:Create(barBg,
                TweenInfo.new(0.3, Enum.EasingStyle.Quad),
                { BackgroundTransparency = 1 }
            ):Play()
            TweenService:Create(barFill,
                TweenInfo.new(0.3, Enum.EasingStyle.Quad),
                { BackgroundTransparency = 1 }
            ):Play()
            TweenService:Create(statusLabel,
                TweenInfo.new(0.3, Enum.EasingStyle.Quad),
                { TextTransparency = 1 }
            ):Play()
            fadeOut:Play()
            fadeOut.Completed:Connect(function()
                screenGui:Destroy()
            end)
        end,
    }
end
```

#### Typewriter Text Effect

```lua
local function typewriterEffect(label: TextLabel, text: string, speed: number?)
    local charDelay = speed or 0.03
    label.Text = text
    label.MaxVisibleGraphemes = 0

    for i = 1, utf8.len(text) do
        label.MaxVisibleGraphemes = i
        task.wait(charDelay)
    end
end
```

---

## 4. HUD Design

### 4.1 Health and Mana Bars

Roblox provides a default health bar (`CoreGuiType.Health`), but custom implementations offer better visual integration. The technique uses a clipping frame that masks the inner bar.

#### Clipping-Based Health Bar

```
Hierarchy:
  HealthBarBase (Frame) -- background/border
    UICorner
    HealthBarClipping (Frame) -- ClipsDescendants = true, transparent
      HealthBarFill (Frame or ImageLabel) -- full-size, actual color/texture
        UICorner
```

```lua
local function createHealthBar(parent: GuiObject): { update: (ratio: number) -> () }
    -- Base container
    local base = Instance.new("Frame")
    base.Name = "HealthBar"
    base.Size = UDim2.fromScale(0.2, 0.025)
    base.Position = UDim2.fromScale(0.15, 0.94)
    base.AnchorPoint = Vector2.new(0.5, 0.5)
    base.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    base.BorderSizePixel = 0
    base.Parent = parent
    Instance.new("UICorner", base).CornerRadius = UDim.new(1, 0)

    -- Clipping frame
    local clipping = Instance.new("Frame")
    clipping.Name = "Clipping"
    clipping.Size = UDim2.fromScale(1, 1) -- starts full
    clipping.BackgroundTransparency = 1
    clipping.ClipsDescendants = true
    clipping.BorderSizePixel = 0
    clipping.Parent = base

    -- Fill bar (always full size relative to base, masked by clipping)
    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1) -- initially 1/1 = 1
    fill.BackgroundColor3 = Color3.fromRGB(0, 220, 80)
    fill.BorderSizePixel = 0
    fill.Parent = clipping
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    -- Gradient overlay for polish
    local gradient = Instance.new("UIGradient")
    gradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 0.3),
    })
    gradient.Rotation = 90
    gradient.Parent = fill

    return {
        update = function(ratio: number)
            ratio = math.clamp(ratio, 0, 1)
            -- Animate the clipping width
            TweenService:Create(clipping,
                TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Size = UDim2.fromScale(ratio, 1) }
            ):Play()
            -- Scale fill inversely to maintain visual continuity
            fill.Size = UDim2.fromScale(
                if ratio > 0 then 1 / ratio else 0,
                1
            )

            -- Color based on health level
            local color
            if ratio > 0.5 then
                color = Color3.fromRGB(0, 220, 80)   -- green
            elseif ratio > 0.25 then
                color = Color3.fromRGB(255, 180, 0)   -- yellow/orange
            else
                color = Color3.fromRGB(220, 40, 40)    -- red
            end
            TweenService:Create(fill,
                TweenInfo.new(0.3, Enum.EasingStyle.Quad),
                { BackgroundColor3 = color }
            ):Play()
        end,
    }
end

-- Connect to Humanoid health changes
local humanoid = character:WaitForChild("Humanoid")
local healthBar = createHealthBar(hudGui)

humanoid:GetPropertyChangedSignal("Health"):Connect(function()
    healthBar.update(humanoid.Health / humanoid.MaxHealth)
end)
```

#### Mana/Resource Bar

Same clipping technique, with a different color scheme and potentially a different position:

```lua
-- Position mana bar below health bar
manaBase.Position = UDim2.fromScale(0.15, 0.97)
manaFill.BackgroundColor3 = Color3.fromRGB(60, 100, 255) -- blue for mana
```

### 4.2 Minimap Implementation

Two primary approaches exist for minimaps in Roblox:

#### Approach A: ViewportFrame (3D Rendering)

A `ViewportFrame` renders 3D objects into a 2D viewport using its own camera. This provides a real-time 3D view.

```lua
local function createMinimap(parent: GuiObject, mapRadius: number)
    local container = Instance.new("Frame")
    container.Name = "MinimapContainer"
    container.Size = UDim2.fromScale(0.15, 0.15)
    container.Position = UDim2.fromScale(0.98, 0.02)
    container.AnchorPoint = Vector2.new(1, 0)
    container.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    container.BorderSizePixel = 0
    container.Parent = parent

    Instance.new("UICorner", container).CornerRadius = UDim.new(0.5, 0)
    Instance.new("UIAspectRatioConstraint", container).AspectRatio = 1

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = Color3.fromRGB(80, 80, 100)
    stroke.Parent = container

    local viewport = Instance.new("ViewportFrame")
    viewport.Size = UDim2.fromScale(1, 1)
    viewport.BackgroundTransparency = 1
    viewport.Parent = container

    local camera = Instance.new("Camera")
    camera.FieldOfView = 10 -- near-orthographic for top-down view
    viewport.CurrentCamera = camera
    camera.Parent = viewport

    -- Player indicator (centered dot)
    local playerDot = Instance.new("Frame")
    playerDot.Size = UDim2.fromScale(0.05, 0.05)
    playerDot.Position = UDim2.fromScale(0.5, 0.5)
    playerDot.AnchorPoint = Vector2.new(0.5, 0.5)
    playerDot.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    playerDot.ZIndex = 10
    playerDot.Parent = container
    Instance.new("UICorner", playerDot).CornerRadius = UDim.new(1, 0)

    -- Update camera each frame
    local RunService = game:GetService("RunService")
    RunService.RenderStepped:Connect(function()
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            local pos = rootPart.Position
            camera.CFrame = CFrame.new(
                Vector3.new(pos.X, pos.Y + mapRadius * 1.2, pos.Z),
                pos
            )
        end
    end)

    return {
        viewport = viewport,
        addObject = function(part: BasePart)
            local clone = part:Clone()
            clone.Parent = viewport
        end,
    }
end
```

**Performance considerations:**
- ViewportFrame re-renders every frame, which is expensive
- Limit the number of objects cloned into the viewport
- Use `Region3` or spatial queries to only include nearby geometry
- Consider reducing update frequency to every few frames

#### Approach B: Image-Based Minimap (Better Performance)

Pre-render a top-down image of the map and use `ImageLabel` with a moving player indicator:

```lua
local function createImageMinimap(parent: GuiObject, mapImage: string, worldSize: Vector2)
    local container = Instance.new("Frame")
    container.Name = "Minimap"
    container.Size = UDim2.fromScale(0.15, 0.15)
    container.Position = UDim2.fromScale(0.98, 0.02)
    container.AnchorPoint = Vector2.new(1, 0)
    container.ClipsDescendants = true
    container.Parent = parent
    Instance.new("UICorner", container).CornerRadius = UDim.new(0.5, 0)
    Instance.new("UIAspectRatioConstraint", container).AspectRatio = 1

    local mapLabel = Instance.new("ImageLabel")
    mapLabel.Name = "MapImage"
    mapLabel.Image = mapImage
    mapLabel.Size = UDim2.fromScale(3, 3) -- larger than container for scrolling
    mapLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    mapLabel.Position = UDim2.fromScale(0.5, 0.5)
    mapLabel.BackgroundTransparency = 1
    mapLabel.Parent = container

    local playerDot = Instance.new("Frame")
    playerDot.Size = UDim2.fromScale(0.06, 0.06)
    playerDot.Position = UDim2.fromScale(0.5, 0.5)
    playerDot.AnchorPoint = Vector2.new(0.5, 0.5)
    playerDot.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    playerDot.ZIndex = 10
    playerDot.Parent = container
    Instance.new("UICorner", playerDot).CornerRadius = UDim.new(1, 0)

    -- Update map position based on player world position
    local RunService = game:GetService("RunService")
    RunService.RenderStepped:Connect(function()
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            local pos = rootPart.Position
            -- Convert world position to map UV coordinates
            local u = (pos.X / worldSize.X) + 0.5
            local v = (pos.Z / worldSize.Y) + 0.5
            mapLabel.Position = UDim2.fromScale(0.5 - (u - 0.5) * 3, 0.5 - (v - 0.5) * 3)
        end
    end)
end
```

### 4.3 Inventory System

A custom inventory system replaces the default backpack with a styled grid UI.

```lua
-- Disable default backpack
local StarterGui = game:GetService("StarterGui")
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

local function createInventoryUI(parent: GuiObject, columns: number, slotSize: number)
    local container = Instance.new("Frame")
    container.Name = "InventoryPanel"
    container.Size = UDim2.fromScale(0.5, 0.6)
    container.Position = UDim2.fromScale(0.5, 0.5)
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    container.BackgroundTransparency = 0.05
    container.BorderSizePixel = 0
    container.Visible = false
    container.Parent = parent

    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 12)
    Instance.new("UIStroke", container).Color = Color3.fromRGB(60, 60, 80)

    -- Header
    local header = Instance.new("TextLabel")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundTransparency = 1
    header.Text = "Inventory"
    header.TextColor3 = Color3.fromRGB(220, 220, 240)
    header.TextSize = 22
    header.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
    header.Parent = container

    -- Scrollable grid area
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "ItemGrid"
    scrollFrame.Size = UDim2.new(1, -20, 1, -50)
    scrollFrame.Position = UDim2.new(0, 10, 0, 45)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.ScrollBarThickness = 4
    scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
    scrollFrame.CanvasSize = UDim2.fromScale(0, 0) -- auto-set by layout
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.Parent = container

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.fromOffset(slotSize, slotSize)
    grid.CellPadding = UDim2.fromOffset(4, 4)
    grid.FillDirection = Enum.FillDirection.Horizontal
    grid.FillDirectionMaxCells = columns
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = scrollFrame

    -- Create empty slots
    local slots = {}
    local function createSlot(index: number): Frame
        local slot = Instance.new("Frame")
        slot.Name = "Slot_" .. index
        slot.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
        slot.BorderSizePixel = 0
        slot.LayoutOrder = index
        slot.Parent = scrollFrame

        Instance.new("UICorner", slot).CornerRadius = UDim.new(0, 6)

        local icon = Instance.new("ImageLabel")
        icon.Name = "Icon"
        icon.Size = UDim2.fromScale(0.8, 0.8)
        icon.Position = UDim2.fromScale(0.5, 0.5)
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        icon.BackgroundTransparency = 1
        icon.ImageTransparency = 1 -- hidden until item assigned
        icon.Parent = slot

        local countLabel = Instance.new("TextLabel")
        countLabel.Name = "Count"
        countLabel.Size = UDim2.fromScale(0.4, 0.25)
        countLabel.Position = UDim2.fromScale(0.95, 0.95)
        countLabel.AnchorPoint = Vector2.new(1, 1)
        countLabel.BackgroundTransparency = 1
        countLabel.Text = ""
        countLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        countLabel.TextSize = 14
        countLabel.TextXAlignment = Enum.TextXAlignment.Right
        countLabel.Parent = slot

        slots[index] = slot
        return slot
    end

    return {
        container = container,
        createSlot = createSlot,
        slots = slots,
        toggle = function()
            container.Visible = not container.Visible
        end,
    }
end
```

### 4.4 Hotbar / Action Bar

The hotbar displays equipped items at the bottom of the screen with number-key shortcuts.

```lua
local function createHotbar(parent: GuiObject, slotCount: number)
    local bar = Instance.new("Frame")
    bar.Name = "Hotbar"
    bar.Size = UDim2.fromScale(0.4, 0.07)
    bar.Position = UDim2.fromScale(0.5, 0.97)
    bar.AnchorPoint = Vector2.new(0.5, 1)
    bar.BackgroundTransparency = 1
    bar.Parent = parent

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Padding = UDim.new(0, 4)
    layout.Parent = bar

    local slots = {}
    for i = 1, slotCount do
        local slot = Instance.new("ImageButton")
        slot.Name = "HotbarSlot_" .. i
        slot.Size = UDim2.fromScale(1 / slotCount - 0.02, 1)
        slot.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
        slot.BackgroundTransparency = 0.2
        slot.BorderSizePixel = 0
        slot.LayoutOrder = i
        slot.Image = "" -- set by item
        slot.Parent = bar

        Instance.new("UICorner", slot).CornerRadius = UDim.new(0, 8)
        Instance.new("UIAspectRatioConstraint", slot).AspectRatio = 1

        -- Key number label
        local keyLabel = Instance.new("TextLabel")
        keyLabel.Name = "KeyLabel"
        keyLabel.Size = UDim2.fromScale(0.3, 0.25)
        keyLabel.Position = UDim2.fromScale(0.05, 0.05)
        keyLabel.BackgroundTransparency = 1
        keyLabel.Text = tostring(i)
        keyLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
        keyLabel.TextSize = 12
        keyLabel.TextXAlignment = Enum.TextXAlignment.Left
        keyLabel.TextYAlignment = Enum.TextYAlignment.Top
        keyLabel.Parent = slot

        -- Selection highlight (hidden by default)
        local highlight = Instance.new("UIStroke")
        highlight.Name = "SelectionHighlight"
        highlight.Color = Color3.fromRGB(255, 200, 50)
        highlight.Thickness = 2
        highlight.Transparency = 1
        highlight.Parent = slot

        slots[i] = { slot = slot, highlight = highlight }
    end

    return {
        bar = bar,
        slots = slots,
        selectSlot = function(index: number)
            for i, slotData in slots do
                local targetTransparency = if i == index then 0 else 1
                TweenService:Create(slotData.highlight,
                    TweenInfo.new(0.15),
                    { Transparency = targetTransparency }
                ):Play()
            end
        end,
    }
end
```

### 4.5 Notifications and Toast Messages

Since `ToastNotificationService` is reserved for Roblox core scripts, custom notification systems must be built.

```lua
local function createNotificationSystem(parent: GuiObject)
    local container = Instance.new("Frame")
    container.Name = "NotificationContainer"
    container.Size = UDim2.fromScale(0.25, 0.5)
    container.Position = UDim2.fromScale(0.99, 0.15)
    container.AnchorPoint = Vector2.new(1, 0)
    container.BackgroundTransparency = 1
    container.ClipsDescendants = false
    container.Parent = parent

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Top
    layout.Padding = UDim.new(0, 6)
    layout.Parent = container

    local nextOrder = 0

    local function notify(text: string, color: Color3?, duration: number?)
        local notifColor = color or Color3.fromRGB(40, 40, 60)
        local lifetime = duration or 4

        nextOrder += 1

        local toast = Instance.new("Frame")
        toast.Name = "Toast_" .. nextOrder
        toast.Size = UDim2.new(1, 0, 0, 40)
        toast.BackgroundColor3 = notifColor
        toast.BackgroundTransparency = 0.1
        toast.BorderSizePixel = 0
        toast.LayoutOrder = nextOrder
        toast.Parent = container

        Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 8)
        Instance.new("UIPadding", toast).PaddingLeft = UDim.new(0, 12)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(240, 240, 255)
        label.TextSize = 14
        label.TextWrapped = true
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.FontFace = Font.new("rbxassetid://12187365364")
        label.Parent = toast

        -- Slide in from right
        local originalPos = toast.Position
        toast.Position = originalPos + UDim2.fromOffset(300, 0)
        TweenService:Create(toast,
            TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Position = originalPos }
        ):Play()

        -- Auto-dismiss
        task.delay(lifetime, function()
            if toast.Parent then
                local fadeOut = TweenService:Create(toast,
                    TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                    { BackgroundTransparency = 1 }
                )
                TweenService:Create(label,
                    TweenInfo.new(0.3),
                    { TextTransparency = 1 }
                ):Play()
                fadeOut:Play()
                fadeOut.Completed:Connect(function()
                    toast:Destroy()
                end)
            end
        end)
    end

    return {
        notify = notify,
        success = function(text: string)
            notify(text, Color3.fromRGB(30, 120, 60), 3)
        end,
        warning = function(text: string)
            notify(text, Color3.fromRGB(180, 130, 20), 5)
        end,
        error = function(text: string)
            notify(text, Color3.fromRGB(180, 40, 40), 6)
        end,
    }
end
```

### 4.6 Dialog / Conversation System

NPC dialog systems use a combination of UI layout and typewriter text effects.

```lua
local function createDialogUI(parent: GuiObject)
    -- Dialog box at bottom of screen
    local dialogBox = Instance.new("CanvasGroup")
    dialogBox.Name = "DialogBox"
    dialogBox.Size = UDim2.fromScale(0.6, 0.2)
    dialogBox.Position = UDim2.fromScale(0.5, 0.92)
    dialogBox.AnchorPoint = Vector2.new(0.5, 1)
    dialogBox.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    dialogBox.BackgroundTransparency = 0.05
    dialogBox.BorderSizePixel = 0
    dialogBox.GroupTransparency = 1 -- start hidden
    dialogBox.Visible = false
    dialogBox.Parent = parent

    Instance.new("UICorner", dialogBox).CornerRadius = UDim.new(0, 12)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80, 80, 120)
    stroke.Thickness = 1.5
    stroke.Parent = dialogBox

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 16)
    padding.PaddingBottom = UDim.new(0, 16)
    padding.PaddingLeft = UDim.new(0, 20)
    padding.PaddingRight = UDim.new(0, 20)
    padding.Parent = dialogBox

    -- Speaker name
    local speakerLabel = Instance.new("TextLabel")
    speakerLabel.Name = "Speaker"
    speakerLabel.Size = UDim2.new(1, 0, 0, 20)
    speakerLabel.BackgroundTransparency = 1
    speakerLabel.Text = ""
    speakerLabel.TextColor3 = Color3.fromRGB(100, 180, 255)
    speakerLabel.TextSize = 16
    speakerLabel.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
    speakerLabel.TextXAlignment = Enum.TextXAlignment.Left
    speakerLabel.Parent = dialogBox

    -- Dialog text
    local dialogText = Instance.new("TextLabel")
    dialogText.Name = "DialogText"
    dialogText.Size = UDim2.new(1, 0, 1, -30)
    dialogText.Position = UDim2.new(0, 0, 0, 28)
    dialogText.BackgroundTransparency = 1
    dialogText.Text = ""
    dialogText.TextColor3 = Color3.fromRGB(220, 220, 240)
    dialogText.TextSize = 16
    dialogText.TextWrapped = true
    dialogText.TextXAlignment = Enum.TextXAlignment.Left
    dialogText.TextYAlignment = Enum.TextYAlignment.Top
    dialogText.FontFace = Font.new("rbxassetid://12187365364")
    dialogText.Parent = dialogBox

    -- Continue indicator
    local continueIndicator = Instance.new("TextLabel")
    continueIndicator.Name = "ContinueIndicator"
    continueIndicator.Size = UDim2.fromOffset(20, 20)
    continueIndicator.Position = UDim2.fromScale(0.98, 0.95)
    continueIndicator.AnchorPoint = Vector2.new(1, 1)
    continueIndicator.BackgroundTransparency = 1
    continueIndicator.Text = "▼"
    continueIndicator.TextColor3 = Color3.fromRGB(180, 180, 200)
    continueIndicator.TextSize = 14
    continueIndicator.Visible = false
    continueIndicator.Parent = dialogBox

    -- Choice buttons container
    local choicesFrame = Instance.new("Frame")
    choicesFrame.Name = "Choices"
    choicesFrame.Size = UDim2.new(1, 0, 0, 0)
    choicesFrame.Position = UDim2.new(0, 0, 1, 8)
    choicesFrame.BackgroundTransparency = 1
    choicesFrame.AutomaticSize = Enum.AutomaticSize.Y
    choicesFrame.Visible = false
    choicesFrame.Parent = dialogBox

    local choiceLayout = Instance.new("UIListLayout")
    choiceLayout.Padding = UDim.new(0, 4)
    choiceLayout.Parent = choicesFrame

    local isTyping = false
    local skipRequested = false

    -- Show dialog with typewriter effect
    local function showLine(speaker: string, text: string)
        speakerLabel.Text = speaker
        dialogText.Text = text
        dialogText.MaxVisibleGraphemes = 0
        continueIndicator.Visible = false
        isTyping = true
        skipRequested = false

        for i = 1, utf8.len(text) do
            if skipRequested then
                dialogText.MaxVisibleGraphemes = -1
                break
            end
            dialogText.MaxVisibleGraphemes = i
            task.wait(0.03)
        end

        dialogText.MaxVisibleGraphemes = -1
        isTyping = false
        continueIndicator.Visible = true
    end

    local function show()
        dialogBox.Visible = true
        TweenService:Create(dialogBox,
            TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { GroupTransparency = 0 }
        ):Play()
    end

    local function hide()
        local tween = TweenService:Create(dialogBox,
            TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { GroupTransparency = 1 }
        )
        tween:Play()
        tween.Completed:Connect(function()
            dialogBox.Visible = false
        end)
    end

    return {
        show = show,
        hide = hide,
        showLine = showLine,
        skip = function()
            if isTyping then
                skipRequested = true
            end
        end,
        showChoices = function(choices: { { text: string, callback: () -> () } })
            -- Clear existing choices
            for _, child in choicesFrame:GetChildren() do
                if child:IsA("TextButton") then
                    child:Destroy()
                end
            end
            -- Create choice buttons
            for i, choice in choices do
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, 0, 0, 32)
                btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
                btn.BorderSizePixel = 0
                btn.Text = choice.text
                btn.TextColor3 = Color3.fromRGB(220, 220, 240)
                btn.TextSize = 14
                btn.FontFace = Font.new("rbxassetid://12187365364")
                btn.LayoutOrder = i
                btn.Parent = choicesFrame

                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

                btn.Activated:Connect(function()
                    choicesFrame.Visible = false
                    choice.callback()
                end)
            end
            choicesFrame.Visible = true
        end,
    }
end
```

### 4.7 Quest Tracker

```lua
local function createQuestTracker(parent: GuiObject)
    local tracker = Instance.new("Frame")
    tracker.Name = "QuestTracker"
    tracker.Size = UDim2.fromScale(0.22, 0.3)
    tracker.Position = UDim2.fromScale(0.99, 0.35)
    tracker.AnchorPoint = Vector2.new(1, 0)
    tracker.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    tracker.BackgroundTransparency = 0.3
    tracker.BorderSizePixel = 0
    tracker.Parent = parent

    Instance.new("UICorner", tracker).CornerRadius = UDim.new(0, 8)

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.PaddingBottom = UDim.new(0, 8)
    padding.Parent = tracker

    local headerLabel = Instance.new("TextLabel")
    headerLabel.Name = "Header"
    headerLabel.Size = UDim2.new(1, 0, 0, 20)
    headerLabel.BackgroundTransparency = 1
    headerLabel.Text = "QUESTS"
    headerLabel.TextColor3 = Color3.fromRGB(200, 180, 100)
    headerLabel.TextSize = 14
    headerLabel.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
    headerLabel.TextXAlignment = Enum.TextXAlignment.Left
    headerLabel.Parent = tracker

    local questList = Instance.new("Frame")
    questList.Name = "QuestList"
    questList.Size = UDim2.new(1, 0, 1, -24)
    questList.Position = UDim2.new(0, 0, 0, 24)
    questList.BackgroundTransparency = 1
    questList.Parent = tracker

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 6)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = questList

    local function addQuest(questId: string, title: string, objectives: { { text: string, current: number, target: number } })
        local questFrame = Instance.new("Frame")
        questFrame.Name = questId
        questFrame.Size = UDim2.new(1, 0, 0, 0)
        questFrame.AutomaticSize = Enum.AutomaticSize.Y
        questFrame.BackgroundTransparency = 1
        questFrame.Parent = questList

        local innerLayout = Instance.new("UIListLayout")
        innerLayout.Padding = UDim.new(0, 2)
        innerLayout.Parent = questFrame

        local titleLabel = Instance.new("TextLabel")
        titleLabel.Size = UDim2.new(1, 0, 0, 16)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Text = title
        titleLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
        titleLabel.TextSize = 13
        titleLabel.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold)
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.LayoutOrder = 0
        titleLabel.Parent = questFrame

        for i, obj in objectives do
            local objLabel = Instance.new("TextLabel")
            objLabel.Name = "Objective_" .. i
            objLabel.Size = UDim2.new(1, 0, 0, 14)
            objLabel.BackgroundTransparency = 1
            objLabel.RichText = true
            objLabel.Text = string.format(
                '  <font color="#888899">%s</font> <font color="#aaaacc">%d/%d</font>',
                obj.text, obj.current, obj.target
            )
            objLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
            objLabel.TextSize = 12
            objLabel.TextXAlignment = Enum.TextXAlignment.Left
            objLabel.LayoutOrder = i
            objLabel.Parent = questFrame
        end

        return questFrame
    end

    local function updateObjective(questId: string, objectiveIndex: number, current: number, target: number)
        local questFrame = questList:FindFirstChild(questId)
        if questFrame then
            local objLabel = questFrame:FindFirstChild("Objective_" .. objectiveIndex)
            if objLabel then
                local completed = current >= target
                local color = if completed then "#66cc66" else "#888899"
                local prefix = if completed then "  [DONE] " else "  "
                objLabel.Text = string.format(
                    '<font color="%s">%s%s</font> <font color="#aaaacc">%d/%d</font>',
                    color, prefix, objLabel.Text:match(">(.+)</font>") or "", current, target
                )
            end
        end
    end

    return {
        tracker = tracker,
        addQuest = addQuest,
        updateObjective = updateObjective,
        removeQuest = function(questId: string)
            local questFrame = questList:FindFirstChild(questId)
            if questFrame then
                questFrame:Destroy()
            end
        end,
    }
end
```

---

## 5. Menu Design

### 5.1 Main Menu Patterns

The main menu is the player's first impression. It should establish the game's visual identity while providing clear navigation.

**Structure:**

```lua
local function createMainMenu(playerGui: PlayerGui)
    -- Full-screen background
    local bgGui = Instance.new("ScreenGui")
    bgGui.Name = "MainMenuBG"
    bgGui.ScreenInsets = Enum.ScreenInsets.None
    bgGui.DisplayOrder = 50
    bgGui.ResetOnSpawn = false
    bgGui.Parent = playerGui

    local bg = Instance.new("ImageLabel")
    bg.Size = UDim2.fromScale(1, 1)
    bg.Image = "rbxassetid://BACKGROUND_IMAGE_ID"
    bg.ScaleType = Enum.ScaleType.Crop
    bg.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
    bg.Parent = bgGui

    -- Darkening overlay
    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.4
    overlay.BorderSizePixel = 0
    overlay.Parent = bg

    -- Menu content GUI (respects safe areas)
    local menuGui = Instance.new("ScreenGui")
    menuGui.Name = "MainMenu"
    menuGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
    menuGui.DisplayOrder = 51
    menuGui.ResetOnSpawn = false
    menuGui.Parent = playerGui

    -- Game title
    local title = Instance.new("TextLabel")
    title.Size = UDim2.fromScale(0.6, 0.12)
    title.Position = UDim2.fromScale(0.5, 0.15)
    title.AnchorPoint = Vector2.new(0.5, 0.5)
    title.BackgroundTransparency = 1
    title.Text = "GAME TITLE"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextScaled = true
    title.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Black)
    title.Parent = menuGui

    -- Button container (centered, stacked vertically)
    local buttonContainer = Instance.new("Frame")
    buttonContainer.Size = UDim2.fromScale(0.2, 0.35)
    buttonContainer.Position = UDim2.fromScale(0.5, 0.55)
    buttonContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    buttonContainer.BackgroundTransparency = 1
    buttonContainer.Parent = menuGui

    local buttonLayout = Instance.new("UIListLayout")
    buttonLayout.FillDirection = Enum.FillDirection.Vertical
    buttonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    buttonLayout.Padding = UDim.new(0, 10)
    buttonLayout.Parent = buttonContainer

    -- Reusable menu button factory
    local function createMenuButton(text: string, order: number): TextButton
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 48)
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 65)
        btn.BackgroundTransparency = 0.15
        btn.BorderSizePixel = 0
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(220, 220, 240)
        btn.TextSize = 20
        btn.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold)
        btn.LayoutOrder = order
        btn.AutoButtonColor = false
        btn.Parent = buttonContainer

        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

        -- Hover effects
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(60, 60, 100),
                BackgroundTransparency = 0
            }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(40, 40, 65),
                BackgroundTransparency = 0.15
            }):Play()
        end)

        return btn
    end

    local playBtn = createMenuButton("PLAY", 1)
    local shopBtn = createMenuButton("SHOP", 2)
    local settingsBtn = createMenuButton("SETTINGS", 3)
    local creditsBtn = createMenuButton("CREDITS", 4)

    return {
        playButton = playBtn,
        shopButton = shopBtn,
        settingsButton = settingsBtn,
        creditsButton = creditsBtn,
        dismiss = function()
            -- Fade out both GUIs
            TweenService:Create(overlay, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
            for _, child in menuGui:GetDescendants() do
                if child:IsA("GuiObject") then
                    pcall(function()
                        TweenService:Create(child, TweenInfo.new(0.3), {
                            BackgroundTransparency = 1,
                            TextTransparency = 1,
                            ImageTransparency = 1,
                        }):Play()
                    end)
                end
            end
            task.delay(0.5, function()
                bgGui:Destroy()
                menuGui:Destroy()
            end)
        end,
    }
end
```

### 5.2 Settings Menu

```lua
local function createSettingsMenu(parent: GuiObject)
    local panel = Instance.new("CanvasGroup")
    panel.Name = "SettingsPanel"
    panel.Size = UDim2.fromScale(0.5, 0.7)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
    panel.BorderSizePixel = 0
    panel.Visible = false
    panel.GroupTransparency = 1
    panel.Parent = parent

    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

    -- Header
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 50)
    header.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    header.BorderSizePixel = 0
    header.Parent = panel
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

    local headerTitle = Instance.new("TextLabel")
    headerTitle.Size = UDim2.fromScale(0.8, 1)
    headerTitle.Position = UDim2.fromScale(0.05, 0)
    headerTitle.BackgroundTransparency = 1
    headerTitle.Text = "Settings"
    headerTitle.TextColor3 = Color3.fromRGB(220, 220, 240)
    headerTitle.TextSize = 22
    headerTitle.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
    headerTitle.TextXAlignment = Enum.TextXAlignment.Left
    headerTitle.Parent = header

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(36, 36)
    closeBtn.Position = UDim2.new(1, -8, 0.5, 0)
    closeBtn.AnchorPoint = Vector2.new(1, 0.5)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(180, 180, 200)
    closeBtn.TextSize = 20
    closeBtn.Parent = header

    -- Settings content area with scrolling
    local content = Instance.new("ScrollingFrame")
    content.Size = UDim2.new(1, -24, 1, -62)
    content.Position = UDim2.new(0, 12, 0, 56)
    content.BackgroundTransparency = 1
    content.ScrollBarThickness = 3
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.Parent = panel

    local contentLayout = Instance.new("UIListLayout")
    contentLayout.Padding = UDim.new(0, 8)
    contentLayout.Parent = content

    -- Reusable setting row factory
    local function createSliderSetting(label: string, order: number, default: number): Frame
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 40)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order
        row.Parent = content

        local rowLayout = Instance.new("UIListLayout")
        rowLayout.FillDirection = Enum.FillDirection.Horizontal
        rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        rowLayout.Padding = UDim.new(0, 8)
        rowLayout.Parent = row

        local labelText = Instance.new("TextLabel")
        labelText.Size = UDim2.new(0, 120, 1, 0)
        labelText.BackgroundTransparency = 1
        labelText.Text = label
        labelText.TextColor3 = Color3.fromRGB(200, 200, 220)
        labelText.TextSize = 14
        labelText.TextXAlignment = Enum.TextXAlignment.Left
        labelText.LayoutOrder = 1
        labelText.Parent = row

        -- Slider track
        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, -180, 0, 6)
        track.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
        track.BorderSizePixel = 0
        track.LayoutOrder = 2
        track.Parent = row
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(default, 1)
        fill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
        fill.BorderSizePixel = 0
        fill.Parent = track
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        local valueLabel = Instance.new("TextLabel")
        valueLabel.Size = UDim2.new(0, 40, 1, 0)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text = tostring(math.floor(default * 100)) .. "%"
        valueLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
        valueLabel.TextSize = 14
        valueLabel.LayoutOrder = 3
        valueLabel.Parent = row

        return row
    end

    local function createToggleSetting(label: string, order: number, default: boolean): Frame
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 40)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order
        row.Parent = content

        local labelText = Instance.new("TextLabel")
        labelText.Size = UDim2.new(1, -60, 1, 0)
        labelText.BackgroundTransparency = 1
        labelText.Text = label
        labelText.TextColor3 = Color3.fromRGB(200, 200, 220)
        labelText.TextSize = 14
        labelText.TextXAlignment = Enum.TextXAlignment.Left
        labelText.Parent = row

        local toggleBg = Instance.new("TextButton")
        toggleBg.Size = UDim2.fromOffset(48, 26)
        toggleBg.Position = UDim2.new(1, 0, 0.5, 0)
        toggleBg.AnchorPoint = Vector2.new(1, 0.5)
        toggleBg.BackgroundColor3 = if default then Color3.fromRGB(0, 150, 255) else Color3.fromRGB(60, 60, 80)
        toggleBg.BorderSizePixel = 0
        toggleBg.Text = ""
        toggleBg.Parent = row
        Instance.new("UICorner", toggleBg).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(20, 20)
        knob.Position = if default then UDim2.new(1, -3, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
        knob.AnchorPoint = if default then Vector2.new(1, 0.5) else Vector2.new(0, 0.5)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.Parent = toggleBg
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        local isOn = default
        toggleBg.Activated:Connect(function()
            isOn = not isOn
            TweenService:Create(toggleBg, TweenInfo.new(0.2), {
                BackgroundColor3 = if isOn then Color3.fromRGB(0, 150, 255) else Color3.fromRGB(60, 60, 80)
            }):Play()
            TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = if isOn then UDim2.new(1, -3, 0.5, 0) else UDim2.new(0, 3, 0.5, 0),
                AnchorPoint = if isOn then Vector2.new(1, 0.5) else Vector2.new(0, 0.5)
            }):Play()
        end)

        return row
    end

    -- Create settings
    createSliderSetting("Master Volume", 1, 0.8)
    createSliderSetting("Music Volume", 2, 0.5)
    createSliderSetting("SFX Volume", 3, 0.7)
    createToggleSetting("Fullscreen", 4, false)
    createToggleSetting("Show FPS", 5, false)
    createToggleSetting("Reduced Motion", 6, false)
    createToggleSetting("Screen Shake", 7, true)

    -- Open/close animations
    local function open()
        panel.Visible = true
        panel.Size = UDim2.fromScale(0.45, 0.65)
        TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.fromScale(0.5, 0.7),
            GroupTransparency = 0
        }):Play()
    end

    local function close()
        local tween = TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            GroupTransparency = 1
        })
        tween:Play()
        tween.Completed:Connect(function()
            panel.Visible = false
        end)
    end

    closeBtn.Activated:Connect(close)

    return { open = open, close = close, panel = panel }
end
```

### 5.3 Shop / Store Interface

```lua
local function createShopUI(parent: GuiObject)
    local shop = Instance.new("CanvasGroup")
    shop.Name = "ShopPanel"
    shop.Size = UDim2.fromScale(0.7, 0.8)
    shop.Position = UDim2.fromScale(0.5, 0.5)
    shop.AnchorPoint = Vector2.new(0.5, 0.5)
    shop.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    shop.BorderSizePixel = 0
    shop.Visible = false
    shop.Parent = parent

    Instance.new("UICorner", shop).CornerRadius = UDim.new(0, 12)

    -- Left panel: Category tabs (vertical)
    local categoryPanel = Instance.new("Frame")
    categoryPanel.Size = UDim2.fromScale(0.18, 1)
    categoryPanel.BackgroundColor3 = Color3.fromRGB(15, 15, 28)
    categoryPanel.BorderSizePixel = 0
    categoryPanel.Parent = shop

    local catLayout = Instance.new("UIListLayout")
    catLayout.Padding = UDim.new(0, 2)
    catLayout.Parent = categoryPanel

    -- Right panel: Item grid
    local itemPanel = Instance.new("ScrollingFrame")
    itemPanel.Size = UDim2.new(0.82, -16, 1, -60)
    itemPanel.Position = UDim2.new(0.18, 8, 0, 50)
    itemPanel.BackgroundTransparency = 1
    itemPanel.ScrollBarThickness = 3
    itemPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
    itemPanel.Parent = shop

    local itemGrid = Instance.new("UIGridLayout")
    itemGrid.CellSize = UDim2.fromOffset(140, 180)
    itemGrid.CellPadding = UDim2.fromOffset(8, 8)
    itemGrid.Parent = itemPanel

    -- Currency display
    local currencyFrame = Instance.new("Frame")
    currencyFrame.Size = UDim2.new(0.2, 0, 0, 36)
    currencyFrame.Position = UDim2.new(0.98, 0, 0, 8)
    currencyFrame.AnchorPoint = Vector2.new(1, 0)
    currencyFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
    currencyFrame.BorderSizePixel = 0
    currencyFrame.Parent = shop
    Instance.new("UICorner", currencyFrame).CornerRadius = UDim.new(0, 8)

    local coinIcon = Instance.new("ImageLabel")
    coinIcon.Size = UDim2.fromOffset(24, 24)
    coinIcon.Position = UDim2.new(0, 8, 0.5, 0)
    coinIcon.AnchorPoint = Vector2.new(0, 0.5)
    coinIcon.BackgroundTransparency = 1
    coinIcon.Image = "rbxassetid://COIN_ICON_ID"
    coinIcon.Parent = currencyFrame

    local coinLabel = Instance.new("TextLabel")
    coinLabel.Size = UDim2.new(1, -40, 1, 0)
    coinLabel.Position = UDim2.new(0, 36, 0, 0)
    coinLabel.BackgroundTransparency = 1
    coinLabel.Text = "1,250"
    coinLabel.TextColor3 = Color3.fromRGB(255, 220, 80)
    coinLabel.TextSize = 18
    coinLabel.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
    coinLabel.TextXAlignment = Enum.TextXAlignment.Left
    coinLabel.Parent = currencyFrame

    -- Item card factory
    local function createItemCard(itemData: { name: string, price: number, icon: string, rarity: string })
        local card = Instance.new("TextButton")
        card.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
        card.BorderSizePixel = 0
        card.Text = ""
        card.AutoButtonColor = false
        card.Parent = itemPanel

        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

        -- Rarity border
        local rarityColors = {
            Common = Color3.fromRGB(150, 150, 150),
            Rare = Color3.fromRGB(50, 120, 255),
            Epic = Color3.fromRGB(160, 50, 255),
            Legendary = Color3.fromRGB(255, 170, 0),
        }
        local rarityStroke = Instance.new("UIStroke")
        rarityStroke.Color = rarityColors[itemData.rarity] or rarityColors.Common
        rarityStroke.Thickness = 1.5
        rarityStroke.Parent = card

        -- Item icon
        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.new(0.8, 0, 0.55, 0)
        icon.Position = UDim2.fromScale(0.5, 0.05)
        icon.AnchorPoint = Vector2.new(0.5, 0)
        icon.BackgroundTransparency = 1
        icon.Image = itemData.icon
        icon.Parent = card

        -- Item name
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(0.9, 0, 0, 18)
        nameLabel.Position = UDim2.fromScale(0.5, 0.65)
        nameLabel.AnchorPoint = Vector2.new(0.5, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = itemData.name
        nameLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
        nameLabel.TextSize = 14
        nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
        nameLabel.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold)
        nameLabel.Parent = card

        -- Price
        local priceLabel = Instance.new("TextLabel")
        priceLabel.Size = UDim2.new(0.9, 0, 0, 20)
        priceLabel.Position = UDim2.fromScale(0.5, 0.82)
        priceLabel.AnchorPoint = Vector2.new(0.5, 0)
        priceLabel.BackgroundTransparency = 1
        priceLabel.Text = tostring(itemData.price)
        priceLabel.TextColor3 = Color3.fromRGB(255, 220, 80)
        priceLabel.TextSize = 16
        priceLabel.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold)
        priceLabel.Parent = card

        -- Hover effect
        card.MouseEnter:Connect(function()
            TweenService:Create(card, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(50, 50, 75)
            }):Play()
        end)
        card.MouseLeave:Connect(function()
            TweenService:Create(card, TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(35, 35, 55)
            }):Play()
        end)

        return card
    end

    return {
        shop = shop,
        createItemCard = createItemCard,
        updateCurrency = function(amount: number)
            coinLabel.Text = tostring(amount)
        end,
    }
end
```

### 5.4 Character Customization Screen

```lua
-- Uses a ViewportFrame to display the character model
local function createCharacterCustomization(parent: GuiObject)
    local panel = Instance.new("Frame")
    panel.Name = "CustomizationPanel"
    panel.Size = UDim2.fromScale(0.8, 0.85)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    panel.BorderSizePixel = 0
    panel.Parent = parent
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

    -- Left: Character viewport
    local viewport = Instance.new("ViewportFrame")
    viewport.Size = UDim2.fromScale(0.4, 0.85)
    viewport.Position = UDim2.fromScale(0.02, 0.5)
    viewport.AnchorPoint = Vector2.new(0, 0.5)
    viewport.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    viewport.BorderSizePixel = 0
    viewport.Parent = panel
    Instance.new("UICorner", viewport).CornerRadius = UDim.new(0, 8)

    local vpCamera = Instance.new("Camera")
    viewport.CurrentCamera = vpCamera
    vpCamera.Parent = viewport
    -- Position camera to frame the character
    vpCamera.CFrame = CFrame.new(Vector3.new(0, 2, -5), Vector3.new(0, 2, 0))

    -- Right: Category tabs + options grid
    local tabContainer = Instance.new("Frame")
    tabContainer.Size = UDim2.fromScale(0.54, 0.06)
    tabContainer.Position = UDim2.fromScale(0.44, 0.05)
    tabContainer.BackgroundTransparency = 1
    tabContainer.Parent = panel

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.Parent = tabContainer

    local categories = {"Hair", "Face", "Top", "Bottom", "Shoes", "Accessories"}
    for i, cat in categories do
        local tab = Instance.new("TextButton")
        tab.Size = UDim2.new(0, 0, 1, 0)
        tab.Text = cat
        tab.TextColor3 = Color3.fromRGB(180, 180, 200)
        tab.TextSize = 14
        tab.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
        tab.BorderSizePixel = 0
        tab.LayoutOrder = i
        tab.Parent = tabContainer
        Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 6)
    end

    -- Options scroll area
    local optionsScroll = Instance.new("ScrollingFrame")
    optionsScroll.Size = UDim2.fromScale(0.54, 0.75)
    optionsScroll.Position = UDim2.fromScale(0.44, 0.14)
    optionsScroll.BackgroundTransparency = 1
    optionsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    optionsScroll.ScrollBarThickness = 3
    optionsScroll.Parent = panel

    local optionsGrid = Instance.new("UIGridLayout")
    optionsGrid.CellSize = UDim2.fromOffset(80, 80)
    optionsGrid.CellPadding = UDim2.fromOffset(6, 6)
    optionsGrid.Parent = optionsScroll

    return panel
end
```

### 5.5 Tab-Based Navigation Pattern

```lua
local function createTabNavigation(parent: GuiObject, tabs: { { name: string, content: () -> Frame } })
    local container = Instance.new("Frame")
    container.Size = UDim2.fromScale(0.7, 0.8)
    container.Position = UDim2.fromScale(0.5, 0.5)
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
    container.BorderSizePixel = 0
    container.Parent = parent
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 12)

    -- Tab bar
    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(1, 0, 0, 44)
    tabBar.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    tabBar.BorderSizePixel = 0
    tabBar.Parent = container

    local tabBarLayout = Instance.new("UIListLayout")
    tabBarLayout.FillDirection = Enum.FillDirection.Horizontal
    tabBarLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
    tabBarLayout.Parent = tabBar

    -- Content area
    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, 0, 1, -44)
    contentArea.Position = UDim2.new(0, 0, 0, 44)
    contentArea.BackgroundTransparency = 1
    contentArea.ClipsDescendants = true
    contentArea.Parent = container

    local activeTab = nil
    local tabButtons = {}

    local function switchTab(index: number)
        if activeTab == index then return end

        -- Deactivate previous
        if activeTab then
            TweenService:Create(tabButtons[activeTab], TweenInfo.new(0.15), {
                BackgroundColor3 = Color3.fromRGB(30, 30, 50),
                TextColor3 = Color3.fromRGB(150, 150, 170)
            }):Play()
        end

        -- Clear content
        for _, child in contentArea:GetChildren() do
            child:Destroy()
        end

        -- Activate new
        activeTab = index
        TweenService:Create(tabButtons[index], TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(45, 45, 70),
            TextColor3 = Color3.fromRGB(255, 255, 255)
        }):Play()

        -- Create content
        local content = tabs[index].content()
        content.Parent = contentArea
    end

    for i, tabData in tabs do
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(0, 0, 1, 0)
        tabBtn.Text = tabData.name
        tabBtn.TextColor3 = Color3.fromRGB(150, 150, 170)
        tabBtn.TextSize = 16
        tabBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        tabBtn.BorderSizePixel = 0
        tabBtn.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold)
        tabBtn.LayoutOrder = i
        tabBtn.Parent = tabBar

        tabBtn.Activated:Connect(function()
            switchTab(i)
        end)

        tabButtons[i] = tabBtn
    end

    -- Default to first tab
    switchTab(1)

    return container
end
```

---

## 6. Accessibility

### 6.1 Color Contrast Ratios

Follow WCAG 2.1 AA standards as a minimum:

| Text Type | Minimum Contrast Ratio |
|---|---|
| Normal text (< 18px) | 4.5:1 |
| Large text (>= 18px bold, >= 24px regular) | 3:1 |
| Non-text UI components | 3:1 |

**Practical color pairs for dark UI themes:**

```lua
-- High contrast pairs (all exceed 4.5:1 on dark backgrounds)
local COLORS = {
    bg_primary = Color3.fromRGB(20, 20, 35),       -- dark background
    bg_secondary = Color3.fromRGB(35, 35, 55),      -- card/panel background
    text_primary = Color3.fromRGB(240, 240, 255),    -- main text (15.5:1 ratio)
    text_secondary = Color3.fromRGB(180, 180, 200),  -- secondary text (8.2:1 ratio)
    text_disabled = Color3.fromRGB(120, 120, 140),   -- disabled text (4.5:1 ratio, minimum)
    accent = Color3.fromRGB(80, 160, 255),           -- interactive elements
    success = Color3.fromRGB(80, 200, 120),          -- positive feedback
    warning = Color3.fromRGB(255, 200, 60),          -- caution
    error_color = Color3.fromRGB(255, 90, 90),       -- errors
}
```

**Avoid these common pitfalls:**
- Light gray text on white backgrounds
- Red/green as the only differentiator (colorblind-hostile)
- Thin fonts at small sizes on low-contrast backgrounds

### 6.2 Font Size Minimums

| Context | Minimum Size | Recommended Size |
|---|---|---|
| Body text | 14px | 16-18px |
| Button text | 16px | 18-22px |
| Headers | 20px | 24-36px |
| Small captions/labels | 12px | 14px |
| Console (TV viewing) | 24px | 28-36px |

**Respecting user preferences:**

Roblox provides `GuiService.PreferredTextSize` which returns the player's preferred text size setting. **Important:** `TextScaled = true` disables this preference.

```lua
local GuiService = game:GetService("GuiService")

local BASE_TEXT_SIZES = {
    body = 16,
    button = 18,
    header = 28,
    caption = 12,
}

local function getScaledTextSize(category: string): number
    local base = BASE_TEXT_SIZES[category] or 16
    local preferred = GuiService.PreferredTextSize

    -- Map enum to multiplier
    local multipliers = {
        [Enum.PreferredTextSize.Medium] = 1.0,
        [Enum.PreferredTextSize.Large] = 1.25,
        [Enum.PreferredTextSize.ExtraLarge] = 1.5,
        [Enum.PreferredTextSize.Largest] = 1.75,
    }

    local multiplier = multipliers[preferred] or 1.0
    return math.floor(base * multiplier)
end

-- Listen for changes
GuiService:GetPropertyChangedSignal("PreferredTextSize"):Connect(function()
    -- Rebuild or update text sizes across your UI
end)
```

### 6.3 Colorblind-Friendly Design

Over 5% of the population has some form of color vision deficiency. The most common is red-green (deuteranopia/protanopia).

**Principles:**

1. **Never rely on color alone** to convey information
2. **Supplement with icons, shapes, or text labels**
3. **Use patterns or textures** to differentiate data in charts

```lua
-- BAD: Only color differentiates states
local function setItemRarity_BAD(frame, rarity)
    local colors = { Common = Color3.fromRGB(100, 100, 100), Rare = Color3.fromRGB(0, 100, 255) }
    frame.BackgroundColor3 = colors[rarity]
end

-- GOOD: Color + icon + text label
local function setItemRarity_GOOD(frame, rarity)
    local config = {
        Common = { color = Color3.fromRGB(150, 150, 150), icon = "rbxassetid://CIRCLE_ICON", label = "Common" },
        Rare = { color = Color3.fromRGB(80, 140, 255), icon = "rbxassetid://DIAMOND_ICON", label = "Rare" },
        Epic = { color = Color3.fromRGB(180, 80, 255), icon = "rbxassetid://STAR_ICON", label = "Epic" },
        Legendary = { color = Color3.fromRGB(255, 180, 40), icon = "rbxassetid://CROWN_ICON", label = "Legendary" },
    }
    local data = config[rarity]
    frame.BackgroundColor3 = data.color
    frame.RarityIcon.Image = data.icon
    frame.RarityLabel.Text = data.label
end
```

**Colorblind simulation toggle for testing:**

```lua
-- Offer colorblind modes in settings
local function applyColorblindFilter(mode: string)
    local Lighting = game:GetService("Lighting")
    local correction = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
        or Instance.new("ColorCorrectionEffect", Lighting)

    if mode == "Protanopia" then
        correction.TintColor = Color3.fromRGB(230, 230, 255)
        correction.Saturation = -0.3
    elseif mode == "Deuteranopia" then
        correction.TintColor = Color3.fromRGB(240, 230, 255)
        correction.Saturation = -0.25
    elseif mode == "Tritanopia" then
        correction.TintColor = Color3.fromRGB(255, 240, 230)
        correction.Saturation = -0.2
    else
        correction.TintColor = Color3.fromRGB(255, 255, 255)
        correction.Saturation = 0
    end
end
```

### 6.4 Screen Reader Considerations

Roblox does not have native screen reader support for custom GUIs. However, you can improve accessibility:

1. **Meaningful `Name` properties** on all GUI objects (screen readers on some platforms use OS-level accessibility APIs)
2. **Logical tab order** via `LayoutOrder` and `NextSelectionUp/Down/Left/Right`
3. **Text alternatives** for image-only buttons (add hidden TextLabels or use `TextButton` with text alongside icons)
4. **Focus indicators** for keyboard/gamepad navigation (highlight the currently selected element)

```lua
-- Ensure all interactive elements have clear selection behavior
local function setupGamepadNav(buttons: { TextButton })
    for i, btn in buttons do
        btn.Selectable = true
        btn.SelectionImageObject = createSelectionHighlight() -- custom highlight frame
        if buttons[i - 1] then
            btn.NextSelectionUp = buttons[i - 1]
        end
        if buttons[i + 1] then
            btn.NextSelectionDown = buttons[i + 1]
        end
    end
    -- Focus the first button by default
    game:GetService("GuiService").SelectedObject = buttons[1]
end
```

### 6.5 Reduced Motion Support

Roblox provides `GuiService.ReducedMotionEnabled` to respect player preferences:

```lua
local GuiService = game:GetService("GuiService")

local function animateUI(object: GuiObject, targetProps: { [string]: any }, duration: number)
    if GuiService.ReducedMotionEnabled then
        -- Apply properties instantly, no animation
        for prop, value in targetProps do
            object[prop] = value
        end
    else
        TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), targetProps):Play()
    end
end
```

### 6.6 Preferred Transparency Support

```lua
local function applyPreferredTransparency(object: GuiObject, baseTransparency: number)
    local multiplier = GuiService.PreferredTransparency -- 0 to 1
    object.BackgroundTransparency = baseTransparency * multiplier
end

-- Example: A HUD element normally at 0.3 transparency
-- If player prefers 0.5 transparency, result = 0.3 * 0.5 = 0.15 (more opaque)
applyPreferredTransparency(hudPanel, 0.3)
```

### 6.7 Input Remapping

Allow players to customize their keybindings:

```lua
local DEFAULT_BINDINGS = {
    Inventory = Enum.KeyCode.I,
    Map = Enum.KeyCode.M,
    Sprint = Enum.KeyCode.LeftShift,
    Interact = Enum.KeyCode.E,
}

local playerBindings = table.clone(DEFAULT_BINDINGS)

local function rebindAction(action: string, newKey: Enum.KeyCode)
    playerBindings[action] = newKey
    -- Save to DataStore for persistence
end

local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    for action, keyCode in playerBindings do
        if input.KeyCode == keyCode then
            -- Fire the action
            handleAction(action)
        end
    end
end)
```

---

## 7. UI Architecture in Code

### 7.1 React-lua (Recommended for New Projects)

React-lua is a Roblox-maintained port of React 17 to Luau. It is the recommended replacement for the legacy Roact library and is used internally by Roblox for Studio plugins and the Roblox Universal App.

**Installation via Wally (package manager):**

```toml
# wally.toml
[dependencies]
react = "jsdotlua/react@17.1.0"
react-roblox = "jsdotlua/react-roblox@17.1.0"
```

**Basic setup:**

```lua
-- StarterPlayerScripts/UIEntry.client.lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.react)
local ReactRoblox = require(ReplicatedStorage.Packages["react-roblox"])

-- Mount point
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ReactUI"
screenGui.ResetOnSpawn = false
screenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
screenGui.Parent = playerGui

local root = ReactRoblox.createRoot(screenGui)
```

**Functional components with hooks:**

```lua
-- Components/HealthBar.lua
local React = require(ReplicatedStorage.Packages.react)

export type HealthBarProps = {
    currentHealth: number,
    maxHealth: number,
}

local function HealthBar(props: HealthBarProps)
    local ratio = props.currentHealth / props.maxHealth

    local color
    if ratio > 0.5 then
        color = Color3.fromRGB(0, 220, 80)
    elseif ratio > 0.25 then
        color = Color3.fromRGB(255, 180, 0)
    else
        color = Color3.fromRGB(220, 40, 40)
    end

    return React.createElement("Frame", {
        Name = "HealthBar",
        Size = UDim2.fromScale(0.2, 0.025),
        Position = UDim2.fromScale(0.15, 0.94),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(20, 20, 30),
        BorderSizePixel = 0,
    }, {
        Corner = React.createElement("UICorner", {
            CornerRadius = UDim.new(1, 0),
        }),
        Fill = React.createElement("Frame", {
            Size = UDim2.fromScale(ratio, 1),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
        }, {
            Corner = React.createElement("UICorner", {
                CornerRadius = UDim.new(1, 0),
            }),
        }),
    })
end

return HealthBar
```

**State management with useState:**

```lua
local function Counter()
    local count, setCount = React.useState(0)

    return React.createElement("Frame", {
        Size = UDim2.fromScale(0.2, 0.1),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(30, 30, 45),
        BorderSizePixel = 0,
    }, {
        Label = React.createElement("TextLabel", {
            Size = UDim2.fromScale(1, 0.5),
            BackgroundTransparency = 1,
            Text = "Count: " .. tostring(count),
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 20,
        }),
        Button = React.createElement("TextButton", {
            Size = UDim2.fromScale(0.5, 0.4),
            Position = UDim2.fromScale(0.5, 0.95),
            AnchorPoint = Vector2.new(0.5, 1),
            BackgroundColor3 = Color3.fromRGB(0, 150, 255),
            BorderSizePixel = 0,
            Text = "+1",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 18,
            [React.Event.Activated] = function()
                setCount(function(prev)
                    return prev + 1
                end)
            end,
        }),
    })
end
```

**useEffect for game connections:**

```lua
local function PlayerHealth()
    local health, setHealth = React.useState(100)
    local maxHealth, setMaxHealth = React.useState(100)

    React.useEffect(function()
        local character = Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()
        local humanoid = character:WaitForChild("Humanoid")

        setHealth(humanoid.Health)
        setMaxHealth(humanoid.MaxHealth)

        local conn = humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            setHealth(humanoid.Health)
        end)

        return function()
            conn:Disconnect()
        end
    end, {}) -- empty deps = run once on mount

    return React.createElement(HealthBar, {
        currentHealth = health,
        maxHealth = maxHealth,
    })
end
```

**Event handling syntax:**

```lua
-- Roblox instance events
[React.Event.Activated] = function() end
[React.Event.MouseEnter] = function() end
[React.Event.MouseLeave] = function() end

-- Property change events
[React.Change.AbsoluteSize] = function(rbx) end
[React.Change.Text] = function(rbx) end
```

### 7.2 Fusion (Community Framework)

Fusion is a reactive UI library created by Daniel P. H. Fox. It emphasizes declarative state management with reactive primitives. As of 2025, the latest stable version is 0.2 with 0.3 in beta.

**Core concepts:**

```lua
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local New = Fusion.New
local Value = Fusion.Value
local Computed = Fusion.Computed
local OnEvent = Fusion.OnEvent
local Children = Fusion.Children
local Spring = Fusion.Spring
local Tween = Fusion.Tween
local Observer = Fusion.Observer
```

**State objects (Value and Computed):**

```lua
-- Value: manually set reactive state
local playerName = Value("Player")
local health = Value(100)
local maxHealth = Value(100)

-- Computed: derived reactive state (automatically updates)
local healthRatio = Computed(function()
    return health:get() / maxHealth:get()
end)

local healthColor = Computed(function()
    local ratio = healthRatio:get()
    if ratio > 0.5 then
        return Color3.fromRGB(0, 220, 80)
    elseif ratio > 0.25 then
        return Color3.fromRGB(255, 180, 0)
    else
        return Color3.fromRGB(220, 40, 40)
    end
end)

-- Update state
health:set(75)
playerName:set("NewName")
```

**Creating UI instances:**

```lua
local healthBar = New "Frame" {
    Name = "HealthBar",
    Size = UDim2.fromScale(0.2, 0.025),
    Position = UDim2.fromScale(0.15, 0.94),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(20, 20, 30),
    BorderSizePixel = 0,
    Parent = screenGui,

    [Children] = {
        New "UICorner" {
            CornerRadius = UDim.new(1, 0),
        },
        New "Frame" {
            Name = "Fill",
            Size = Computed(function()
                return UDim2.fromScale(healthRatio:get(), 1)
            end),
            BackgroundColor3 = healthColor, -- reactive, auto-updates
            BorderSizePixel = 0,

            [Children] = {
                New "UICorner" {
                    CornerRadius = UDim.new(1, 0),
                },
            },
        },
    },
}
```

**Animated state with Spring and Tween:**

```lua
-- Spring: physics-based animation
local smoothHealth = Spring(healthRatio, 25, 0.8) -- target, speed, damping

-- Tween: time-based animation
local smoothPosition = Tween(
    Computed(function()
        return if isOpen:get() then UDim2.fromScale(0.5, 0.5) else UDim2.fromScale(0.5, 1.5)
    end),
    TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
)

New "Frame" {
    Size = Computed(function()
        return UDim2.fromScale(smoothHealth:get(), 1) -- smooth animated fill
    end),
    Position = smoothPosition, -- animated open/close
}
```

**Observers:**

```lua
local observer = Observer(health)
observer:onChange(function()
    print("Health changed to", health:get())
end)
```

**Event handling:**

```lua
New "TextButton" {
    Text = "Click Me",
    [OnEvent "Activated"] = function()
        health:set(health:get() - 10)
    end,
}
```

### 7.3 Component-Based UI Patterns (Vanilla Luau)

For projects not using React-lua or Fusion, a module-based component pattern works well:

```lua
-- Components/Button.lua
local TweenService = game:GetService("TweenService")

local Button = {}
Button.__index = Button

export type ButtonConfig = {
    text: string,
    size: UDim2?,
    position: UDim2?,
    color: Color3?,
    textColor: Color3?,
    onClick: (() -> ())?,
    parent: GuiObject,
}

function Button.new(config: ButtonConfig): Button
    local self = setmetatable({}, Button)

    local button = Instance.new("TextButton")
    button.Name = config.text .. "Button"
    button.Size = config.size or UDim2.fromScale(0.15, 0.06)
    button.Position = config.position or UDim2.fromScale(0.5, 0.5)
    button.AnchorPoint = Vector2.new(0.5, 0.5)
    button.BackgroundColor3 = config.color or Color3.fromRGB(0, 150, 255)
    button.BorderSizePixel = 0
    button.Text = config.text
    button.TextColor3 = config.textColor or Color3.fromRGB(255, 255, 255)
    button.TextSize = 18
    button.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold)
    button.AutoButtonColor = false
    button.Parent = config.parent

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    self._instance = button
    self._connections = {}

    -- Hover effect
    table.insert(self._connections, button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {
            Size = UDim2.new(
                button.Size.X.Scale * 1.05, button.Size.X.Offset,
                button.Size.Y.Scale * 1.05, button.Size.Y.Offset
            )
        }):Play()
    end))

    table.insert(self._connections, button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {
            Size = config.size or UDim2.fromScale(0.15, 0.06)
        }):Play()
    end))

    if config.onClick then
        table.insert(self._connections, button.Activated:Connect(config.onClick))
    end

    return self
end

function Button:setText(text: string)
    self._instance.Text = text
end

function Button:setEnabled(enabled: boolean)
    self._instance.Active = enabled
    self._instance.BackgroundTransparency = if enabled then 0 else 0.5
end

function Button:destroy()
    for _, conn in self._connections do
        conn:Disconnect()
    end
    self._instance:Destroy()
end

return Button
```

**Usage:**

```lua
local Button = require(ReplicatedStorage.Components.Button)

local playButton = Button.new({
    text = "PLAY",
    size = UDim2.fromScale(0.2, 0.07),
    position = UDim2.fromScale(0.5, 0.5),
    parent = screenGui,
    onClick = function()
        print("Play clicked!")
    end,
})
```

### 7.4 State Management Patterns

#### Simple Observable State

```lua
-- State/GameState.lua
local Signal = {} -- or use a Signal library like GoodSignal
Signal.__index = Signal

function Signal.new()
    local self = setmetatable({ _listeners = {} }, Signal)
    return self
end

function Signal:Connect(fn)
    table.insert(self._listeners, fn)
    return {
        Disconnect = function()
            local idx = table.find(self._listeners, fn)
            if idx then table.remove(self._listeners, idx) end
        end,
    }
end

function Signal:Fire(...)
    for _, fn in self._listeners do
        task.spawn(fn, ...)
    end
end

-- GameState module
local GameState = {}

local state = {
    coins = 0,
    health = 100,
    maxHealth = 100,
    inventory = {},
    activeQuests = {},
}

local changed = Signal.new()

function GameState.get(key: string): any
    return state[key]
end

function GameState.set(key: string, value: any)
    local old = state[key]
    state[key] = value
    if old ~= value then
        changed:Fire(key, value, old)
    end
end

function GameState.onChange(callback: (key: string, newValue: any, oldValue: any) -> ()): { Disconnect: () -> () }
    return changed:Connect(callback)
end

return GameState
```

**Connecting state to UI:**

```lua
local GameState = require(ReplicatedStorage.State.GameState)

-- UI automatically updates when state changes
GameState.onChange(function(key, newValue)
    if key == "coins" then
        coinLabel.Text = tostring(newValue)
    elseif key == "health" then
        healthBar.update(newValue / GameState.get("maxHealth"))
    end
end)
```

### 7.5 Separating UI Logic from Game Logic

**Architecture pattern:**

```
ReplicatedStorage/
  Shared/
    Types.lua           -- Shared type definitions
    Constants.lua       -- Game constants
  Packages/
    react/              -- React-lua (if used)
    react-roblox/

StarterPlayer/
  StarterPlayerScripts/
    UIEntry.client.lua  -- UI mount point
    Controllers/
      HUDController.lua      -- Bridges game events to HUD
      MenuController.lua     -- Menu flow and navigation logic
      InventoryController.lua
    Components/               -- Pure UI components
      HealthBar.lua
      Minimap.lua
      InventoryGrid.lua
      Button.lua
      Toast.lua

ServerScriptService/
  Services/
    InventoryService.lua  -- Server-side inventory logic
    QuestService.lua      -- Quest progression logic
```

**Key principles:**

1. **Components are pure UI** -- They accept data/props and render visuals. They do not call RemoteEvents or access game services directly.
2. **Controllers bridge game logic to UI** -- Controllers listen to game events (RemoteEvents, Humanoid changes, etc.) and update state, which flows into components.
3. **State flows one direction** -- Game logic -> State -> UI. User actions trigger callbacks that flow back to controllers.

```lua
-- Controllers/HUDController.lua (bridges game to UI)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local GameState = require(ReplicatedStorage.State.GameState)

local HUDController = {}

function HUDController:init()
    local player = Players.LocalPlayer

    -- Listen to server events
    ReplicatedStorage.Events.CoinsUpdated.OnClientEvent:Connect(function(newAmount)
        GameState.set("coins", newAmount)
    end)

    -- Listen to character health
    local function onCharacterAdded(character)
        local humanoid = character:WaitForChild("Humanoid")
        GameState.set("health", humanoid.Health)
        GameState.set("maxHealth", humanoid.MaxHealth)

        humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            GameState.set("health", humanoid.Health)
        end)
    end

    if player.Character then
        onCharacterAdded(player.Character)
    end
    player.CharacterAdded:Connect(onCharacterAdded)
end

return HUDController
```

```lua
-- Components/HealthBar.lua (pure UI, no game logic)
local HealthBar = {}

function HealthBar.new(parent: GuiObject)
    -- Create UI elements (see Section 4.1)
    -- Expose only an update method
    return {
        update = function(ratio: number)
            -- Animate the bar fill
        end,
    }
end

return HealthBar
```

```lua
-- UIEntry.client.lua (composition root)
local HUDController = require(script.Parent.Controllers.HUDController)
local HealthBar = require(script.Parent.Components.HealthBar)
local GameState = require(ReplicatedStorage.State.GameState)

-- Initialize controllers
HUDController:init()

-- Create UI components
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "HUD"
hudGui.ResetOnSpawn = false
hudGui.Parent = Players.LocalPlayer.PlayerGui

local healthBar = HealthBar.new(hudGui)

-- Wire state to UI
GameState.onChange(function(key, value)
    if key == "health" or key == "maxHealth" then
        healthBar.update(GameState.get("health") / GameState.get("maxHealth"))
    end
end)
```

### 7.6 Framework Comparison Summary

| Feature | Vanilla Luau | React-lua | Fusion |
|---|---|---|---|
| **Learning curve** | Low | Medium (React knowledge helps) | Medium |
| **Declarative** | No (imperative) | Yes | Yes |
| **Reactive state** | Manual signals | useState/useEffect hooks | Value/Computed/Observer |
| **Component model** | Module-based | Functional + class components | Function-based |
| **Animation** | TweenService (separate) | External (react-spring, otter) | Built-in Spring/Tween |
| **Maintained by** | Developer | Roblox (official) | Community (Daniel P. H. Fox) |
| **Best for** | Simple UIs, small teams | Large projects, React developers | Medium projects, reactive UIs |
| **Package manager** | N/A | Wally | Wally |
| **TypeScript support** | N/A | roblox-ts compatible | roblox-ts compatible |

**Recommendation:** For new projects with significant UI complexity, use React-lua. It has official Roblox backing, familiar patterns for React developers, and strong typing support. For simpler games or rapid prototyping, vanilla Luau with a component pattern is sufficient. Fusion is excellent for developers who prefer reactive programming without the React mental model.

---

## Quick Reference: Common UI Recipes

### Center an element on screen
```lua
element.AnchorPoint = Vector2.new(0.5, 0.5)
element.Position = UDim2.fromScale(0.5, 0.5)
```

### Make a perfect circle
```lua
frame.Size = UDim2.fromOffset(50, 50)
Instance.new("UIAspectRatioConstraint", frame).AspectRatio = 1
Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)
```

### Pill-shaped button
```lua
Instance.new("UICorner", button).CornerRadius = UDim.new(0.5, 0)
```

### Full-screen semi-transparent overlay
```lua
local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.5
overlay.BorderSizePixel = 0
```

### Scrollable list with automatic canvas sizing
```lua
local scroll = Instance.new("ScrollingFrame")
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.fromScale(0, 0) -- required starting point
scroll.ScrollBarThickness = 4
local layout = Instance.new("UIListLayout")
layout.Parent = scroll
```

### Nine-slice scalable background
```lua
local bg = Instance.new("ImageLabel")
bg.Image = "rbxassetid://YOUR_IMAGE_ID"
bg.ScaleType = Enum.ScaleType.Slice
bg.SliceCenter = Rect.new(12, 12, 52, 52) -- define the stretchable center
bg.SliceScale = 1
```

### Disable default Roblox UI elements
```lua
local StarterGui = game:GetService("StarterGui")
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)    -- hotbar/inventory
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)       -- health bar
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)   -- leaderboard
```

### Detect device input type
```lua
local UserInputService = game:GetService("UserInputService")
local function getInputType(): string
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        return "mobile"
    elseif UserInputService.GamepadEnabled then
        return "gamepad"
    elseif UserInputService.VREnabled then
        return "vr"
    else
        return "desktop"
    end
end
```

---

*This guide was compiled from official Roblox documentation, Roblox Developer Forum community tutorials, and established community library documentation. Property names and APIs reflect the state of the Roblox engine as of early 2026.*
