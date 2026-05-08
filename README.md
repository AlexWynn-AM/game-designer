# Game Designer

Comprehensive knowledge base for building world-class Roblox games. 10 deep-dive domain guides, a production-ready Rojo project template, and a master game design framework — designed to be referenced by both human developers and AI agents during game development.

## Start Here

Read [KNOWLEDGE.md](KNOWLEDGE.md) — the master framework covering game design principles, player psychology, and the quality bar for shipping a top-tier Roblox game.

## Guides

| Guide | Covers |
|-------|--------|
| [Rojo Workflow & Luau](guides/rojo-workflow-and-luau-programming.md) | External editor setup, Luau patterns, project structure |
| [Visual Design & Art](guides/visual-design-art-lighting.md) | Art direction, lighting, materials, atmosphere |
| [Particle Effects & VFX](guides/particle-effects-vfx-visual-feedback.md) | Particles, beams, trails, screen effects |
| [Game Mechanics & Psychology](guides/game-mechanics-engagement-loops-player-psychology.md) | Core loops, progression, retention hooks |
| [Multiplayer & Networking](guides/multiplayer-networking-server-architecture.md) | RemoteEvents, replication, server authority |
| [UI/UX Design](guides/ui-ux-design-for-roblox-games.md) | HUD, menus, mobile UX, accessibility |
| [Sound Design](guides/sound-design-and-audio-systems.md) | SFX, music, spatial audio, adaptive systems |
| [Performance](guides/roblox-performance-optimization.md) | FPS targets, LOD, streaming, profiling |
| [World Design](guides/world-design-level-architecture-environmental-storytelling.md) | Level layout, environmental storytelling, flow |
| [Monetization & Live Ops](guides/monetization-retention-live-ops.md) | Game passes, cosmetics, events, analytics |

## Project Template

`templates/rojo-project/` — production-ready Rojo starter with:
- Server bootstrap + PlayerDataService
- Client bootstrap + AudioController
- Shared modules: Signal, Trove, VFX recipes, lighting presets, color palette
- Pre-configured tooling: Selene (linting), StyLua (formatting), Wally (packages)

```bash
cp -r templates/rojo-project my-game
cd my-game
rokit install        # Install Rojo, Wally, etc.
rojo serve           # Start dev server
```

## Case Studies

- [Strength Simulator](guides/case-study-strength-simulator.md) — end-to-end breakdown of a successful Roblox game
