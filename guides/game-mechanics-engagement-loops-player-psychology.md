# Game Mechanics, Engagement Loops & Player Psychology

> A comprehensive reference guide for AI agents building Roblox games. Covers core loop design, player motivation frameworks, progression systems, combat and action mechanics, puzzle and exploration design, and economy systems.

---

## Table of Contents

1. [Core Loop Design](#1-core-loop-design)
2. [Player Motivation Frameworks](#2-player-motivation-frameworks)
3. [Progression Systems](#3-progression-systems)
4. [Combat & Action Mechanics](#4-combat--action-mechanics)
5. [Puzzle & Exploration Mechanics](#5-puzzle--exploration-mechanics)
6. [Economy Design](#6-economy-design)
7. [Sources](#7-sources)

---

## 1. Core Loop Design

### 1.1 What Makes a Compelling Core Loop

A **core loop** is the central, repeatable gameplay cycle that defines what a player does most frequently in a game. It is the foundational mechanic around which the entire experience is built. A well-designed core loop satisfies three criteria:

1. **Immediately understandable** -- New players grasp the basic action within seconds.
2. **Intrinsically satisfying** -- The action itself feels good, independent of rewards.
3. **Infinitely extensible** -- Layers of complexity, variety, and progression can be stacked on top without changing the fundamental action.

According to Roblox's official game design documentation, the core loop consists of three essential sections that work together cyclically:

- **Minute-to-minute player interaction** -- The constant baseline actions that form the foundation of gameplay.
- **Most repeated set of actions** -- The defining mechanics performed repeatedly; these become the experience's identity.
- **Progression engine** -- The system that propels players forward. Without progression, an experience becomes repetitive, boring, and shallow.

A compelling core loop creates a **seamless, repeatable, enjoyable gameplay cycle** that captivates players. The key is that each completion of the loop should leave the player in a slightly better position than when they started, creating a natural pull to repeat.

### 1.2 Action -> Reward -> Upgrade -> Repeat

The fundamental pattern underlying most successful game loops follows this cycle:

```
ACTION          ->    REWARD           ->    UPGRADE          ->    REPEAT
(Player does    ->    (Game provides   ->    (Player becomes  ->    (Loop restarts
 something)           feedback/loot)         stronger/richer)       at higher level)
```

**Action**: The player executes an input -- attacking an enemy, solving a puzzle, collecting a resource, completing a race. This is the skill-based or effort-based component.

**Reward**: The game system responds with feedback and tangible returns -- XP, currency, items, narrative advancement, visual effects. Rewards serve as both feedback ("you did well") and fuel for the next cycle.

**Upgrade**: The player invests earned rewards to improve their capabilities -- leveling up, buying better equipment, unlocking new abilities, expanding their base. This creates a sense of measurable progress.

**Repeat**: The player re-enters the loop, now equipped to tackle harder challenges, explore further, or optimize more efficiently. The cycle restarts at a higher level of capability and expectation.

Data from game design research shows that branching paths within this loop (e.g., choosing to upgrade offense vs. defense) can increase daily active users by roughly 20%. Players who interact with layered reward systems show 23% higher first-week retention compared to flat reward structures.

### 1.3 Short Loops, Long Loops, and Meta Loops

Games succeed by nesting multiple loops of different time scales:

#### Short Loops (Moment-to-Moment Gameplay) -- Seconds to Minutes

These are the micro-actions players perform constantly. They must feel immediately satisfying through tight feedback.

| Genre | Short Loop Example |
|-------|-------------------|
| Combat RPG | Spot enemy -> Attack -> Dodge -> Defeat -> Collect loot |
| Obby/Platformer | Jump -> Land -> Avoid obstacle -> Reach checkpoint |
| Tycoon/Simulator | Click/tap -> Collect resource -> Deposit -> See counter increase |
| Horror | Enter room -> Search -> React to threat -> Survive -> Move to next room |

**Design principle**: Short loops live or die on **game feel** -- the responsiveness of controls, the satisfaction of feedback effects (particles, sounds, screen shake), and the clarity of cause-and-effect.

#### Long Loops (Session Goals) -- Minutes to Hours

These encompass what a player aims to accomplish in a single play session. They provide direction and purpose to the short loops.

| Genre | Long Loop Example |
|-------|-------------------|
| Combat RPG | Clear a dungeon floor, defeat a boss, complete a quest chain |
| Tycoon | Unlock the next tier of machines, reach a revenue milestone |
| Horror | Survive an entire floor, unlock a new area |
| Social/Roleplay | Complete a house renovation, trade for a desired pet |

**Design principle**: Long loops should have a **clear endpoint** that the player can visualize and work toward. "I need 500 more coins to buy the next sword" is a compelling session goal.

#### Meta Loops (Progression/Retention) -- Days to Months

Meta loops are what keep players returning over weeks and months. They operate above individual sessions and encompass the player's total journey.

| System | Meta Loop Example |
|--------|-------------------|
| Prestige/Rebirth | Reset progress with permanent multipliers, climb again faster |
| Seasonal Content | Limited-time events, battle passes, exclusive rewards |
| Collection Completion | Fill out a bestiary, collect all fruits, unlock all achievements |
| Social Investment | Guild progression, friend networks, trade reputation |
| Skill Mastery | PvP ranking, leaderboard climbing, speedrun optimization |

**Design principle**: While short loops keep a player engaged for 5 minutes, the meta loop keeps them playing for 5 months. The meta loop introduces long-term progression systems, replay incentives, and resource management to deepen player investment.

### 1.4 Examples from Top Roblox Games

#### Blox Fruits

**Genre**: Action RPG / MMO (One Piece-inspired)

**Core Loop**: Explore -> Fight -> Loot -> Upgrade -> Explore Further

- **Short loop**: Find enemies -> Use fruit abilities + fighting styles in combat -> Defeat enemies -> Collect XP and drops
- **Long loop**: Level up to access the next island, obtain a new Devil Fruit, unlock a new fighting style
- **Meta loop**: Progress through First Sea -> Second Sea -> Third Sea, prestige fighting styles, collect all fruits, PvP ranking

**What makes it work**:
- Early gameplay is intuitive while mastery is earned over time
- Four combat pillars (Devil Fruits, Fighting Styles, Swords, Guns) offer build variety
- All content is free to access; monetization is through time-saving tools (2x XP, faster boats)
- Fruits spawn randomly every 45-60 minutes, creating natural return incentives
- Three seas create a clear macro-progression path with escalating power and complexity
- Fighting styles are color-coded by rarity/progression stage: Green (First Sea), Blue (Second Sea), Red (Third Sea)

#### Adopt Me!

**Genre**: Pet Economy / Social Roleplay

**Core Loop**: Nurture Pets -> Complete Tasks -> Earn Currency -> Trade/Collect -> Nurture More

- **Short loop**: Feed pet, play mini-games, complete daily tasks
- **Long loop**: Age up a pet to full-grown, trade for a desired pet, design/decorate home
- **Meta loop**: Collect rare/limited edition pets, build trading portfolio value, create Neon and Mega Neon variants (requires fusing 4 pets)

**What makes it work**:
- Emotional attachment to virtual pets drives intrinsic motivation
- Scarcity mechanics (retired pets, limited events) create enduring trade value
- The economy allows repeated monetization without resetting player progress
- Social trading is a first-class mechanic, not an afterthought
- Years after launch, the game maintains remarkable engagement consistency

#### Tower Defense Simulator

**Genre**: Cooperative Tower Defense

**Core Loop**: Place Towers -> Defend Waves -> Earn Currency -> Upgrade/Unlock -> Tackle Harder Modes

- **Short loop**: Strategically place towers, upgrade during waves, coordinate with team
- **Long loop**: Survive all waves in a difficulty mode (Normal, Molten, Fallen), earn enough for a new tower
- **Meta loop**: Unlock all towers, level up for new benefits, collect gems for high-end content, complete challenges

**What makes it work**:
- Cooperative 4-player teams with defined roles (DPS, support, farming)
- Three difficulty tiers create natural progression milestones
- Multi-currency system (Coins for basics, Gems for premium, XP for levels) adds depth
- Strategic tower placement at choke points rewards spatial thinking
- Daily rewards and tasks encourage consistent logins

#### Doors

**Genre**: Horror / Exploration / Puzzle

**Core Loop**: Enter Room -> Search/Solve -> Survive Entity -> Progress to Next Room -> Repeat

- **Short loop**: Open door, scan room for items/keys, react to entity audio cues, hide or avoid threat
- **Long loop**: Survive an entire floor (100 rooms in The Hotel), solve generator puzzles in The Mines
- **Meta loop**: Master all entity behaviors, discover secrets, collect items, complete all floors

**What makes it work**:
- Procedurally generated rooms ensure no two playthroughs are identical
- Each entity has unique mechanics players must learn (Rush requires hiding, Screech requires looking at it, Figure requires stealth puzzle-solving)
- Audio design is a core mechanic -- listening for cues is essential to survival
- Generator system in The Mines requires finding fuses before powering doors, adding exploration-puzzle layers
- 1-6 player scaling supports solo horror and cooperative play
- Interactable furniture (shelves, wardrobes, beds) serves dual purposes: loot containers and hiding spots

#### Pet Simulator 99

**Genre**: Idle / Economy / Collection

**Core Loop**: Tap/Click -> Earn Coins -> Hatch Eggs -> Get Stronger Pets -> Tap Faster -> Repeat

- **Short loop**: Tap objects to collect coins, break chests, gather gems
- **Long loop**: Save enough for the next egg tier, hatch a rare variant, merge pets for 2x power
- **Meta loop**: Progress through worlds, complete collection, trade for ultra-rare pets, unlock all areas

**What makes it work**:
- Layered reward loops (active tapping + passive idle gains) broaden audience
- Pet rarity system (Golden, Rainbow, Shiny variants) adds excitement to every hatch
- Merging mechanics (3 identical pets -> 1 pet with 2x power) provide a satisfying resource sink
- Idle income means the game rewards players even when offline
- Trading ecosystem keeps players logging in not just to play but to trade

#### Tower of Hell

**Genre**: Skill-based Obby / Competitive Platformer

**Core Loop**: Attempt Tower -> Climb Stages -> Reach Top or Fall -> Retry with New Tower

- **Short loop**: Jump, dodge obstacles, navigate platforms under time pressure
- **Long loop**: Successfully complete a randomly generated tower, beat personal best times
- **Meta loop**: Skill improvement over time, cosmetic unlocks, leaderboard competition

**What makes it work**:
- Pure replayability through procedurally generated tower configurations
- Skill-based competition sustains engagement without traditional progression pressure
- No pay-to-win mechanics; success is entirely skill-dependent
- Short session loops (each tower attempt is fast) with high retry motivation

### 1.5 How Escape-Room Games Structure Puzzle Progression

Escape-room games (including Roblox horror/puzzle experiences like Doors) use specific design patterns for puzzle flow:

#### Sequential Gating

Players must solve puzzles in a specific order, where each solution unlocks the path to the next challenge. This creates a controlled progression of difficulty and narrative.

**Common gating patterns:**
- **Linear gating**: Puzzle A unlocks Room B, which contains Puzzle B, which unlocks Room C. Simple and clear but can bottleneck groups.
- **Parallel paths with convergence**: 2-3 puzzles can be solved simultaneously (e.g., by different team members), but all must be completed before the next stage unlocks. Reduces bottlenecks while maintaining structure.
- **Nested puzzles**: Solving one puzzle reveals a sub-puzzle within it. Each solved task layers deeper into the mystery.
- **Chrono locks**: Solving one puzzle unlocks the next within a set time limit, adding urgency.
- **Fuse/generator pattern** (as in Doors): Players must find 1-3 scattered components before activating a mechanism that unlocks the exit.

**Design rule**: Aim for 4-6 puzzles per major section, with each puzzle averaging 5-12 minutes. Individual puzzles should not exceed 5 minutes of execution time once the solution is known.

#### Hint Systems

Graduated hint systems preserve satisfaction while preventing frustration:

1. **Tier 1 -- Environmental nudge**: A subtle visual or audio cue that draws attention to the right area (e.g., a light flickering near a hidden switch).
2. **Tier 2 -- Directional hint**: Points the player toward the right approach without giving the answer (e.g., "Have you examined the paintings?").
3. **Tier 3 -- Partial solution**: Reveals part of the answer (e.g., "The code starts with 3...").
4. **Tier 4 -- Full solution**: Explicitly tells the player what to do (only after significant time or multiple failed attempts).

**Design principles for hints:**
- Hints may be delivered in written, audio, or visual form
- Limitations on hint quantity or penalties for using them (e.g., reduced score) encourage self-sufficiency
- The best hint systems feel organic to the game world rather than breaking immersion with UI popups
- Audio changes can signal progression -- starting with ambient music but introducing tension sounds as players approach dangerous areas

#### Multi-Modal Puzzles

Effective puzzle design uses multiple types of interaction and thinking:

| Puzzle Mode | Examples |
|-------------|----------|
| **Logical/Deductive** | Cipher decryption, pattern recognition, sequence puzzles |
| **Spatial/Environmental** | Navigating mazes, arranging objects, finding hidden switches |
| **Observational** | Spotting differences, reading environmental clues, remembering details |
| **Physical/Interactive** | Pushing objects, assembling components, using items from inventory |
| **Combination** | Using a found key with a decoded cipher to open a lock (requires multiple skills) |

**Key design rules from escape room best practices:**
1. Puzzles should be fair -- the designer is on the player's side, not adversarial
2. Every puzzle should have exactly one answer to prevent frustrating rabbit holes
3. Answers should be self-validating -- players feel confident before submitting
4. Clue-to-puzzle connections should be clear through theme, color, spatial proximity, or explicit labeling
5. Provide feedback on success or failure immediately
6. Never create unwinnable states where a puzzle element is destroyed or lost
7. Maintain consistency so players learn to trust the designer's logic
8. Beta test extensively -- puzzles are almost always harder than the designer expects

---

## 2. Player Motivation Frameworks

### 2.1 Bartle's Player Types

Richard Bartle's taxonomy (1996), originally developed from observations of early MUDs (Multi-User Dungeons), classifies players into four types based on two axes: **acting vs. interacting** and **players vs. world**.

```
                    ACTING ON
                       |
          Killers      |      Achievers
        (Act on        |     (Act on
         Players)      |      World)
                       |
  PLAYERS -------------|-------------- WORLD
                       |
         Socializers   |     Explorers
        (Interact      |    (Interact
         with Players) |     with World)
                       |
                   INTERACTING WITH
```

#### Achievers (Diamonds) -- "Act on World"
- **Motivation**: Accumulating points, levels, equipment, and other concrete measures of success
- **Behaviors**: Grinding for XP, completing checklists, speedrunning, min-maxing builds
- **Roblox design hooks**: Leaderboards, achievement badges, level milestones, collection completion percentages, prestige/rebirth systems
- **Example**: A Blox Fruits player who methodically levels through every island to reach max level

#### Explorers (Spades) -- "Interact with World"
- **Motivation**: Discovering the breadth of the game world, understanding hidden mechanics, finding secrets
- **Behaviors**: Searching every corner, testing game boundaries, reading lore, sharing discoveries
- **Roblox design hooks**: Hidden rooms, Easter eggs, secret NPCs, lore-rich environments, discoverable areas that expand over time
- **Example**: A Doors player who explores every wardrobe and shelf looking for rare items and secrets

#### Socializers (Hearts) -- "Interact with Players"
- **Motivation**: Building relationships, communicating, collaborating with other players
- **Behaviors**: Chatting, forming groups, helping newbies, roleplaying, organizing events
- **Roblox design hooks**: Trading systems, co-op mechanics, guilds/groups, social spaces, house decoration (visible to others), chat systems
- **Example**: An Adopt Me! player who spends most time trading pets and decorating their home for friends to visit

#### Killers (Clubs) -- "Act on Players"
- **Motivation**: Competing against and imposing on other players, demonstrating dominance
- **Behaviors**: PvP combat, griefing (in extreme cases), dominating leaderboards, competitive play
- **Roblox design hooks**: PvP arenas, ranked matchmaking, kill/death leaderboards, competitive events, bounty systems
- **Example**: A Blox Fruits player focused on PvP combat in the Second/Third Sea

**Design implication**: The most successful Roblox games cater to multiple Bartle types simultaneously. Blox Fruits serves Achievers (leveling/grinding), Explorers (island discovery, fruit hunting), Socializers (crew systems), and Killers (PvP combat) all within one game.

### 2.2 Self-Determination Theory (SDT)

Self-Determination Theory, developed by psychologists Edward Deci and Richard Ryan, identifies three innate psychological needs that drive intrinsic motivation. When all three are satisfied, people experience self-motivation, growth, and sustained engagement.

#### Autonomy -- "I choose what to do"
The need to feel in control of one's own actions and decisions.

**Game design applications:**
- Offer multiple valid paths to goals (don't force a single route)
- Let players choose their build/playstyle (e.g., Devil Fruit vs. Fighting Style vs. Sword in Blox Fruits)
- Provide optional side content alongside main progression
- Allow players to set their own pace (avoid forced timers where possible)
- Support player expression through customization (avatars, homes, builds)

**Roblox examples**: Brookhaven RP thrives on near-total autonomy -- minimal mechanics, maximum player-driven narrative. Blox Fruits offers freedom in choosing combat style, exploration path, and progression focus.

#### Competence -- "I am getting better"
The need to feel effective and capable, to experience mastery over challenges.

**Game design applications:**
- Difficulty should scale with player skill (flow channel)
- Provide clear feedback on improvement (stats, levels, visual upgrades)
- Tutorial systems that teach through doing, not reading
- Celebrate milestones and achievements
- Let players demonstrate skill to others (leaderboards, visible gear)

**Roblox examples**: Tower of Hell is almost entirely a competence-satisfier -- pure skill expression with immediate feedback. Doors' entity mechanics require learned mastery of each threat.

#### Relatedness -- "I belong here"
The need to feel connected to others, to experience meaningful social bonds.

**Game design applications:**
- Cooperative gameplay that requires real teamwork (not just proximity)
- Trading systems that necessitate social interaction
- Guilds, crews, or friend-group features
- Shared goals (co-op boss fights, group achievements)
- Social spaces for non-competitive interaction

**Roblox examples**: Adopt Me!'s trading economy is fundamentally social. Tower Defense Simulator's 4-player teams with specialized roles create genuine cooperative bonds.

### 2.3 Flow State Theory

Developed by psychologist Mihaly Csikszentmihalyi, flow theory describes the state of complete absorption where time seems to disappear and performance peaks. The **Three-Channel Flow Model** uses player skill as the horizontal axis and challenge as the vertical axis:

```
HIGH CHALLENGE
       |
       |   ANXIETY          FLOW
       |   (Too hard,       (Challenge matches
       |    not enough       skill perfectly)
       |    skill)
       |
       |   APATHY           BOREDOM
       |   (Too hard AND     (Too easy,
       |    too boring)       too much skill)
       |
LOW CHALLENGE -------------- HIGH SKILL
```

**Conditions for flow in games:**

1. **Clear goals** -- Players must always know what they are trying to accomplish. "Kill the boss" is clear; "explore around and see what happens" is not (unless exploration IS the goal).

2. **Immediate feedback** -- Every action should produce a visible, audible, or felt response. Damage numbers, hit sounds, screen effects, progress bars.

3. **Challenge-skill balance** -- The task must be neither too easy (boredom) nor too hard (anxiety). This is the most critical and hardest to maintain.

4. **Sense of control** -- Players must feel their actions determine outcomes, not randomness or unfair mechanics.

5. **Concentration focus** -- The game should minimize distractions during high-engagement moments (no popups during boss fights).

6. **Loss of self-consciousness** -- When in flow, players stop thinking about themselves and become fully immersed.

**Adaptive difficulty strategies for Roblox games:**
- **Passive scaling**: Enemy health/damage adjusts based on player level (common in RPGs)
- **Dynamic difficulty adjustment (DDA)**: The game monitors player performance and secretly adjusts challenge (e.g., slightly increasing enemy miss rates if the player is dying repeatedly)
- **Player-selected difficulty**: Let players choose Normal/Hard/Expert modes (as in Tower Defense Simulator's Normal/Molten/Fallen)
- **Natural difficulty curves**: Level design that progressively introduces harder obstacles (Doors' rooms escalate in entity frequency and puzzle complexity as room numbers increase)
- **Retry-friendly design**: Quick respawn, low penalty for failure, easy restart -- keeps players in flow rather than punishing them out of it

### 2.4 Intrinsic vs. Extrinsic Motivation

Understanding the interplay between these two motivation types is essential for designing games that engage immediately AND retain long-term.

#### Intrinsic Motivation -- "I play because it's fun"
Driven by internal satisfaction: curiosity, mastery, creativity, social connection, self-expression.

**Examples in games:**
- The satisfaction of nailing a difficult platforming sequence (Tower of Hell)
- The joy of discovering a hidden room or secret (Doors)
- The creative expression of building and decorating (Brookhaven, Adopt Me!)
- The social pleasure of trading and collaborating (Adopt Me!, TDS)

#### Extrinsic Motivation -- "I play for the reward"
Driven by external outcomes: points, badges, currency, cosmetics, rankings, avoiding loss.

**Examples in games:**
- Daily login rewards (log in to get the streak bonus)
- Achievement badges (complete X to earn Y)
- Leaderboard rankings (grind to reach top 100)
- Limited-time event items (play now or miss the exclusive skin)
- Battle pass tiers (complete challenges for progression track rewards)

#### The Balance Principle

**Extrinsic rewards work best when they amplify intrinsic drives rather than replacing them.** If a reward feels like a leash rather than a celebration, players notice.

| Approach | Effect |
|----------|--------|
| Intrinsic-first design | Long-term engagement, organic word-of-mouth, community passion |
| Extrinsic-first design | Quick initial engagement, risk of burnout, players leave when rewards stop |
| Combined (ideal) | Intrinsically fun core loop + well-timed external rewards = sustained engagement + monetization |

**The overjustification effect**: Over-reliance on external incentives can decrease intrinsic interest. Players begin to see gameplay as a chore done "for the reward" rather than a source of enjoyment. Design guideline: ensure the core loop is fun even without any rewards.

### 2.5 FOMO and Limited-Time Events

FOMO (Fear of Missing Out) is a powerful but double-edged engagement tool. It works by creating urgency and exclusivity around time-limited content.

#### FOMO Mechanisms in Game Design

| Mechanism | Description | Example |
|-----------|-------------|---------|
| **Limited-time events** | Themed content available for days/weeks | Holiday events in Adopt Me! (Christmas eggs, Halloween pets) |
| **Exclusive rewards** | Items only obtainable during event windows | Event-only pets that become highly valuable after retirement |
| **Countdown timers** | Visible timers creating urgency | "Event ends in 3 days!" banners |
| **Battle passes** | Tiered reward tracks with seasonal resets | Season-limited cosmetics and currency |
| **Rotating shops** | Different items available each day/week | Daily fruit dealer inventory in Blox Fruits |
| **First-mover advantages** | Early adopters get exclusive benefits | "OG" items that gain trade value over time |

#### Effectiveness Data
- Players who engage in seasonal events are 25% more likely to return for future updates (compounding retention effect)
- Games using seasonal content see significant spikes in player activity during event periods
- Battle passes provide recurring revenue streams while sustaining interest between major content updates

#### Ethical Design Considerations

Overusing FOMO leads to:
- **Player fatigue** -- Constant urgency becomes exhausting
- **Burnout** -- Players feel obligated rather than excited
- **Backlash** -- Community resentment toward manipulative design

**Best practices:**
- Mix time-limited and permanent content so players who miss events still feel valued
- Ensure FOMO content is cosmetic/collectible, not power-gating (don't make essential gear time-limited)
- Provide advance notice of event schedules so players can plan
- Consider "encore" events that bring back popular limited content periodically
- Transparency about what's limited and what's permanent builds trust

---

## 3. Progression Systems

### 3.1 XP/Leveling Curves

The XP curve defines how much experience is needed to reach each successive level. This is fundamentally a **perception problem**, not just a math problem -- the curve must feel fair and motivating, not just be numerically balanced.

#### Common Curve Types

**Linear (y = base + level * increment)**
```
Level 1: 100 XP    Level 2: 200 XP    Level 3: 300 XP    Level 4: 400 XP
```
- Each level needs the same additional amount of XP as the last
- Predictable and readable, but lacks excitement
- Feels "flat" -- no sense of acceleration or increasing challenge
- Best for: games where levels are secondary to skill (competitive games)

**Polynomial / Triangular (y = level^factor)**
```
Level 1: 100 XP    Level 2: 400 XP    Level 3: 900 XP    Level 4: 1600 XP
(factor = 2)
```
- Controlled middle ground between linear and exponential
- Feels "natural" to players -- early levels fly by, later levels require investment
- The steepness depends on the polynomial factor (typically 1.5-2.5)
- Best for: most RPGs and progression-based games

**Exponential (y = base * multiplier^level)**
```
Level 1: 100 XP    Level 2: 200 XP    Level 3: 400 XP    Level 4: 800 XP
(multiplier = 2)
```
- Slow start with rapid late-game escalation
- Creates impressive long-term goals but can create "grind walls"
- Risk of number inflation (billions of XP at high levels)
- Best for: idle/incremental games where big numbers ARE the appeal

**Custom / Hand-Crafted**
- Most real systems are hand-tuned with intentional irregularities
- Designers insert fast levels before major unlocks (reward anticipation)
- Slow levels after major unlocks (let players enjoy new content)
- "Pinch points" at story-critical moments

#### Pacing Design Principles

| Principle | Explanation |
|-----------|-------------|
| **Early levels should be fast** | Give new players quick wins and frequent dopamine hits |
| **Milestone levels should feel earned** | Levels that unlock new content should require meaningful effort |
| **XP sources should scale** | Higher-level content should award more XP to maintain pacing |
| **Display matters** | Show "Level 47/100" not just "47" -- context motivates |
| **Perception over math** | Perfect mathematical balance can feel terrible without contrasting spikes and valleys |

**Blox Fruits leveling example**: The game uses a polynomial curve where early leveling is rapid (encouraging new players), mid-game leveling aligns with new island discoveries, and late-game leveling gates access to Third Sea content, creating aspirational goals.

### 3.2 Skill Trees and Unlockables

Skill trees provide structured choice within progression, letting players customize their character's capabilities.

#### Common Skill Tree Architectures

**Linear Chain**
```
Skill A -> Skill B -> Skill C -> Skill D
```
- Simple prerequisite chain
- Clear path, no decisions
- Good for: tutorial progressions, mandatory upgrades

**Branching Tree**
```
         Skill A
        /       \
    Skill B   Skill C
    /    \       \
Skill D  E    Skill F
```
- Players choose specialization paths
- Creates build diversity and replayability
- The most common pattern in RPGs

**Web/Grid**
```
A -- B -- C
|    |    |
D -- E -- F
|    |    |
G -- H -- I
```
- Multiple entry points and interconnections
- Maximum player freedom
- Harder to balance, but highly engaging for theory-crafters

**Fog-of-War Tree**
- Nodes 2+ steps from any unlocked node are hidden
- Prevents overwhelming new players with information
- Creates discovery moments as players progress
- Used effectively in several Roblox RPGs

#### Design Principles for Skill Trees

1. **Meaningful choices**: Each branch should feel like a genuine trade-off, not a "correct answer"
2. **No dead-end paths**: Every investment should remain valuable long-term
3. **Respec options**: Allow players to reset choices (possibly at a cost) to encourage experimentation
4. **Visual clarity**: Players should immediately understand prerequisites and costs
5. **Breadth vs. depth**: Offer both specialist (deep in one branch) and generalist (shallow in many) viability
6. **Server-side validation**: All skill unlocks and effects must be validated server-side to prevent exploits

### 3.3 Currency Systems (Soft/Hard Currency)

Most successful free-to-play games implement a **dual-currency model** that separates earned and purchased value.

#### Soft Currency
- **Earned through**: Gameplay actions (killing enemies, completing quests, selling items)
- **Spent on**: Basic upgrades, consumables, standard items
- **Purpose**: Fuels the core loop, provides immediate feedback for effort
- **Examples in Roblox**: Coins in Tower Defense Simulator, Beli/Fragments in Blox Fruits, Bucks in Adopt Me!

#### Hard/Premium Currency
- **Obtained through**: Real-money purchase (via Robux), rare in-game drops, or special achievements
- **Spent on**: Exclusive items, time acceleration, cosmetics, premium content
- **Purpose**: Drives monetization, creates aspirational content
- **Examples in Roblox**: Robux (platform-wide), Gems in Tower Defense Simulator, Diamonds in Pet Simulator

#### Medium Currency (Emerging Pattern)
- Obtainable through grinding but with accumulation limits
- More resilient to devaluation than soft currency
- Creates additional monetization opportunities around its limitations
- Example: A weekly-capped currency that buys mid-tier premium items

#### Design Guidelines

| Principle | Explanation |
|-----------|-------------|
| **Each currency must have a clear purpose** | If players can't immediately understand what a currency buys, it adds confusion, not depth |
| **Soft currency should flow freely** | Players should never feel starved of basic progression currency |
| **Hard currency should feel rare and valuable** | Overflowing the economy with hard currency diminishes scarcity-driven monetization |
| **Never gate core fun behind hard currency** | Players should be able to enjoy the full game loop without spending money |
| **Conversion should be one-way** | Hard currency can sometimes buy soft currency, but not vice versa (preserves hard currency value) |
| **Display costs transparently** | Never hide the real-money equivalent of premium purchases |

#### Robux Integration in Roblox

Roblox's platform currency (Robux) serves as the universal hard currency. Developers monetize through:

- **Gamepasses**: One-time purchases granting permanent access to features or advantages (e.g., 2x XP, extra inventory slots, VIP access). Roblox takes 30%, developers receive 70%.
- **Developer Products**: Consumable or repeatable purchases (e.g., currency packs, revives, boosts). Same revenue split.
- **Engagement-Based Payouts**: Developers are paid based on how much time Premium subscribers spend in their game.
- **DevEx (Developer Exchange)**: Creators can convert earned Robux to real money at a rate of $0.0038 USD per Robux.

**Monetization philosophy of top games**: Revenue models integrate cosmetics, time-saving conveniences, and event-driven purchases rather than aggressive paywalls. Well-designed economies outperform forced spending.

### 3.4 Prestige/Rebirth Mechanics

Prestige (also called rebirth, ascension, reincarnation, or New Game+) is a mechanic where players voluntarily reset some or all progress in exchange for permanent bonuses that persist across future runs.

#### How Prestige Works

```
FIRST RUN:        Level 1 -----> Level 100 (Prestige available)
                                      |
                                      v (Reset)
SECOND RUN:        Level 1 -----> Level 100 (Faster due to bonuses)
  + 2x XP bonus                       |
  + Prestige currency                  v (Reset)
THIRD RUN:         Level 1 -----> Level 100 (Even faster)
  + 4x XP bonus
  + More prestige currency
  + Exclusive unlocks
```

#### Design Purposes

1. **Manages number inflation**: Resets bring growth back to manageable levels, giving developers a stable number to base upgrades on
2. **Creates the "power fantasy" loop**: Starting over with massive bonuses gives a sense of overwhelming power
3. **Extends content lifespan**: The same content provides new experiences at different prestige levels
4. **Enables aspirational goals**: Prestige-exclusive content motivates long-term play
5. **Compresses cognitive load**: Players re-learn systems with deeper understanding each cycle

#### Layered Prestige

Many successful idle/incremental games implement multiple prestige layers:
- **Layer 1**: Reset levels, gain prestige points for permanent stat boosts
- **Layer 2**: Reset levels AND prestige points, gain "ascension tokens" for even more powerful bonuses
- **Layer 3**: Reset everything below, gain "transcendence currency" for game-changing abilities

Each layer resets all layers below it, creating nested loops of investment and return.

#### Roblox Examples

- **Blox Fruits**: While not a traditional prestige system, the Sea progression (First -> Second -> Third) functions similarly, with players needing to reach level thresholds to progress to fundamentally new areas with stronger enemies, better fruits, and advanced fighting styles
- **Pet Simulator 99**: Multiple world progressions function as soft prestige, with each new world requiring re-investment in area progression while keeping permanent pet collection
- **Tycoon games**: Many Roblox tycoons offer rebirth mechanics where players reset their factory/business for permanent production multipliers

### 3.5 Daily Rewards and Login Streaks

Daily reward systems leverage **operant conditioning** to create habit loops:

```
CUE (time for daily reward) -> ROUTINE (launch game) -> REWARD (receive item/currency)
```

#### Escalating Streak Design

| Day | Reward Type | Psychology |
|-----|-------------|-----------|
| Day 1 | Small currency pack | Low barrier entry |
| Day 2-3 | Slightly more currency | Building habit |
| Day 4-6 | Currency + consumable item | Investment growing |
| Day 7 | Significant reward (rare item, large currency, exclusive cosmetic) | Major payoff, reset anxiety |
| Day 14 | Premium currency or rare unlock | Long-term commitment reward |
| Day 30 | Exclusive/unique reward | Dedicated player recognition |

**Design principles:**
- Rewards should escalate across consecutive days, becoming more valuable the longer the streak
- Breaking a streak should feel like losing earned progress (loss aversion)
- Combine daily logins with daily missions/tasks for increased session length
- The first reward should be instantly useful (not a crafting material for something 10 levels away)
- Consider "catch-up" mechanics for missed days (e.g., watch an ad to maintain streak) to reduce frustration
- Display upcoming rewards to motivate continued streaks

#### Pairing with Daily Quests/Missions

The most effective systems combine login rewards with daily tasks:

```
1. Player logs in -> Receives daily reward
2. Player sees daily missions panel -> "Defeat 20 enemies" / "Complete 3 races" / "Trade with 1 player"
3. Player completes missions -> Earns bonus rewards
4. Bonus grows session length and reinforces the core loop
```

### 3.6 Achievement/Badge Systems

Achievements serve as **markers of accomplishment** that satisfy Achiever-type players and provide goal scaffolding for all players.

#### Achievement Categories

| Category | Example | Motivation |
|----------|---------|------------|
| **Progression milestones** | "Reach Level 25" | Marks journey progress, encourages continued play |
| **Skill challenges** | "Defeat boss without taking damage" | Rewards mastery, creates aspirational goals |
| **Exploration** | "Discover all hidden rooms" | Encourages thorough engagement with content |
| **Social** | "Trade 100 items with other players" | Drives social interaction |
| **Collection** | "Obtain 50 unique pets" | Fuels completionism |
| **Time-based** | "Play for 100 hours" | Rewards loyalty |
| **Secret/Hidden** | ??? (Revealed on completion) | Creates surprise and discovery |

**Roblox Badge System**: Roblox provides a native badge system where developers can award badges for in-game accomplishments. These appear on the player's profile, serving as visible status symbols. Badges should be designed so they are visible to others, converting personal achievement into social signaling.

#### Design Principles

1. **Mix easy and hard**: Early achievements build confidence; hard ones create aspiration
2. **Retroactive credit**: If possible, award badges for things players already did
3. **Visible progress**: Show "47/50 enemies defeated" not just the requirement
4. **Exclusive cosmetics**: Tie rare badges to visual rewards others can see
5. **Don't overwhelm**: A focused set of meaningful achievements beats hundreds of trivial ones

### 3.7 Quest/Mission Systems

Quests provide **directed purpose** within the core loop, transforming open-ended gameplay into goal-oriented sessions.

#### Quest Types

| Type | Duration | Purpose | Example |
|------|----------|---------|---------|
| **Main quest** | Long-term | Drive narrative/progression | "Defeat the Sea King to unlock Third Sea" |
| **Side quest** | Medium | Add depth and exploration | "Find the hidden NPC on Frozen Island" |
| **Daily quest** | Single session | Drive daily engagement | "Defeat 30 enemies today" |
| **Weekly quest** | Multi-session | Encourage consistent play | "Complete 5 dungeons this week" |
| **Event quest** | Limited time | Create urgency | "Collect 20 Halloween candy" |
| **Repeatable quest** | Any | Provide consistent reward source | "Deliver cargo to the port (repeatable)" |

#### Quest Design Principles

1. **Clarity**: The player must always know what to do, where to go, and what they'll get
2. **Variety**: Rotate objective types (kill, collect, explore, escort, defend, craft)
3. **Meaningful rewards**: Quest rewards should feel proportional to effort
4. **Optional but rewarding**: Quests should enhance the experience, not be the only viable way to progress
5. **Breadcrumbing**: Each completed quest should naturally lead to or reveal the next
6. **Avoid "fedex quests"**: Pure "go here, come back" quests without interesting mechanics feel like filler

---

## 4. Combat & Action Mechanics

### 4.1 Hit Detection Approaches in Roblox

Hit detection is the technical foundation of any combat system. Roblox provides several approaches, each with trade-offs:

#### Why .Touched() Is Insufficient

The `.Touched()` event -- while simple -- is **inaccurate when the connected part is moving** or when attempting to detect parts already inside the detection zone. It is only suitable for stationary elements like traps or mines, not active combat.

#### Recommended Architecture: Client-Side Detection with Server Validation

```
1. Server fires detection instructions to client via RemoteEvent
2. Client performs hitbox checks locally (eliminating latency delay)
3. Client reports hit results back to server via RemoteEvent
4. Server validates results with sanity checks
5. Server applies damage/effects
```

This approach mitigates latency issues by eliminating the delay between player input and attack visualization, while maintaining server authority over outcomes.

#### Four Primary Detection Methods

**1. Magnitude Check (Sphere Detection)**
```lua
-- Check if target is within attack range
local distance = (attacker.Position - target.Position).Magnitude
if distance <= attackRange then
    -- Hit confirmed
end
```
- Measures distance between two points (sphere-shaped detection zone)
- Computationally efficient
- Best for: area-of-effect attacks, proximity checks, simple melee
- Limitation: No directional awareness (hits behind the attacker count)

**2. GetPartsInBox (Box Detection)**
```lua
-- Detect all parts within a defined box area
local params = OverlapParams.new()
local parts = workspace:GetPartBoundsInBox(attackCFrame, attackSize, params)
```
- Uses spatial queries to detect parts within a box defined by CFrame (position/rotation) and Vector3 (size)
- More flexible for varied attack shapes than magnitude checks
- Can be oriented to match attack direction
- Best for: sword swings, directional melee attacks, rectangular AoE

**3. Raycasting (Line Detection)**
```lua
-- Cast a ray from weapon start to end position
local rayResult = workspace:Raycast(origin, direction, raycastParams)
```
- Traces lines between positions to detect intersections
- Requires multiple attachment points along the attack source for comprehensive coverage
- Best for: gunshots, precise melee weapons, projectile trajectories
- Can track weapon movement between frames for sweep detection

**4. Projectile Detection**
- Combines raycast logic (for fast projectiles) or GetPartsInBox (for area projectiles)
- Must account for projectile speed, arc, and size
- Best for: ranged attacks, thrown objects, spell effects

#### Server-Side Validation (Sanity Checks)

Since **exploiters can send whatever information they wish through RemoteEvents**, the server must validate all client-reported hits:

- **Distance validation**: Verify the reported hit is within reasonable range of the attacker (with some leniency for latency)
- **Duplicate hit tracking**: Ensure the same character is not reported as hit multiple times by one attack
- **Timer validation**: Verify the attack window has not expired
- **State validation**: Confirm the attacker is in a valid state to attack (not stunned, not dead)
- **Rate limiting**: Flag players reporting suspiciously frequent hits for stricter verification

#### Early Attack Signaling Optimization

For attacks with intentional windup delays, the system can fire hitbox instructions to the client early. The wait is adjusted according to RemoteEvent travel time, making the hitbox appear at the same time as if using server-sided hitboxes but without the latency penalty.

### 4.2 Ability/Cooldown Systems

Cooldown systems prevent spam, encourage strategic thinking, and create rhythm in combat.

#### Core Components

```
ABILITY ACTIVATION
    |
    v
STARTUP FRAMES (windup/anticipation) -- Player is committed but hasn't dealt damage yet
    |
    v
ACTIVE FRAMES (damage window) -- Hitbox is active, damage can be dealt
    |
    v
RECOVERY FRAMES (cooldown/endlag) -- Ability is finishing, player may be vulnerable
    |
    v
COOLDOWN TIMER -- Ability cannot be reused until timer expires
    |
    v
READY STATE -- Ability available again
```

#### Priority System

A hierarchical action system determines which states can interrupt others:

```
Stun > Block > Attack > Movement
```

Higher-priority states can interrupt lower ones. A stun interrupts any action; a block can interrupt an attack startup; movement can be interrupted by almost anything.

#### Design Considerations

| Consideration | Guideline |
|---------------|-----------|
| **Cooldown duration** | Short (1-3s) for basic attacks, medium (5-15s) for strong abilities, long (30-60s) for ultimates |
| **Visual feedback** | Always show remaining cooldown clearly (grayed icon, timer overlay, radial fill) |
| **Input buffering** | Store player inputs during animations and process when current action completes -- this makes gameplay feel responsive |
| **Global vs. individual cooldowns** | Global cooldown (GCD) limits ALL abilities briefly; individual cooldowns only affect specific abilities |
| **Reset conditions** | Clear cooldowns during state transitions, reset appropriately on respawn/death |
| **Cooldown reduction** | Offering stats or items that reduce cooldowns creates meaningful build choices |

### 4.3 Combo Systems

Combos transform individual attacks into fluid, rewarding sequences that increase both damage output and player satisfaction.

#### Types of Combo Systems

**Input Chain Combos (Street Fighter style)**
- Specific button sequences within timing windows
- High skill ceiling, rewarding to master
- Example: Light -> Light -> Heavy -> Special within 0.5s windows

**Target Combos (Dial-a-Combo)**
- Pre-defined series of moves that connect automatically
- Lenient input requirements -- player "dials in" the sequence
- Lower barrier to entry, still satisfying
- Common in Roblox combat games

**Juggle Combos**
- Stringing attacks while opponent is airborne or in hitstun
- Requires understanding of hitstun duration and timing
- Deep mechanical skill expression

**Cancel Combos**
- Interrupting one attack's recovery with another attack
- Creates emergent combo routes not explicitly designed
- Highest skill ceiling, requires deep system knowledge

#### Blox Fruits Combo System

Blox Fruits uses a combination approach where players chain attacks across multiple combat pillars:

```
Fruit Ability (stun) -> Fighting Style Move -> Sword Strike -> Fruit Ability (finisher)
```

Each combat pillar (Fruits, Fighting Styles, Swords, Guns) has 2-5 moves that can be woven together. The combo system rewards players who understand:
- Which moves stun (enabling follow-ups)
- Hitstun durations (how long you have before the opponent recovers)
- Movement abilities (gap closers and escape tools)
- Cooldown management (which abilities will be available during the combo)

#### Design Principles for Combo Systems

1. **Hitstun must be carefully tuned**: Too long = infinite combos (frustrating to receive); too short = combos feel impossible
2. **Combo damage should scale but cap**: Reward combo execution, but don't let one combo delete a full-health opponent
3. **Provide escape mechanics**: Combo breakers, burst escapes, or invincibility frames prevent helplessness
4. **Visual and audio feedback**: Each hit in a combo should feel impactful with escalating feedback
5. **State machine architecture**: Implement combos as explicit state machines with clear transitions, not nested if/else chains

### 4.4 Damage Calculation Patterns

#### Basic Formula

```
Final Damage = (Base Damage * Attack Multiplier * Skill Multiplier)
             - (Target Defense * Armor Multiplier)
             * Critical Hit Multiplier
             * Elemental Effectiveness
             * Random Variance (0.9 - 1.1)
```

#### Common Approaches

**Flat Reduction**
```
Damage Dealt = Attack - Defense
```
- Simple and intuitive
- Problem: High defense makes weak attacks deal 0 damage

**Percentage Reduction**
```
Damage Dealt = Attack * (1 - Defense / (Defense + Constant))
```
- Defense provides diminishing returns (never reaches 100% reduction)
- More balanced at all power levels
- The "Constant" determines how quickly defense falls off

**Level Scaling**
```
Damage Dealt = Base * (1 + 0.05 * Level) * (1 + StatPoints * StatMultiplier)
```
- Damage grows with both level and stat investment
- Common in Roblox RPGs where stat point allocation matters

#### Roblox-Specific Considerations

- **Humanoid.Health** is the native health property, but custom health systems offer more control
- Damage calculations should ALWAYS run on the server
- Display damage numbers on the client for immediate feedback, but resolve actual health changes server-side
- Consider **damage caps** per hit to prevent one-shot exploits
- Implement **minimum damage** floors so no attack ever deals 0

### 4.5 Health/Shield Systems

#### Single Health Bar
```
[████████████████████] 100/100 HP
```
- Simplest approach
- Clear and immediately understandable
- Used when combat is not the primary focus

#### Health + Shield (Layered)
```
Shield:  [████████░░░░░░░░░░░░] 40/100
Health:  [████████████████████] 100/100
```
- Shield absorbs damage before health
- Shield may regenerate faster than health (or regenerate at all while health doesn't)
- Creates tactical decisions: break shield first, then finish quickly

#### Health + Armor (Percentage)
```
Health:  [████████████████████] 100/100  |  Armor: 50% reduction
```
- Armor reduces all incoming damage by a percentage
- More elegant than layered systems but less visible to players

#### Segmented Health (Boss Pattern)
```
[████████████████████] Phase 1
[░░░░░░░░░░░░░░░░░░░░] Phase 2
[░░░░░░░░░░░░░░░░░░░░] Phase 3
```
- Multiple health bars, each representing a boss phase
- Common in Roblox boss fights
- Each phase depletion triggers new mechanics/attack patterns

#### Regeneration Patterns

| Pattern | Description | Best For |
|---------|-------------|----------|
| **Passive regen** | Health slowly regenerates over time | Encouraging aggressive play (recover between fights) |
| **Out-of-combat regen** | Regeneration only when not taking damage for X seconds | Rewarding tactical retreats |
| **Item-based healing** | Consumable items restore health | Creating resource management decisions |
| **Ability-based healing** | Specific abilities restore health | Encouraging team roles (healer) |
| **Kill-based healing** | Defeating enemies restores health | Encouraging aggressive play |

### 4.6 Status Effects (Buffs/Debuffs)

Status effects add strategic depth to combat by introducing temporary modifications to character attributes.

#### Common Buff Types

| Buff | Effect | Duration Pattern |
|------|--------|-----------------|
| **Haste/Speed** | Increases movement or attack speed | Medium (10-30s) |
| **Strength/Power Up** | Increases damage output | Medium (10-30s) |
| **Shield/Protect** | Reduces incoming damage or adds temporary HP | Short-Medium (5-20s) |
| **Regeneration** | Restores health over time | Medium (10-30s) |
| **Invisibility** | Prevents detection by enemies | Short (5-15s) |
| **Invulnerability** | Prevents all damage (i-frames) | Very short (1-3s) |

#### Common Debuff Types

| Debuff | Effect | Duration Pattern |
|--------|--------|-----------------|
| **Poison/Burn (DoT)** | Deals damage over time | Medium (5-15s) |
| **Slow** | Reduces movement speed | Short-Medium (3-10s) |
| **Stun/Freeze** | Prevents all actions | Very short (0.5-3s) |
| **Weaken** | Reduces damage output | Medium (5-15s) |
| **Blind** | Reduces visibility or accuracy | Short (3-8s) |
| **Silence** | Prevents ability usage | Short (3-8s) |

#### Design Principles

1. **Clear visual indicators**: Every active effect should be visible on the character (particles, color tints, icons)
2. **UI status bar**: Show active effects with remaining duration near the health bar
3. **Stacking rules**: Define whether effects stack (multiple poisons), refresh (reapplying resets timer), or are exclusive (only one can be active)
4. **Diminishing returns**: Repeated application of crowd-control effects (stun, freeze) should have reduced duration to prevent permanent lockdown
5. **Cleanse mechanics**: Provide ways to remove debuffs (items, abilities) for counterplay
6. **Boss immunity**: Bosses should be resistant (not always immune) to crowd control -- allow effects but with reduced duration/effectiveness

### 4.7 Boss Fight Design Principles

Boss fights serve as **climactic tests** that validate everything a player has learned, providing spectacle, challenge, and narrative closure.

#### Core Design Principles

1. **Purpose-driven design**: Determine the main reason for the boss (skill test, narrative climax, gear check, spectacle) and ensure everything serves that purpose
2. **Meaningful difficulty**: Challenge should be within the player's capabilities -- they should understand WHY it's hard and what skills are needed to overcome it
3. **Telegraphed attacks**: All attacks must be readable and fair through auditory or visual cues, even if fast or chaotic. Players should be punished for poor timing, not poor visual design
4. **Pattern learning**: Bosses should have recognizable attack patterns that reward observation and memory
5. **Phase-based escalation**: Multiple phases introduce new mechanics, ramp tension, tell a story through gameplay, and test adaptability

#### Phase Structure

**Phase 1 -- "Business as Usual"**
- Boss uses basic attack patterns
- Player learns the boss's rhythm and vulnerabilities
- Relatively manageable damage output
- This phase teaches the player what they need to know

**Phase 2 -- "Escalation"**
- New attack patterns are introduced
- Existing attacks may become faster or deal more damage
- Arena may change (platforms break, new hazards appear)
- Tests the player's ability to adapt under pressure

**Phase 3 -- "Desperation/Climax"**
- Boss enters final form or unleashes ultimate abilities
- Highest intensity, shortest phase
- May combine elements from previous phases
- Victory here should feel truly earned

#### Attack Pattern Design

- **Variety**: Mix melee, ranged, AoE, and movement attacks
- **Readability**: Each attack type should have a distinct tell (windup animation, audio cue, visual warning zone)
- **Unpredictability within structure**: Use randomized selection from attack pools within each phase (not pure random, not pure sequence)
- **Recovery windows**: After big attacks, provide windows where the boss is vulnerable (reward aggressive play)
- **Escalation within patterns**: Attacks that start slow and speed up across the fight

#### Roblox Boss Design Considerations

- **Multiplayer scaling**: If bosses are designed for groups, scale health/damage based on player count
- **Network considerations**: Boss attack telegraphs should be generous enough to account for typical Roblox latency (50-200ms)
- **Performance**: Complex boss arenas with many effects can cause frame drops -- optimize particle effects, limit simultaneous entities
- **Doors' boss design**: The Figure entity in Doors functions as a boss encounter where players must complete a puzzle (assembling a code) while avoiding a blind, sound-tracking entity. The entire encounter is about stealth and puzzle-solving under pressure, not direct combat

---

## 5. Puzzle & Exploration Mechanics

### 5.1 Environmental Puzzles

Environmental puzzles require players to observe, interact with, and manipulate their surroundings to progress. The environment itself contains the tools needed to solve the challenge.

#### Common Environmental Puzzle Types

| Type | Description | Roblox Example |
|------|-------------|----------------|
| **Pressure plates/switches** | Step on plates or flip switches in correct order/combination | Activate floor tiles to open a gate |
| **Object manipulation** | Move, rotate, or stack objects to create paths or activate mechanisms | Push blocks onto pressure plates |
| **Light/reflection** | Direct beams of light using mirrors or reflective surfaces | Redirect a laser to hit a sensor |
| **Water/fluid** | Control water levels or flow to access areas | Flood a room to float up to a ledge |
| **Pattern matching** | Reproduce a pattern seen elsewhere in the environment | Match symbols on rotating dials to a wall mural |
| **Sequence/timing** | Activate elements in order within a time limit | Hit switches 1-2-3-4 before the first resets |
| **Power routing** | Connect wires or pipes to deliver power/fluid to a mechanism | Doors' generator/fuse mechanic |

#### Design Principles

1. **The solution should be in the room**: Everything needed to solve the puzzle should be visible (or discoverable) in the immediate area
2. **Teach through environment, not text**: Use visual language to guide players (lit torches point toward the exit, arrows are etched in walls)
3. **One puzzle, one concept**: Each puzzle should test a single idea. Combining concepts creates complexity, not depth
4. **Escalate gradually**: Introduce a mechanic in a simple form, then create more complex variations
5. **Reward observation**: Players who carefully examine their surroundings should find clues faster

### 5.2 Key/Lock Patterns

The key/lock pattern is the most fundamental gating mechanism in game design. It controls player movement and creates structured exploration.

#### Types of Keys and Locks

| Lock Type | Key Type | Example |
|-----------|----------|---------|
| **Literal lock** | Physical key item | Find a red key to open the red door |
| **Skill gate** | Player ability | Learn double-jump to reach a high platform |
| **Knowledge gate** | Information/code | Find the combination written on a hidden note |
| **Resource gate** | Currency/materials | Pay 1000 coins to unlock the premium area |
| **Quest gate** | Completed objective | Defeat the area boss to access the next region |
| **Level gate** | Character level | Must be Level 50 to enter the Third Sea |
| **Social gate** | Other players | Requires 4 players to activate the mechanism simultaneously |

#### Design Patterns

**Forward gating**: Keys are always found before their corresponding locks. Players never encounter a lock they can't open yet. Simple and frustration-free.

**Backtracking gating (Metroidvania)**: Players encounter locks before finding keys, creating a mental map of "places to revisit." Finding a key becomes exciting because the player remembers where to use it.

**Parallel gating**: Multiple locks exist simultaneously, and players choose which to pursue first. Creates a sense of freedom and agency.

**Nested gating**: Key A opens Lock A, which contains Key B, which opens Lock B. Creates satisfying chains of discovery.

#### Roblox Examples

- **Doors**: Each room requires finding the key (often in furniture) to unlock the door to the next room. Some rooms require multiple keys or fuse components.
- **Blox Fruits**: Islands are level-gated, creating clear "lock" points that the "key" of leveling up opens. The Third Sea requires completing specific quests (quest gate) in addition to level requirements.

### 5.3 Collectible Systems

Collectibles extend engagement by giving players long-term goals that complement the core loop.

#### Collectible Design Patterns

| Pattern | Description | Motivation |
|---------|-------------|-----------|
| **Scattered world items** | Items placed throughout the game world | Exploration reward, environment engagement |
| **Enemy drops** | Collectibles obtained from defeating enemies | Ties collection to combat loop |
| **Achievement-based** | Unlocked by completing specific challenges | Skill/effort validation |
| **Crafting components** | Items that combine into something greater | Creative investment, resource management |
| **Gacha/random** | Random outcomes from eggs, chests, or wheels | Excitement of uncertainty, dopamine hits |

#### Collection Completionism Drivers

1. **Visible progress**: Show "47/100 collected" prominently
2. **Set bonuses**: Completing a subset of a collection grants a reward (collect all 5 "Ocean Pets" for a bonus)
3. **Visual showcase**: Provide a gallery, trophy room, or journal where collections are displayed
4. **Rarity tiers**: Common/Uncommon/Rare/Epic/Legendary creates hierarchy and aspirational targets
5. **Trading support**: Let players trade duplicates, turning excess into social interaction

#### Roblox Examples

- **Blox Fruits**: Collecting different Devil Fruits is a major meta-goal; the "Fruit Collection" tracks discoveries
- **Pet Simulator 99**: The entire game is built around pet collection, with rarity variants (Golden, Rainbow, Shiny) multiplying the effective collection size
- **Adopt Me!**: Pet collection with Neon and Mega Neon variants (fusing 4 same-age pets) creates deep collection trees

### 5.4 Map/World Revelation

How a game reveals its world affects player motivation, exploration satisfaction, and sense of progression.

#### Revelation Patterns

| Pattern | Description | Effect |
|---------|-------------|--------|
| **Full map visible** | Entire world is shown from the start | Player can plan, but less discovery excitement |
| **Fog of war** | Map is hidden until explored | Every step reveals something new |
| **Named but unexplored** | Locations are labeled but details hidden | Creates anticipation and goals ("What's in the Dark Forest?") |
| **Progressive unlocking** | New areas unlock as player progresses | Clear forward momentum, prevents overwhelm |
| **Hub-and-spoke** | Central area connects to unlockable branches | Structured exploration with a home base |

#### Design Considerations

1. **Breadcrumbing**: Show glimpses of future areas (visible but inaccessible islands, locked doors with glowing edges) to build anticipation
2. **Scale communication**: Let players see the scope of what's available to create aspirational goals
3. **Return rewards**: Give players reasons to revisit earlier areas with new abilities or during events
4. **Landmarks**: Use distinct visual features so players can navigate by sight, not just minimap

### 5.5 Hidden Areas and Secrets

Secrets create **discovery moments** that reward observant and curious players, driving social sharing and repeat exploration.

#### Secret Design Principles

1. **The door must be visible**: For players to wonder what's behind a door, they need to know the door exists. Hidden secrets should have subtle indicators -- a wall that's slightly different, a sound that only plays in one spot, an NPC that hints at something
2. **Reward proportional to difficulty**: Easy-to-find secrets give small rewards; deeply hidden secrets give substantial ones
3. **Multiple discovery methods**: Some secrets found through observation, some through experimentation, some through social sharing (players telling each other)
4. **Retroactive revelation**: When players gain new abilities or knowledge, previously explored areas should become "littered with question marks" -- things they walked past before now reveal new significance

#### Secret Types in Roblox Games

| Secret Type | Description | Example |
|-------------|-------------|---------|
| **Hidden rooms** | Areas accessible through obscure paths | A wall that can be walked through |
| **Easter eggs** | References or jokes hidden in the world | Developer names, pop culture references |
| **Secret NPCs** | Characters that appear under specific conditions | NPCs that only appear at certain times or after specific actions |
| **Hidden mechanics** | Undocumented interactions | Combining specific items creates a unique effect |
| **Lore items** | World-building content found in hidden places | Notes, recordings, environmental storytelling |
| **Developer rooms** | Behind-the-scenes areas | Common in Roblox; often contain unique badges |

### 5.6 Narrative Integration with Mechanics

**Ludonarrative harmony** occurs when game mechanics and story reinforce each other. When they conflict, it creates **ludonarrative dissonance** -- the player's actions contradict the story being told.

#### Integration Strategies

**Environmental storytelling**: Scatter visual and audio narrative elements throughout the game world. Players piece together the story as they play, rather than being told it through cutscenes.
- Audio logs and diaries
- Visual details in the environment (a room with claw marks tells a story)
- NPC behavior and ambient dialogue
- Environmental changes reflecting narrative events

**Mechanic-as-metaphor**: Game mechanics themselves communicate narrative meaning.
- A horror game where the player character moves slowly communicates vulnerability
- A puzzle game where pieces don't fit easily communicates the difficulty of the narrative problem
- Doors' mechanic of hiding in wardrobes while entities pass communicates powerlessness and survival instinct

**Progressive ability acquisition**: New abilities are narratively justified and expand both gameplay and story possibilities.
- Gaining a new power coincides with a story revelation
- The ability to reach new areas tells the story of growing competence
- In Blox Fruits, gaining a Devil Fruit power is both a gameplay upgrade and a narrative event (eating a mystical fruit)

**Quest design as narrative vehicle**: Well-designed quests advance the story through player action rather than exposition.
- The player DOES the important thing rather than being TOLD about it
- Quest objectives mirror narrative goals (escorting a character = relationship building; destroying an artifact = thematic choice)

---

## 6. Economy Design

### 6.1 Resource Sinks and Faucets

A game economy operates on the principle of **flow**: resources enter through faucets and leave through sinks. Balance between these determines economic health.

#### Faucets (Resource Sources)

| Faucet | Description | Control Mechanism |
|--------|-------------|-------------------|
| **Quest/mission rewards** | Currency earned from completing objectives | Quest availability, reward amounts |
| **Enemy drops** | Currency/items dropped by defeated enemies | Drop rates, enemy spawn rates |
| **Passive income** | Currency generated over time (idle mechanics) | Generation rate, caps |
| **Daily/login rewards** | Currency given for showing up | Fixed amounts, streak multipliers |
| **Trading profits** | Currency gained from advantageous trades | Market dynamics |
| **Event rewards** | Special event payouts | Event frequency, reward amounts |
| **Premium purchase** | Real-money currency conversion | Robux pricing, pack sizes |

#### Sinks (Resource Drains)

| Sink | Description | Effectiveness |
|------|-------------|---------------|
| **Upgrade costs** | Spending currency to improve gear/stats | High -- directly tied to core loop |
| **Consumables** | One-use items (potions, boosts) | Medium -- creates recurring demand |
| **Crafting/merging** | Combining items (consuming components) | High -- turns excess into progression |
| **Repair costs** | Maintaining equipment durability | Medium -- controversial; can feel punitive |
| **Transaction fees** | Tax on trades/marketplace sales | High for mature economies |
| **Cosmetic purchases** | Spending on appearance items | High -- aspirational, non-power-affecting |
| **Gacha/eggs** | Spending currency on random outcomes | Very high -- combines sink with excitement |
| **Prestige resets** | Losing currency on rebirth | Extreme -- nuclear option for inflation control |

#### Balancing Principles

1. **Track currency supply**: Monitor total currency in circulation across all players
2. **Prefer elastic sinks**: Sinks that scale with player activity (e.g., upgrade costs that increase with level) are better than flat maintenance costs
3. **Transaction taxes**: Taking a percentage of every trade removes currency where it's most abundant (active traders/rich players) while preserving new player holdings
4. **Dynamic adjustment**: The most sophisticated systems track total money in the game and dynamically adjust drop rates and shop prices (as used in games like Alter Aeon, where players with over 1 million currency pay a 2% tax on excess holdings)
5. **Sink fun**: The best sinks are things players WANT to do (upgrade, collect, customize), not penalties (repair costs, death taxes)
6. **Multiple sink layers**: Provide sinks at every stage of progression so no player accumulates unchecked wealth

### 6.2 Trading Systems

Trading transforms single-player economies into social ecosystems that dramatically extend engagement and retention.

#### Architecture Requirements

**Server-Side Authority**: All trade logic must run on the server. Never trust the client with trade requests, validations, confirmations, or item transfers.

**Unique Item Identification**: Every tradeable item needs a persistent unique ID (combining timestamp, player ID, and random strings) to prevent duplication and enable ownership tracking.

**Atomic Transactions**: Both players' inventories must update together or not at all, preventing exploits during connection drops.

#### UI Design Best Practices

- **Dual-panel layout**: Display both players' offers side-by-side with item names, rarity indicators, and value estimates
- **Item locking**: Once added to trade, items cannot change without notifying both players
- **Confirmation countdown**: A 5-second delay after both players accept allows final verification
- **Summary screen**: Clear display of what each player gives/receives before execution

#### Scam Prevention

| Measure | Implementation |
|---------|---------------|
| **Swap protection** | Items lock once placed; any change resets both players' acceptance |
| **Trade history** | Server-side logging of all trades for dispute resolution |
| **Level/playtime gates** | Minimum level 5-10 or X hours playtime before trading is unlocked |
| **Value warnings** | Alert players when trade appears significantly unbalanced |
| **Cooldowns** | Prevent rapid-fire trading (potential exploit indicator) |
| **Rollback capability** | Ability to reverse trades with confirmed scam evidence |

#### Economy Impacts of Trading

- **Value emerges organically**: Players determine item values through supply and demand (as in Adopt Me!'s pet trading)
- **Rare items gain social currency**: Limited-edition items become status symbols and trade commodities
- **Item sinks through crafting**: Allow consuming multiple items to create something better (Neon pets in Adopt Me! require fusing 4 full-grown pets)
- **Monitor for anomalies**: Watch for unusual trade volumes or severely unbalanced trades that may indicate exploits

### 6.3 Marketplace Design

Marketplaces formalize trading into structured systems, typically with search, listing, and bidding features.

#### Marketplace Types

| Type | Description | Pros | Cons |
|------|-------------|------|------|
| **Direct peer-to-peer** | Players trade directly face-to-face | Simple, social | Requires both online, scam risk |
| **Auction house** | Players list items for bidding | Price discovery, async trading | Complex to build, can feel impersonal |
| **Buy order/sell order** | Players post what they want to buy or sell | Efficient, market-like | Can be confusing for young players |
| **NPC shop** | Fixed-price items from NPC vendors | Controlled economy, simple | No player agency in pricing |

#### Design Considerations

1. **Search and filtering**: Players must be able to find what they want quickly
2. **Listing fees**: Small fee to list items prevents spam listings (also serves as a currency sink)
3. **Transaction fees**: Percentage taken from sales (typically 5-15%) acts as major currency sink
4. **Price history**: Showing historical prices helps players make informed decisions
5. **Listing duration**: Time-limited listings prevent marketplace clutter
6. **Reserve prices**: Minimum acceptable prices prevent predatory low-ball purchases

### 6.4 Inflation Control

Inflation in games is a sustained rise in average prices driven by more currency chasing the same or fewer items. It destroys the new player experience (everything costs too much) and devalues effort.

#### Three Primary Levers

1. **Money supply**: Total currency in circulation (controlled by faucet rates)
2. **Velocity**: How quickly currency changes hands (affected by trade activity)
3. **Sink elasticity**: How effectively sinks scale with economic growth

#### Anti-Inflation Strategies

| Strategy | Mechanism | Example |
|----------|-----------|---------|
| **Dynamic drop rates** | Reduce currency drops when supply is high | Track total economy, auto-adjust |
| **Progressive taxation** | Higher sinks for wealthier players | 2% tax on holdings above 1M |
| **New sink content** | Regular release of desirable items to spend on | Seasonal cosmetics, new upgrade tiers |
| **Currency caps** | Limit how much currency a player can hold | Soft caps with overflow penalties |
| **Seasonal resets** | Periodically reduce all currency | Battle pass seasons, prestige resets |
| **Bind-on-pickup items** | Some items can't be traded, preventing hoarding | Best gear earned, not bought |
| **Controlled supply of tradeable items** | Limit item creation rates | Deliberate release schedules, limited editions |

#### Monitoring Metrics

- **Total currency in circulation** (per player average and median)
- **Currency inflow rate** (how fast new currency enters)
- **Currency outflow rate** (how fast currency is removed)
- **Average item prices** over time (should be stable, not climbing)
- **Time-to-target** (hours to buy a mid-tier item -- this should remain roughly constant for new players)
- **Gini coefficient** (wealth inequality -- extreme inequality signals economy problems)

### 6.5 Premium Currency Integration (Robux)

Robux integration in Roblox games requires careful design to avoid pay-to-win perceptions while maintaining revenue.

#### Monetization Tiers

**Tier 1 -- Cosmetic Only**
- Skins, effects, animations, titles
- No gameplay advantage
- Highest community acceptance
- Example: Pet Simulator's cosmetic overlays

**Tier 2 -- Time Convenience**
- 2x XP boosts, faster travel, auto-collect
- Saves time but doesn't grant exclusive power
- Generally accepted if non-paying players can reach the same goals
- Example: Blox Fruits' 2x XP gamepass, faster boats

**Tier 3 -- Content Access**
- VIP areas, additional game modes, extra character slots
- Acceptable if free content is substantial
- Example: Gamepasses unlocking bonus areas or game modes

**Tier 4 -- Power Advantage (Risky)**
- Stronger weapons, exclusive abilities, stat boosts
- Risks community backlash ("pay-to-win")
- Must be balanced carefully if used at all
- Generally avoided by the most successful Roblox games

#### Pricing Psychology

| Tactic | Description |
|--------|-------------|
| **Anchoring** | Show the most expensive pack first, making cheaper ones feel reasonable |
| **Bundle discounts** | "Best value!" tags on larger packs encourage higher spending |
| **Currency abstraction** | Robux as intermediary disconnects spending from real-money amounts |
| **First-purchase bonus** | Double currency on first buy lowers the barrier to initial spending |
| **Loss aversion** | Unspent Robux creates a sunk cost that encourages further spending ("might as well use it") |

#### Ethical Guidelines

1. **Never make the core experience unplayable without spending**: The full core loop must be fun and accessible for free
2. **Be transparent about odds**: If selling random outcomes (eggs, crates), display drop rates
3. **Provide earning alternatives**: Hard currency should be obtainable (slowly) through gameplay
4. **Avoid targeting vulnerable players**: No manipulative practices targeted at children (Roblox's primary demographic)
5. **Value for money**: Premium purchases should feel worth the cost and maintain value over time
6. **No bait-and-switch**: Never nerf or remove items that players paid real money for

---

## 7. Sources

### Core Loop Design
- [Roblox Core Loops Documentation](https://create.roblox.com/docs/production/game-design/core-loops)
- [Designing The Core Gameplay Loop: A Beginner's Guide](https://gamedesignskills.com/game-design/core-loops-in-gameplay/)
- [Game Loop Basics: Key Types & Design Tips for 2026](https://www.hitem3d.ai/blog/en-What-is-a-Game-Loop-The-Core-Concept-Every-Game-Designer-Must-Understand/)
- [Understanding Game Structure: The Core Game Loop](https://thedesignlab.blog/2025/01/27/understanding-game-structure-the-core-game-loop/)
- [Core Gameplay Loop Design: Small Tweaks, Big Engagement](https://blog.gamedistribution.com/core-gameplay-loop-design-small-tweaks-big-engagement/)
- [Top 5 Roblox Games of 2026: What Makes Them Dominate](https://studiokrew.com/blog/top-games-on-roblox-and-analysis-2026/)
- [Lessons from Blox Fruits on Roblox](https://naavik.co/digest/blox-fruits-lessons/)
- [RPG Core Loop Discussion - Roblox Developer Forum](https://devforum.roblox.com/t/rpg-core-loop-is-lacking/3325777)

### Player Motivation
- [Bartle Taxonomy of Player Types - Wikipedia](https://en.wikipedia.org/wiki/Bartle_taxonomy_of_player_types)
- [Bartle's Player Types for Gamification - IxDF](https://ixdf.org/literature/article/bartle-s-player-types-for-gamification)
- [Self-Determination Theory for Multiplayer Games](https://digitalthrivingplaybook.org/big-idea/self-determination-theory-for-multiplayer-games/)
- [Intrinsic vs Extrinsic Motivation in Mobile Games](https://adriancrook.com/intrinsic-vs-extrinsic-motivation-in-mobile-games/)
- [The Psychology of Player Motivation](https://daydreamsoft.com/blog/the-psychology-of-player-motivation-understanding-what-keeps-gamers-engaged)
- [Cognitive Flow: The Psychology of Great Game Design](https://www.gamedeveloper.com/design/cognitive-flow-the-psychology-of-great-game-design)
- [Flow Theory in Game Design](https://www.bloodmooninteractive.com/articles/flow-theory.html)
- [Flow in Games - Jenova Chen MFA Thesis](https://www.jenovachen.com/flowingames/Flow_in_games_final.pdf)

### FOMO & Events
- [The Allure of FOMO in Games](https://redharegames.wordpress.com/2025/05/16/simple-article-the-allure-of-fomo-in-games/)
- [How Seasonal Events Boost Player Retention](https://adriancrook.com/how-seasonal-events-boost-player-retention/)
- [FOMO as a Behavioral Manipulation Mechanism](https://medium.com/@milijanakomad/product-design-and-psychology-the-exploitation-of-fear-of-missing-out-fomo-in-video-game-design-5b15a8df6cda)
- [Seasonal Game Design: Thematic Content Drives Engagement](https://www.ainvest.com/news/seasonal-game-design-thematic-content-drives-engagement-revenue-key-calendar-events-2509/)

### Progression Systems
- [Progression Curves in Game Design](https://dev.to/sam_novak_574b07811e18495/progression-curves-in-game-design-why-good-systems-feel-invisible-and-bad-ones-feel-like-grind-26bo)
- [GameDesign Math: RPG Level-based Progression](https://www.davideaversa.it/blog/gamedesign-math-rpg-level-based-progression/)
- [Game Progression and Progression Systems](https://gamedesignskills.com/game-design/game-progression/)
- [Daily Rewards, Streaks, and Battle Passes in Player Retention](https://www.designthegame.com/learning/tutorial/daily-rewards-streaks-battle-passes-player-retention)
- [The Math of Idle Games, Part III](https://blog.kongregate.com/the-math-of-idle-games-part-iii/)
- [Prestige Mechanic - Profectus](https://moddingtree.com/guide/recipes/prestige)

### Combat Mechanics
- [The Basics of Combat Games: Hitboxes - Roblox Developer Forum](https://devforum.roblox.com/t/the-basics-of-combat-games-hitboxes/3002930)
- [Breaking Down a Combat System into Components - Roblox Developer Forum](https://devforum.roblox.com/t/breaking-down-a-combat-system-into-its-components/3976932)
- [Hit Detection for Melee Combat - Roblox Developer Forum](https://devforum.roblox.com/t/what-is-the-best-hit-detection-method-for-a-melee-combat-system/1534593)
- [Boss Battle Design and Structure - Gamedeveloper](https://www.gamedeveloper.com/design/boss-battle-design-and-structure)
- [Boss Design: How to Make an Unforgettable Boss Battle](https://gamedesignskills.com/game-design/game-boss-design/)
- [The Design of Combos and Chains](https://www.gamedeveloper.com/design/the-design-of-combos-and-chains)
- [Combat (Combos) - Blox Fruits Wiki](https://blox-fruits.fandom.com/wiki/Combat/Combos)
- [Fighting Styles - Blox Fruits Wiki](https://blox-fruits.fandom.com/wiki/Fighting_Styles)

### Puzzle & Exploration
- [13 Rules for Escape Room Puzzle Design - The Codex](https://thecodex.ca/13-rules-for-escape-room-puzzle-design/)
- [Designing Game Play for Escape Rooms Using Video Game Techniques](https://www.gamedeveloper.com/design/designing-game-play-for-escape-rooms-using-video-game-design-techniques)
- [The Lock and Key Design Pattern](https://howtomakeanrpg.com/r/a/what-is-the-lock-and-key-design-pattern.html)
- [The Secret to Designing Mysterious Games - Mark Brown](https://gmtk.substack.com/p/the-secret-to-designing-mysterious)
- [Designing and Integrating Puzzles in Action-Adventure Games](https://www.gamedeveloper.com/design/designing-and-integrating-puzzles-in-action-adventure-games)
- [DOORS Wiki - Fandom](https://doors-game.fandom.com/wiki/DOORS)

### Economy Design
- [Sinks & Faucets: Lessons on Designing Effective Virtual Game Economies](https://medium.com/1kxnetwork/sinks-faucets-lessons-on-designing-effective-virtual-game-economies-c8daf6b88d05)
- [Designing Game Economies: Inflation, Resource Management, and Balance](https://medium.com/@msahinn21/designing-game-economies-inflation-resource-management-and-balance-fa1e6c894670)
- [Game Economy Design in Free-to-Play Games - Machinations.io](https://machinations.io/articles/game-economy-design-free-to-play-games)
- [Types of Game Currencies in Mobile Free-to-Play](https://www.gamedeveloper.com/business/types-of-game-currencies-in-mobile-free-to-play)
- [Designing a Trading System for Your Roblox Game](https://www.creation.dev/blog/roblox-trading-system-design)
- [Roblox Game Monetization Guide - Developer Forum](https://devforum.roblox.com/t/roblox-game-monetization-guide/1235207)
- [Roblox Monetization Guide 2025 - Gamepasses & Dev Products](https://boostroom.com/blog/monetization-for-creators-gamepasses-dev-products)
- [Gold Sink - Wikipedia](https://en.wikipedia.org/wiki/Gold_sink)

### Narrative & Status Effects
- [Why Have Status Effects in Games? - Red Hare Studios](https://redharegames.wordpress.com/2025/11/17/simple-article-why-have-status-effects-in-games/)
- [Status Effects - Wikipedia](https://en.wikipedia.org/wiki/Status_effect)
- [Ludonarrative - Vaia](https://www.vaia.com/en-us/explanations/computer-science/game-design-in-computer-science/ludonarrative/)
- [Ludonarrative Dissonance - Wikipedia](https://en.wikipedia.org/wiki/Ludonarrative_dissonance)
