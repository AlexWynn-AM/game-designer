# Roblox Game Design Knowledge Framework

> The definitive reference for AI agents designing and building world-class Roblox games.
> Built from 10 specialized research domains, consolidated into a unified decision framework.

---

## How to Use This Guide

This framework is structured for **practical decision-making**. When building a Roblox game:

1. **Start with the Design Pillars** (Section 1) to establish your game's identity
2. **Follow the Production Pipeline** (Section 2) for build order
3. **Reference Domain Guides** (Section 3) for deep technical details
4. **Apply the Quality Checklists** (Section 4) before shipping
5. **Use the Decision Matrices** (Section 5) when choosing between approaches

All code is written in **Luau** for the **Rojo** filesystem-based workflow. No Roblox Studio GUI work required.

---

## 1. The Five Design Pillars

Every great Roblox game stands on five pillars. Weakness in any one undermines the whole.

### Pillar 1: Core Loop (The Engine)

The repeatable cycle that defines what players *do*. Without a compelling core loop, nothing else matters.

```
ACTION  -->  REWARD  -->  UPGRADE  -->  REPEAT
 (play)     (feedback)    (progress)   (higher level)
```

**Key principles:**
- Understandable in <10 seconds, mastered over weeks
- The action itself must feel good (intrinsic satisfaction)
- Nest loops: moment-to-moment (seconds) → session goals (minutes) → meta progression (days/weeks)
- Branch the upgrade path for 20%+ DAU lift

**Reference:** [Game Mechanics Guide](guides/game-mechanics-engagement-loops-player-psychology.md)

### Pillar 2: Visual Identity (The Hook)

What makes a player click your thumbnail and stay past 30 seconds.

**The Roblox visual stack (bottom to top):**
1. **Terrain & skybox** — set the world's foundation
2. **Architecture & props** — define the space (low-poly stylized wins on Roblox)
3. **Materials & textures** — SmoothPlastic base + selective PBR for hero assets
4. **Lighting & atmosphere** — Future lighting + Atmosphere instance = mood
5. **Particles & VFX** — juice that makes actions feel impactful
6. **Post-processing** — Bloom, ColorCorrection, DepthOfField for polish

**Art style decision:**
| Audience | Style | Why |
|---|---|---|
| Broad/young (most Roblox) | Low-poly stylized | Performance, appeal, fast iteration |
| Horror/narrative | Realistic PBR | Immersion, atmosphere |
| Retro/nostalgic | Pixel/voxel | Unique identity, low GPU cost |

**Reference:** [Visual Design Guide](guides/visual-design-art-lighting.md) · [Particles & VFX Guide](guides/particle-effects-vfx-visual-feedback.md)

### Pillar 3: World Design (The Stage)

The space where gameplay happens. Good level design teaches, guides, and surprises.

**Design hierarchy:**
1. **Macro** — World structure (hub-and-spoke, linear, open world)
2. **Meso** — Zone/biome identity (unique palette, lighting, soundscape per area)
3. **Micro** — Individual spaces (rooms, arenas, corridors)

**Wayfinding toolkit (use all five):**
- Leading lines (architecture, floor patterns, pipes)
- Lighting (bright = go, dark = danger/secret)
- Landmarks (visible from anywhere, break the skyline)
- Color coding (warm = safe, cool = unknown)
- Sound gradients (audio cues that intensify near objectives)

**Reference:** [World Design Guide](guides/world-design-level-architecture-environmental-storytelling.md)

### Pillar 4: Player Systems (The Depth)

Progression, economy, social, and combat systems that keep players engaged over time.

**Retention architecture:**
```
FTUE (First 5 min)  →  D1 Hook  →  D7 Habit  →  D30 Identity
 ↓                      ↓            ↓              ↓
Tutorial + first win   Daily reward  Streak system   Social bonds +
                       + clear goal  + weekly events  guild/community
```

**Economy balance:** Every currency needs both faucets (earning) and sinks (spending). Monitor inflation weekly.

**Multiplayer golden rules:**
- Server is ALWAYS authoritative — never trust the client
- Validate every RemoteEvent payload on the server
- Design for 100-300ms latency (client-side prediction for feel)

**Reference:** [Game Mechanics Guide](guides/game-mechanics-engagement-loops-player-psychology.md) · [Multiplayer Guide](guides/multiplayer-networking-server-architecture.md) · [Monetization Guide](guides/monetization-retention-live-ops.md)

### Pillar 5: Polish (The Feel)

The difference between "functional" and "magical." Polish is multiplicative — it amplifies everything else.

**The Polish Stack:**
- **Audio** — Adaptive music, material-based footsteps, spatial SFX, UI sounds
- **VFX** — Hit particles, screen shake, FOV punch, damage numbers
- **UI animation** — Spring-based transitions, micro-interactions, toast notifications
- **Camera** — Shake on impact, FOV for speed, cinematic transitions
- **Feedback loops** — Every player action gets visual + audio + haptic response

**The 60/30/10 rule for VFX:** 60% subtle ambient (dust, fog), 30% action feedback (hits, abilities), 10% spectacular moments (boss kills, level-ups)

**Reference:** [Particles & VFX Guide](guides/particle-effects-vfx-visual-feedback.md) · [Sound Design Guide](guides/sound-design-and-audio-systems.md) · [UI/UX Guide](guides/ui-ux-design-for-roblox-games.md)

---

## 2. Production Pipeline

Build in this order. Each phase builds on the previous.

### Phase 1: Foundation (Week 1)

```
1. Initialize Rojo project (use templates/rojo-project/)
2. Set up toolchain: Rokit → Rojo + Selene + StyLua + Wally
3. Define core loop on paper — what does the player DO?
4. Build greybox prototype — basic parts, no art, just mechanics
5. Playtest the core loop — is it fun with zero polish?
```

### Phase 2: Architecture (Week 2)

```
1. Choose architecture pattern:
   - Small game (<3 systems): Manual Services + Modules
   - Medium game (3-10 systems): Knit framework
   - Large game (10+ systems): ECS with Matter
2. Set up client-server communication (RemoteEvents)
3. Implement data persistence (ProfileStore pattern)
4. Build basic UI framework (React-lua or Fusion)
```

### Phase 3: Content (Weeks 3-4)

```
1. Build world geometry (modular tileset approach)
2. Apply art style (materials, colors, lighting)
3. Implement game systems (combat, progression, economy)
4. Create UI screens (HUD, menus, inventory)
5. Add multiplayer logic if applicable
```

### Phase 4: Polish (Week 5)

```
1. Particle effects and VFX
2. Sound design (ambient, music, SFX)
3. UI animations and transitions
4. Camera effects
5. Post-processing (Bloom, ColorCorrection, Atmosphere)
```

### Phase 5: Optimization & Ship (Week 6)

```
1. Performance profiling (MicroProfiler, Developer Console)
2. Mobile optimization pass
3. Monetization implementation (GamePasses, DevProducts)
4. FTUE / tutorial flow
5. Thumbnail + description optimization
6. Ship and monitor analytics (D1, D7 retention)
```

---

## 3. Domain Guide Index

| # | Domain | Guide | Key Topics |
|---|---|---|---|
| 1 | **Rojo & Luau** | [rojo-workflow-and-luau-programming.md](guides/rojo-workflow-and-luau-programming.md) | Project structure, Luau patterns, dev tools, architecture (Knit, ECS) |
| 2 | **Visual Design** | [visual-design-art-lighting.md](guides/visual-design-art-lighting.md) | Art styles, materials (48 types), lighting, terrain, camera systems |
| 3 | **Particles & VFX** | [particle-effects-vfx-visual-feedback.md](guides/particle-effects-vfx-visual-feedback.md) | ParticleEmitter, Beams, Trails, post-processing, programmatic VFX |
| 4 | **Game Mechanics** | [game-mechanics-engagement-loops-player-psychology.md](guides/game-mechanics-engagement-loops-player-psychology.md) | Core loops, player psychology, progression, combat, puzzles, economy |
| 5 | **Multiplayer** | [multiplayer-networking-server-architecture.md](guides/multiplayer-networking-server-architecture.md) | Client-server, RemoteEvents, data persistence, scaling, social |
| 6 | **UI/UX** | [ui-ux-design-for-roblox-games.md](guides/ui-ux-design-for-roblox-games.md) | GUI system, responsive design, animation, HUD, menus, React-lua/Fusion |
| 7 | **Sound Design** | [sound-design-and-audio-systems.md](guides/sound-design-and-audio-systems.md) | Audio API, mixing, dynamic music, spatial audio, footstep systems |
| 8 | **Performance** | [roblox-performance-optimization.md](guides/roblox-performance-optimization.md) | Polygon budgets, memory, rendering, scripting, mobile, profiling |
| 9 | **World Design** | [world-design-level-architecture-environmental-storytelling.md](guides/world-design-level-architecture-environmental-storytelling.md) | Level design, architecture, storytelling, wayfinding, modular building |
| 10 | **Monetization** | [monetization-retention-live-ops.md](guides/monetization-retention-live-ops.md) | GamePasses, retention, live ops, growth, community |
| 11 | **Case Study** | [case-study-strength-simulator.md](guides/case-study-strength-simulator.md) | Real working game analyzed: good patterns + anti-patterns to avoid |

---

## 4. Quality Checklists

### Pre-Launch Checklist

**Core Experience:**
- [ ] Core loop is fun within 30 seconds of starting
- [ ] Tutorial teaches without boring (show, don't tell)
- [ ] At least 15 minutes of content before any loop feels repetitive
- [ ] Clear progression visible from first session

**Technical:**
- [ ] 60 FPS on mid-range PC, 30+ FPS on mobile
- [ ] No memory leaks (test 30-minute session)
- [ ] All RemoteEvents validated server-side
- [ ] DataStore saves tested (load, save, edge cases)
- [ ] StreamingEnabled configured for worlds > 500 studs

**Visual:**
- [ ] Consistent art style across all assets
- [ ] Lighting creates clear mood and guides players
- [ ] Particles enhance without overwhelming (16K cap)
- [ ] UI readable on mobile (minimum 14pt equivalent)
- [ ] Thumbnail is eye-catching at small sizes

**Audio:**
- [ ] Background music sets appropriate mood
- [ ] Key actions have sound feedback
- [ ] 3D audio positioned correctly
- [ ] Volume levels balanced (music < SFX < UI)

**Monetization:**
- [ ] Free experience is complete and fun
- [ ] Purchases are clearly communicated
- [ ] No pay-to-win mechanics
- [ ] GamePass/DevProduct handlers are robust (pcall wrapped)

### Performance Budget Reference

| Metric | Target (PC) | Target (Mobile) |
|---|---|---|
| FPS | 60 | 30-45 |
| Draw calls | <800 | <300 |
| Total parts | <200,000 | <50,000 |
| Active particles | <5,000 | <1,000 |
| Script memory | <256 MB | <128 MB |
| Texture memory | <512 MB | <256 MB |
| Network kB/s | <50 | <50 |
| Heartbeat time | <10 ms | <16 ms |

---

## 5. Decision Matrices

### Architecture Selection

| Factor | Manual Services | Knit | ECS (Matter) |
|---|---|---|---|
| Game complexity | Simple | Medium | Complex |
| Systems count | 1-3 | 3-10 | 10+ |
| Learning curve | Low | Medium | High |
| Boilerplate | Minimal | Moderate | Moderate |
| Decoupling | Low | Medium | Very High |
| Best for | Jam games, prototypes | Most production games | Large simulations, MMO-like |

### UI Framework Selection

| Factor | Vanilla Luau | React-lua (Roact) | Fusion |
|---|---|---|---|
| Learning curve | Lowest | Medium (React knowledge) | Medium (reactive) |
| Reactivity | Manual updates | State-driven re-render | Automatic (observable) |
| Animation | Manual TweenService | External lib (Otter) | Built-in Spring/Tween |
| Community | Universal | Large, official backing | Growing |
| Best for | Simple HUDs | Complex apps, forms | Reactive UIs, games |

### Lighting Technology

| Technology | Quality | Performance | Best For |
|---|---|---|---|
| Compatibility | Low | Best | Legacy, maximum reach |
| ShadowMap | Medium | Good | Balanced games |
| Future | High | Moderate | Visual showcases |
| Unified (new) | Highest | Varies by style | New projects (2025+) |

### Data Persistence

| Pattern | Complexity | Safety | Best For |
|---|---|---|---|
| Raw DataStore | Low | Risky | Prototypes only |
| DataStore + session lock | Medium | Good | Small-medium games |
| ProfileStore | Medium | Excellent | Production games |
| Custom + versioning | High | Excellent | Large games with migration needs |

---

## 6. Escape-Engine Design Patterns

Lessons extracted from the [escape-engine](../escape-engine/) reference project — a polished browser-based escape room built with Three.js.

### Transferable Patterns

| Pattern | Escape-Engine Implementation | Roblox Translation |
|---|---|---|
| **Modular Rooms** | Each room is a self-contained builder function with enter/exit/update lifecycle | CollectionService-tagged models with ModuleScript controllers |
| **Closure-Based State** | Room state lives in function closures, no global pollution | ModuleScript local state with getter/setter API |
| **Factory Helpers** | `createRoom()`, `createDoor()`, `createGauge()`, `Materials.X()` | Shared utility modules in ReplicatedStorage |
| **Progressive Gating** | Complete 2/3 rooms to unlock next level | Server-side completion tracking + door unlock RemoteEvents |
| **Interaction System** | Raycaster + registered interactives map | ProximityPrompt or custom raycast system |
| **Hint System** | Time-based hint stages (none → glow → intercom → diagram) | Timer-based UI hints with escalating specificity |
| **Procedural Audio** | Web Audio API oscillators for ambient + effect sounds | SoundService with dynamic pitch/volume modulation |
| **Environmental Storytelling** | Journal fragments, dark station, glowing interactives | SurfaceGui text, lighting contrasts, placed narrative objects |
| **Bilingual/Localization** | French + English labels throughout | LocalizationService + CSV tables via Rojo |
| **Visual Feedback Loop** | Gauge needles, emissive glow changes, particle bursts on success | TweenService property animations + ParticleEmitter:Emit() |

### Key Takeaway

Escape-engine proves that **modular, self-contained systems** with **clear lifecycle management** create maintainable, extensible games. Every room follows the same interface contract. This pattern maps directly to Roblox: each game area as a tagged Model with a controller ModuleScript that implements `init()`, `enter()`, `exit()`, and `update()`.

---

## 7. Golden Rules

1. **Fun first, features later.** If the greybox prototype isn't fun, no amount of particles will save it.
2. **Server is truth.** Never trust the client. Validate everything. Assume exploiters.
3. **Mobile is the floor.** If it doesn't run on a phone, you've lost 50%+ of your audience.
4. **Feedback is oxygen.** Every player action needs visual + audio response within 100ms.
5. **Respect the player's time.** Front-load fun, not tutorials. Let players play within 30 seconds.
6. **Nest your loops.** Seconds-scale action, minutes-scale goals, days-scale progression.
7. **Guide, don't gate.** Use lighting, sound, and architecture to lead players — not invisible walls.
8. **Earn monetization.** Free experience must be complete. Purchases add convenience or cosmetics, never power.
9. **Profile before optimizing.** Use MicroProfiler. Never guess where the bottleneck is.
10. **Ship, then polish.** A shipped game with rough edges beats a perfect game that never launches.
