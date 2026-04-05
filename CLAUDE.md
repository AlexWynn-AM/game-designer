# Game Designer - Roblox Knowledge Base

This repo is a comprehensive knowledge base for building world-class Roblox games. It is designed to be referenced by AI agents during game development.

## Repo Structure

```
game-designer/
├── KNOWLEDGE.md              # Master framework - START HERE
├── CLAUDE.md                 # This file (agent instructions)
├── guides/                   # 10 deep-dive domain guides
│   ��── rojo-workflow-and-luau-programming.md
│   ├── visual-design-art-lighting.md
│   ├── particle-effects-vfx-visual-feedback.md
│   ├── game-mechanics-engagement-loops-player-psychology.md
│   ├── multiplayer-networking-server-architecture.md
│   ├── ui-ux-design-for-roblox-games.md
│   ├── sound-design-and-audio-systems.md
│   ├── roblox-performance-optimization.md
│   ├── world-design-level-architecture-environmental-storytelling.md
│   └── monetization-retention-live-ops.md
├── templates/
│   └── rojo-project/         # Ready-to-use Rojo project template
│       ├── default.project.json
│       ├── rokit.toml, wally.toml, selene.toml, stylua.toml
│       └── src/
│           ├── server/       # Server bootstrap + PlayerDataService
│           ├── client/       # Client bootstrap + AudioController
│           └── shared/       # Signal, Trove, VFXRecipes, LightingPresets, Colors, Types
└── scripts/
    ├── scaffold-project.sh   # Create a new game project from template
    ├── build.sh              # Build .rbxl from source
    └── lint-and-format.sh    # Run selene + stylua
```

## How to Use This Repo

### When building a new Roblox game:

1. Read `KNOWLEDGE.md` first — it's the master framework with the Five Design Pillars, Production Pipeline, Decision Matrices, and Quality Checklists
2. Scaffold a new project: `./scripts/scaffold-project.sh MyGameName`
3. Reference specific guides in `guides/` as needed during development

### When making design decisions:

- **Architecture?** → KNOWLEDGE.md Section 5 (Decision Matrices) + `guides/rojo-workflow-and-luau-programming.md`
- **Art style?** → `guides/visual-design-art-lighting.md`
- **How to make VFX?** → `guides/particle-effects-vfx-visual-feedback.md` + use `VFXRecipes.luau`
- **Lighting mood?** → Use `LightingPresets.luau` (horror, bright_cartoon, golden_sunset, underwater, neon_city)
- **Multiplayer?** → `guides/multiplayer-networking-server-architecture.md`
- **Performance issues?** → `guides/roblox-performance-optimization.md`

### Template modules available out of the box:

| Module | Purpose |
|---|---|
| `PlayerDataService` | Server-side data persistence with auto-save and session locking |
| `AudioController` | Client-side music/SFX/ambient with crossfading and volume control |
| `VFXRecipes` | Pre-built particle effects (fire, smoke, sparkle, dust, rain, snow, impact, heal) |
| `LightingPresets` | One-call lighting setup (bright_cartoon, horror, golden_sunset, underwater, neon_city) |
| `Signal` | Lightweight event/signal system for module communication |
| `Trove` | Cleanup utility for managing connections, instances, and callbacks |
| `Colors` | Consistent color palette (UI, rarity, status, teams) with utility functions |
| `GameTypes` | Shared type definitions (PlayerData, ItemData, ZoneConfig, etc.) |

## Development Workflow

We use **Rojo** exclusively — all game code lives on the filesystem, not in Roblox Studio.

- **Language:** Luau (strict mode via `.luaurc`)
- **Sync:** `rojo serve` streams filesystem changes to Studio in real-time
- **Build:** `rojo build -o game.rbxl` creates place files from source
- **Lint:** `selene src/` catches bugs and anti-patterns
- **Format:** `stylua src/` enforces consistent code style
- **Packages:** `wally install` manages dependencies
- **Toolchain:** `rokit install` manages tool versions

## Key Conventions

- **Server code** goes in `src/server/` (becomes `ServerScriptService.Server`)
- **Client code** goes in `src/client/` (becomes `StarterPlayerScripts.Client`)
- **Shared code** goes in `src/shared/` (becomes `ReplicatedStorage.Shared`)
- Use `init.server.luau` / `init.client.luau` for bootstrap scripts
- Module pattern: every `.luau` file returns a table
- Type annotations on all public function signatures
- Services use `Init()` then `Start()` lifecycle

## Performance Targets

| Metric | PC | Mobile |
|---|---|---|
| FPS | 60 | 30+ |
| Draw calls | <800 | <300 |
| Active particles | <5,000 | <1,000 |
| Script memory | <256 MB | <128 MB |

## Reference Projects

- **escape-engine** (`../escape-engine/`) — Design pattern inspiration: modular rooms, closure-based state, progressive gating, procedural audio. Patterns documented in KNOWLEDGE.md Section 6.
- **StrengthSimulator** (`../StrengthSimulator/`) — Real working Roblox game (collectible hunter). Analyzed as a case study showing what "functional but not gold standard" looks like. Full analysis in `guides/case-study-strength-simulator.md`. Key lessons: start modular, config tables not magic numbers, persist all state, validate all remotes, clean up coroutines.
