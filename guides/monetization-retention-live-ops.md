# Monetization, Player Retention & Live Operations for Roblox Games

A comprehensive reference guide for AI agents and developers building Roblox games. Covers revenue models, ethical monetization, retention systems, live operations, growth strategies, and community building.

---

## Table of Contents

1. [Roblox Monetization Models](#1-roblox-monetization-models)
2. [Ethical Monetization](#2-ethical-monetization)
3. [Retention Mechanics](#3-retention-mechanics)
4. [Live Operations](#4-live-operations)
5. [Growth & Discovery](#5-growth--discovery)
6. [Community Building](#6-community-building)

---

## 1. Roblox Monetization Models

Roblox provides several distinct monetization channels. A well-designed game typically combines multiple models to create diversified revenue streams.

### 1.1 Game Passes (One-Time Purchases)

Game Passes are permanent, one-time purchases that grant players lasting benefits. Once purchased, a Game Pass persists across sessions indefinitely.

**Common Game Pass Types:**
- **VIP Access** -- Exclusive areas, chat tags, or cosmetic perks
- **Multiplier Boosts** -- 2x earnings, 2x XP, 2x speed
- **Exclusive Cosmetics** -- Skins, trails, auras, titles
- **Quality-of-Life** -- Extra inventory slots, auto-collect, fast travel
- **Gameplay Unlocks** -- Additional character classes, tools, or abilities

**Pricing Tiers:**

| Tier | Price Range | Best For |
|---|---|---|
| Entry | 25-99 Robux | Small cosmetics, minor boosts |
| Standard | 100-499 Robux | VIP access, single multipliers |
| Premium | 500-1,999 Robux | Exclusive items, bundled perks |
| Luxury | 2,000-5,000+ Robux | Ultimate packages, rare items |

**Key API -- MarketplaceService:**

```lua
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local GAME_PASS_ID = 123456789

-- Check ownership (server-side)
local function hasGamePass(player: Player): boolean
    local success, ownsPass = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, GAME_PASS_ID)
    end)
    return success and ownsPass
end

-- Prompt purchase (server-side)
local function promptPurchase(player: Player)
    MarketplaceService:PromptGamePassPurchase(player, GAME_PASS_ID)
end

-- Listen for completed purchases
MarketplaceService.PromptGamePassPurchaseFinished:Connect(
    function(player: Player, gamePassId: number, wasPurchased: boolean)
        if wasPurchased and gamePassId == GAME_PASS_ID then
            -- Grant the benefit immediately
            grantVIPBenefits(player)
        end
    end
)

-- On player join, check existing ownership
Players.PlayerAdded:Connect(function(player: Player)
    if hasGamePass(player) then
        grantVIPBenefits(player)
    end
end)
```

**Best Practices:**
- Always wrap API calls in `pcall()` since they can fail due to network issues
- Check ownership on `PlayerAdded` to grant benefits to returning owners
- Cache ownership results to reduce API calls during a session
- Clearly communicate what each Game Pass provides before purchase

### 1.2 Developer Products (Consumable Purchases)

Developer Products are repeatable purchases for consumable or stackable items. They are the primary driver of recurring revenue in most Roblox games.

**Common Developer Product Types:**
- **Currency Packs** -- 100 coins, 500 coins, 1000 coins (with bonus tiers)
- **Temporary Boosts** -- 30-minute 2x XP, 1-hour luck boost
- **Consumable Items** -- Potions, revives, extra lives
- **Loot/Crate Opens** -- Random reward containers
- **Skip Timers** -- Instant completion of timed mechanics

**Key API -- ProcessReceipt Callback:**

The `ProcessReceipt` callback is the only correct way to handle Developer Product purchases. It must be set exactly once in a single server-side Script.

```lua
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local purchaseHistoryStore = DataStoreService:GetDataStore("PurchaseHistory")

-- Product ID to handler mapping
local productHandlers = {
    [111111111] = function(player: Player) -- 100 Coins
        local leaderstats = player:FindFirstChild("leaderstats")
        if leaderstats then
            leaderstats.Coins.Value += 100
        end
        return true
    end,
    [222222222] = function(player: Player) -- 2x XP Boost (30 min)
        applyTemporaryBoost(player, "XP", 2, 30 * 60)
        return true
    end,
}

MarketplaceService.ProcessReceipt = function(receiptInfo)
    -- receiptInfo fields:
    --   .PurchaseId (string) -- unique receipt identifier
    --   .PlayerId (number)
    --   .ProductId (number)
    --   .PlaceIdWherePurchased (number)
    --   .CurrencySpent (number)
    --   .CurrencyType (Enum.CurrencyType)

    -- Check if already processed (idempotency)
    local playerProductKey = receiptInfo.PlayerId .. "_" .. receiptInfo.PurchaseId
    local success, alreadyProcessed = pcall(function()
        return purchaseHistoryStore:GetAsync(playerProductKey)
    end)
    if success and alreadyProcessed then
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    -- Find the player
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
    if not player then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    -- Execute the handler
    local handler = productHandlers[receiptInfo.ProductId]
    if not handler then
        warn("No handler for product:", receiptInfo.ProductId)
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    local handlerSuccess = handler(player)
    if not handlerSuccess then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    -- Record the purchase
    pcall(function()
        purchaseHistoryStore:SetAsync(playerProductKey, true)
    end)

    return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- Prompt a developer product purchase
local function promptProductPurchase(player: Player, productId: number)
    MarketplaceService:PromptProductPurchase(player, productId)
end
```

**Critical Implementation Notes:**
- **Never** use `PromptProductPurchaseFinished` to grant items -- only `ProcessReceipt` is reliable
- `ProcessReceipt` is called for all unresolved purchases, including retries for past failures
- Always implement idempotency checks using a DataStore to prevent duplicate grants
- Return `NotProcessedYet` if the player is not in-game; Roblox will retry later
- Set `ProcessReceipt` only once; it handles ALL developer products

### 1.3 Creator Rewards (Engagement-Based Revenue)

As of July 2025, the legacy Engagement-Based Payouts (Premium Payouts) system was replaced by the **Creator Rewards** program. This system pays creators Robux based on player engagement without requiring any direct player purchases.

**Two Reward Components:**

1. **Daily Engagement Rewards** -- Pays 5 Robux per qualified user session. A session qualifies when:
   - The experience is one of the first three experiences the user visits that day
   - The user spends at least 10 minutes in the experience
   - The user is an "Active Spender" (has spent at least $9.99 USD on Roblox in the past 60 days)

2. **Audience Expansion Rewards** -- Compensates developers for bringing new users to their experience or reactivating lapsed users who return to the platform.

**Key Characteristics:**
- Payouts are not capped and grow with engagement
- No additional code is needed -- rewards are automatic based on analytics
- Replaced both the old Premium Payout system and the Creator Affiliate program
- Revenue from Creator Rewards can represent 20-40% of total revenue for popular games

**Optimization Strategies:**
- Design for long, engaging sessions (10+ minutes)
- Create content that makes your game a player's first destination each day
- Implement social features that bring lapsed players back
- Focus on retention: returning users contribute more than one-off visitors

### 1.4 Paid Access Games

Paid Access allows developers to charge players before they can enter an experience. Roblox introduced real-money (USD) paid access pricing tiers in late 2024 with significantly improved revenue shares.

**Pricing Tiers and Revenue Shares:**

| Price | Developer Earns | Revenue Share |
|---|---|---|
| $9.99 | $4.99 | 50% |
| $29.99 | $17.99 | 60% |
| $49.99 | $34.99 | 70% |

Compare this to the standard Robux flow where developers effectively earn ~24-27% of player spend after Roblox's cut and DevEx conversion.

**Eligibility Requirements:**
- Creator must be 13+ years old
- Verified photo ID and email required
- The experience must be complete and playable without additional required purchases
- Optional in-game purchases (upgrades, cosmetics) are permitted

**When to Use Paid Access:**
- High-quality, content-rich experiences that justify upfront cost
- Games targeting older demographics willing to pay for premium experiences
- Narrative-driven or simulation games with significant development investment
- Testing and early access phases where a smaller, committed player base is preferred

**Trade-offs:**
- Higher revenue per user but dramatically smaller player base
- Eliminates viral growth potential from free-to-play discovery
- Cannot be combined with Private Server monetization simultaneously

### 1.5 Private Servers as Revenue

Private Servers provide recurring monthly subscription revenue. Players pay a monthly Robux fee for their own dedicated server instance.

**Implementation:**

```lua
-- Detect if the current server is a private server
if game.PrivateServerId ~= "" then
    -- This is a private server
    local ownerId = game.PrivateServerOwnerId
    -- Grant server owner special privileges
    -- Customize server settings based on owner preferences
end
```

**Pricing Recommendations:**
- Casual/social games: 10-100 Robux/month
- Mid-complexity games: 100-300 Robux/month
- Feature-rich competitive games: 300-500 Robux/month
- Free private servers (for social/engagement): 0 Robux (boosts Creator Rewards via co-play signals)

**Revenue Characteristics:**
- Recurring monthly payments provide predictable income
- Players renew automatically until they cancel
- Particularly effective for RPGs, farming games, competitive games, and social roleplay
- Free private servers contribute to the "intentional co-play days" signal that boosts algorithmic discovery

### 1.6 In-Experience Subscriptions

Roblox supports recurring in-experience subscriptions that auto-renew until canceled. These are distinct from Private Servers and offer custom recurring benefits.

**Key API -- MarketplaceService Subscription Methods:**

```lua
local MarketplaceService = game:GetService("MarketplaceService")

local SUBSCRIPTION_ID = "EXP-subscription-id-here"

-- Prompt subscription purchase
MarketplaceService:PromptSubscriptionPurchase(player, SUBSCRIPTION_ID)

-- Check subscription status
local success, status = pcall(function()
    return MarketplaceService:GetUserSubscriptionStatusAsync(player, SUBSCRIPTION_ID)
end)
if success then
    -- status.IsSubscribed (boolean)
    -- status.IsRenewing (boolean)
end

-- Get detailed subscription info
local success, details = pcall(function()
    return MarketplaceService:GetUserSubscriptionDetailsAsync(player, SUBSCRIPTION_ID)
end)

-- Listen for subscription prompt closing
MarketplaceService.PromptSubscriptionPurchaseFinished:Connect(
    function(player, subscriptionId, didSubscribe)
        if didSubscribe then
            grantSubscriptionBenefits(player)
        end
    end
)
```

**Use Cases:**
- Battle passes / season passes with rolling benefits
- VIP monthly memberships with exclusive perks
- Content tiers (basic vs. premium monthly access)

### 1.7 Immersive Ads and Rewarded Video

Rewarded Video Ads allow eligible creators to monetize players who watch short video advertisements in exchange for in-game rewards.

**How It Works:**
- Players aged 13+ can opt in to watch a 6-30 second video ad
- Players receive a defined in-game reward upon completion
- Creators earn ad revenue from impressions/completions
- Completion rates exceed 90% with viewability over 95%

**Implementation Notes:**
- Enable Rewarded Video in Roblox Studio settings
- Use `AdGui.OnAdEvent` API to detect when a user completes an ad view
- Tie rewards to existing Developer Products (items, boosts, consumables)
- Roblox recommends rewards worth roughly 3-10 Robux in equivalent value
- Direct Robux payouts to players are prohibited

**Eligibility:**
- Experience must meet Roblox ads eligibility requirements
- Now available to all ads-eligible creators (expanded February 2026)
- Over 400 experiences have implemented Rewarded Video ads

### 1.8 Revenue Economics Summary

**Platform Fees:**
- Roblox takes 30% of all Robux transactions; developers retain 70%
- A 1,000 Robux Game Pass yields 700 Robux to the developer

**DevEx (Developer Exchange) Conversion:**
- Rate: approximately 350 Robux = $1 USD
- 700 earned Robux converts to ~$2.00 USD
- Effective developer take rate: ~24-27% of original player purchase price
- Minimum threshold: 30,000 earned Robux (~$85 USD) for cash out
- 2025 update: DevEx rate increased by 8.5% for all creators

**Regional Pricing (Launched April 2025):**
- Prices automatically adjust per region based on purchasing power, exchange rates, and local spending patterns
- Creators set a base price; Roblox optimizes regionally
- Early results: +17% payer conversion in Mexico, +26% in Brazil, +52% in Philippines
- Enabled by default for all passes (as of March 2026)

**Revenue Benchmarks:**
- Typical payer conversion rate: 1-2% (top games achieve ~1.82%)
- ARPPU target for top games: 455+ Robux per paying user
- A game with 100-500 DAU and solid monetization: 10,000-50,000 Robux/month (~$30-$140/month)
- Ideal session length for monetization: 15+ minutes

---

## 2. Ethical Monetization

Roblox's audience skews heavily toward children and young teens. Ethical monetization is not just a moral imperative -- it builds trust, improves retention, and protects against regulatory action.

### 2.1 Pay for Convenience, Not Advantage

The gold standard for ethical monetization is selling time savings and convenience rather than competitive power.

**Acceptable Monetization Patterns:**
- Speed up progress that players can achieve for free (time-savers)
- Cosmetic customization (skins, trails, emotes, chat colors)
- Quality-of-life improvements (auto-collect, larger inventory)
- Convenience features (fast travel, teleportation)
- Additional content access (extra maps, game modes)

**Problematic Patterns:**
- Selling items that provide significant competitive advantage (pay-to-win)
- Gating essential gameplay behind purchases
- Creating artificial frustration to drive spending ("pain points")
- Making free-to-play progression unreasonably slow to coerce purchases

**Guideline:** Monetization should save time, not gate content. Free players should be able to earn everything that paying players can access -- purchases accelerate, they do not exclusively unlock.

### 2.2 Cosmetic-Only Premium Items

Cosmetic monetization is the most player-friendly approach and often generates the highest long-term revenue because it does not create competitive imbalance.

**High-Performing Cosmetic Categories:**
- Character skins and outfits
- Weapon/tool skins (visual only, no stat changes)
- Particle effects, auras, and trails
- Custom chat tags and name colors
- Emotes and animations
- Pet skins and accessories
- Base/house decoration items

**Implementation Approach:**
- Offer a generous base set of free cosmetics so players feel included
- Premium cosmetics should be visually distinct but not "better" in gameplay terms
- Rotate limited-time cosmetics to create urgency without FOMO exploitation
- Allow mixing and matching of free and premium cosmetics

### 2.3 Avoiding Pay-to-Win

Pay-to-win mechanics alienate free players, damage game reputation, reduce the overall player base, and ultimately decrease total revenue.

**Red Lines to Avoid:**
- Power increases exceeding 20-30% over free alternatives
- Exclusive weapons or abilities that are objectively superior
- Paid revival/continue mechanics in competitive modes
- Matchmaking advantages for paying players
- Level or progression skips that place paying players far ahead

**Acceptable Power-Adjacent Purchases:**
- XP boosts that accelerate (not skip) progression
- Multipliers that increase earning rate but not combat power
- Access to additional training/grinding areas (more opportunity, not more power)
- Convenience tools that save time without changing outcomes

### 2.4 Age-Appropriate Spending Limits

Given Roblox's young demographic, developers should self-impose spending guardrails even where the platform does not enforce them.

**Recommended Practices:**
- Cap the maximum useful spend per player (avoid infinite sinks that exploit compulsive behavior)
- Price entry-level items accessibly (25-99 Robux)
- Avoid high-pressure purchase prompts (countdowns, "last chance" pop-ups)
- Do not show purchase prompts during emotional moments (after a loss, during excitement)
- Provide clear value communication before every purchase
- Consider implementing "cool-down" periods between large purchases
- Design developer products with diminishing returns so excessive spending yields less value

### 2.5 Transparency in Random/Loot Mechanics

Roblox has official guidelines requiring probability disclosure for any paid random item system.

**Roblox Policy Requirements:**
- Developers **must** display actual numerical odds (e.g., "30% chance") before any purchase that yields a random result
- This applies to both direct Robux purchases and indirect paths (e.g., buying a coin with Robux, then using that coin for a random reward)
- Non-monetized random rewards (e.g., drops from defeating enemies) do not require disclosure
- Roblox reviews source code and takes moderation action against non-compliant games

**Regional Regulatory Context:**
- Belgium has banned paid loot boxes entirely; Roblox has removed non-compliant content
- UK restricts paid random items for users under 18
- The EU Digital Fairness Act (2026) explicitly targets "gambling-like features in video games"
- Multiple jurisdictions now require probability disclosure as law, not just platform policy

**Implementation Best Practices:**
- Display a clear probability table before any random purchase
- Show the complete item pool and odds for each rarity tier
- Consider offering a "pity system" (guaranteed rare after X opens)
- Provide an alternative direct-purchase path for specific items
- Log and audit your actual drop rates to ensure they match displayed odds

```lua
-- Example: Displaying loot box probabilities
local LOOT_TABLE = {
    { name = "Common Sword",   rarity = "Common",    chance = 0.50 },  -- 50%
    { name = "Rare Shield",    rarity = "Rare",      chance = 0.30 },  -- 30%
    { name = "Epic Helmet",    rarity = "Epic",      chance = 0.15 },  -- 15%
    { name = "Legendary Wing", rarity = "Legendary",  chance = 0.05 },  -- 5%
}

-- Always show this table to the player BEFORE they spend Robux
-- Ensure server-side roll uses the same probabilities
local function rollLoot(): string
    local roll = math.random()
    local cumulative = 0
    for _, item in LOOT_TABLE do
        cumulative += item.chance
        if roll <= cumulative then
            return item.name
        end
    end
    return LOOT_TABLE[#LOOT_TABLE].name -- fallback
end
```

### 2.6 Roblox Marketplace Policies

**Key Policy Points:**
- All in-game purchases must clearly describe what the player receives
- Misleading descriptions or deceptive UI are grounds for moderation
- Experiences must not pressure players to spend Robux
- Paid access games must provide a complete, playable experience without additional required purchases
- Random item mechanics must disclose probabilities
- Real-money gambling or gambling simulations are prohibited
- Content must comply with Roblox Community Standards
- Developers are responsible for ensuring their monetization complies with regional regulations

**Enforcement:**
- Roblox uses both automated tools and human review for compliance
- Non-compliant experiences face warnings, content removal, or experience suspension
- Repeated violations can result in developer account action

---

## 3. Retention Mechanics

Retention is the single most important metric for Roblox game success. The discovery algorithm heavily weights retention signals, creating a virtuous cycle: better retention leads to more algorithmic promotion, which leads to more players, which leads to more revenue.

### 3.1 First-Time User Experience (FTUE) Design

The FTUE determines whether a player becomes a returning user or churns immediately. Roblox's official guidance: get users to the fun in 5 minutes or less.

**FTUE Design Principles:**

1. **Immediate Action** -- Players should be doing something interactive within 10 seconds of joining
2. **Minimal Text** -- Use contextual tooltips and visual cues instead of text walls
3. **Guided Discovery** -- Let players learn by doing, not by reading
4. **Early Reward** -- Deliver a joyful moment after the player completes the core loop for the first time
5. **Progressive Complexity** -- Reveal mechanics gradually as the player demonstrates readiness

**Anti-Patterns to Avoid:**
- Long loading screens with no progress indication
- Forced cutscenes or dialogue before gameplay
- Complex UI presented all at once
- Character creation before the player understands the game
- Tutorials that explain everything before the player cares

**FTUE Implementation Pattern:**

```lua
-- Server-side: Track FTUE progress per player
local DataStoreService = game:GetService("DataStoreService")
local playerDataStore = DataStoreService:GetDataStore("PlayerData")

local FTUE_STEPS = {
    "moved_character",       -- Step 1: Basic movement
    "collected_first_item",  -- Step 2: Core mechanic
    "completed_first_quest", -- Step 3: Goal system
    "visited_shop",          -- Step 4: Monetization awareness
    "earned_first_reward",   -- Step 5: Reward loop
}

local function advanceFTUE(player: Player, step: string)
    local playerData = getPlayerData(player)
    if not playerData.ftueCompleted then
        playerData.ftueStep = step
        -- Fire client event to show next contextual hint
        remoteEvents.FTUEProgress:FireClient(player, step)

        if step == FTUE_STEPS[#FTUE_STEPS] then
            playerData.ftueCompleted = true
            -- Grant FTUE completion reward
            grantReward(player, "ftue_completion_bonus")
        end
    end
end
```

### 3.2 Tutorial Design That Does Not Bore

**The 3-Layer Tutorial Approach:**

1. **Layer 1: Implicit Learning (First 30 seconds)**
   - Level design that naturally teaches movement and camera controls
   - Visual affordances that communicate interactable objects
   - No UI overlays or text -- pure environmental storytelling

2. **Layer 2: Contextual Tooltips (First 2 minutes)**
   - Show control hints only when relevant (e.g., "Press E to collect" when near an item)
   - Dismiss hints after first successful use
   - Use screen-space UI anchored near the relevant game element

3. **Layer 3: Goal-Driven Guidance (First 5 minutes)**
   - Present the first quest/objective that exercises the core loop
   - Provide clear waypoint/marker to the objective
   - Reward completion generously to create positive first impression

**Key Metrics to Track:**
- Time from join to first meaningful action
- FTUE step completion rates (identify where players drop off)
- Percentage of players who complete the full tutorial
- D1 retention of players who completed tutorial vs. those who did not

### 3.3 Day 1, Day 7, Day 30 Retention Strategies

Roblox's official analytics track three key retention cohorts. Each requires different design strategies.

**Day 1 (D1) Retention -- "Did they come back tomorrow?"**

Target benchmark: 15-20% (top games achieve 20%+; action genre 90th percentile shows ~12%+)

Focus areas:
- **Core Loop Quality** -- Is the core mechanic fun enough to repeat? Design repeatable, enjoyable actions that drive progress within a single session
- **FTUE Polish** -- Brief tutorial under 5 minutes leading to the fun quickly
- **Performance** -- Test across devices (mobile, tablet, low-end PC); monitor crash rates and frame performance
- **Session Ender** -- Give players a reason to come back: preview of upcoming content, cliffhanger quest, daily reward preview
- **Community Feedback** -- Establish channels for bug reports and suggestions early

**Day 7 (D7) Retention -- "Did they come back after a week?"**

Target benchmark: 5-8% (top games: ~3%+ at 90th percentile for action genre)

Focus areas:
- **Progression System** -- Establish clear short-term and long-term goals
- **Content Variety** -- Introduce new mechanics, areas, or challenges by day 3-5
- **Difficulty Balancing** -- Maintain engagement without frustration; track step completion rates to identify drop-off points
- **Social Integration** -- By day 7, players should have encountered social features (guilds, trading, co-op)
- **Daily Incentives** -- Daily rewards and streaks become relevant at this stage

**Day 30 (D30) Retention -- "Are they a long-term player?"**

Target benchmark: 2-5%

Focus areas:
- **Endgame System** -- What do players do once they have "beaten" the game? Prestige systems, competitive ranking, collecting
- **Regular Content Updates** -- Smaller updates every 2-4 weeks; major features every 2-3 months
- **Social Mechanics** -- Trading, guilds, PvP, tournaments, and leaderboards create player-to-player investment
- **Community Identity** -- Players who feel part of a community stay longer
- **Seasonal Events** -- Rotating content keeps the game fresh for long-term players

### 3.4 Daily Reward Systems

Daily rewards are one of the simplest and most effective retention tools. They work by creating a habit loop and rewarding players simply for returning.

**Design Principles:**
- Introduce daily rewards at the end of the FTUE, not before the player understands the game
- Rewards should be small and consistent, yet enticing enough to claim daily
- Escalate value over the reward cycle (day 7 reward > day 1 reward)
- Include at least one "aspirational" reward that players can see in advance
- Reset the cycle after completion (7-day or 14-day cycles are standard)

**Implementation:**

```lua
local DataStoreService = game:GetService("DataStoreService")
local dailyRewardStore = DataStoreService:GetDataStore("DailyRewards")

local REWARDS = {
    [1] = { type = "coins", amount = 50 },
    [2] = { type = "coins", amount = 75 },
    [3] = { type = "coins", amount = 100 },
    [4] = { type = "gems",  amount = 5 },
    [5] = { type = "coins", amount = 150 },
    [6] = { type = "coins", amount = 200 },
    [7] = { type = "item",  id = "rare_crate" }, -- Big day 7 reward
}

local SECONDS_PER_DAY = 86400
local STREAK_RESET_THRESHOLD = 2 * SECONDS_PER_DAY -- 48 hours to keep streak

local function checkDailyReward(player: Player)
    local key = "daily_" .. player.UserId
    local success, data = pcall(function()
        return dailyRewardStore:GetAsync(key)
    end)

    if not success then return end

    data = data or { lastClaim = 0, streak = 0 }

    local now = os.time()
    local timeSinceLastClaim = now - data.lastClaim

    if timeSinceLastClaim < SECONDS_PER_DAY then
        -- Already claimed today
        return nil
    end

    -- Determine streak
    local newStreak
    if timeSinceLastClaim > STREAK_RESET_THRESHOLD then
        newStreak = 1 -- Streak broken, reset
    else
        newStreak = (data.streak % #REWARDS) + 1 -- Advance streak
    end

    -- Grant reward
    local reward = REWARDS[newStreak]
    grantReward(player, reward)

    -- Save
    pcall(function()
        dailyRewardStore:SetAsync(key, {
            lastClaim = now,
            streak = newStreak,
        })
    end)

    return reward, newStreak
end
```

### 3.5 Streak Mechanics

Streaks build on daily rewards by adding a consecutive-day bonus that creates increasing commitment.

**Streak Design Patterns:**
- **Escalating Multiplier** -- Each consecutive day increases the reward multiplier (1x, 1.5x, 2x, 2.5x, 3x...)
- **Milestone Rewards** -- Special bonus at day 7, 14, 30 (e.g., exclusive cosmetic at day 30)
- **Streak Protection** -- Allow players to "save" a streak once per cycle (reduces frustration without eliminating the mechanic)
- **Visual Progress** -- Display streak count prominently; make it a badge of honor
- **Social Visibility** -- Show streak counts to other players to create aspiration

**Anti-Patterns:**
- Punishing missed days too harshly (full reset after one miss alienates casual players)
- Making streak rewards so valuable that missing a day feels devastating
- Not communicating streak status clearly

### 3.6 Social Hooks (Friends Playing)

Social connections are the strongest retention driver on Roblox. The discovery algorithm explicitly tracks "intentional co-play days" as a ranking signal.

**Key API -- SocialService:**

```lua
local SocialService = game:GetService("SocialService")

-- Check if player can send game invites
local function canInvite(player: Player): boolean
    local success, canSend = pcall(function()
        return SocialService:CanSendGameInviteAsync(player)
    end)
    return success and canSend
end

-- Prompt player to invite friends
local function promptInvite(player: Player)
    if canInvite(player) then
        local inviteOptions = Instance.new("ExperienceInviteOptions")
        inviteOptions.InviteMessageId = "invite-message-key" -- configured in Creator Dashboard
        inviteOptions.LaunchData = "invited_by_" .. player.UserId
        SocialService:PromptGameInvite(player, inviteOptions)
    end
end

-- Detect when the invite prompt is closed
SocialService.GameInvitePromptClosed:Connect(function(player, recipientIds)
    -- recipientIds contains the list of invited players
    if #recipientIds > 0 then
        -- Reward the inviter
        grantReward(player, "invite_bonus")
    end
end)

-- Detect invited players joining via launch data
local Players = game:GetService("Players")
Players.PlayerAdded:Connect(function(player)
    local joinData = player:GetJoinData()
    local launchData = joinData.LaunchData
    if launchData and string.find(launchData, "invited_by_") then
        local inviterId = tonumber(string.gsub(launchData, "invited_by_", ""))
        -- Reward both inviter and invitee
        grantReward(player, "invited_friend_bonus")
        local inviter = Players:GetPlayerByUserId(inviterId)
        if inviter then
            grantReward(inviter, "successful_invite_bonus")
        end
    end
end)
```

**Social Retention Features to Implement:**
- **Party System** -- Let players form groups and queue together
- **Friend Activity Feed** -- Show what friends are doing in-game
- **Co-op Bonuses** -- Grant bonus XP/rewards when playing with friends
- **Guilds/Clans** -- Long-term social investment that keeps players returning
- **Trading** -- Player-to-player item exchange creates social economy
- **Leaderboards** -- Friends-only leaderboards create friendly competition
- **Shared Goals** -- Group quests or raids that require coordination

### 3.7 Notification and Re-engagement

Roblox Experience Notifications allow developers to send personalized push notifications to opted-in users (13+) who are outside the game.

**Notification System Details:**
- Available via both Engine (Luau) API and Open Cloud API
- Limit: 1 notification per day per user per experience
- Only users aged 13+ who have opted in will receive notifications
- Notifications are configured in the Creator Dashboard with customizable string templates
- Analytics available: impressions, click-through rates, opt-in counts (requires 100+ impressions)

**Effective Notification Triggers:**
- "Your crops are ready to harvest!"
- "A friend just beat your high score!"
- "The weekly challenge resets in 2 hours"
- "Your pet misses you -- come back and play!"
- "Limited-time event ends tomorrow"

**Best Practices:**
- Personalize notifications based on player state (reference their specific items, progress, friends)
- Time notifications to when the player is most likely to be available
- Do not waste the daily notification on low-value messages
- Test different notification messages and track click-through rates
- Provide genuine value -- the notification should tell the player something actionable

---

## 4. Live Operations

Live operations ("live ops") is the practice of continuously updating and managing a game after launch to maintain engagement, drive revenue, and grow the player base.

### 4.1 Seasonal Events and Updates

Seasonal events are the highest-revenue periods for most Roblox games. Games like Adopt Me! and Pet Simulator 99 demonstrate how events convert excitement into spending without harming retention.

**Seasonal Event Calendar:**

| Season | Timing | Theme Ideas |
|---|---|---|
| Winter/Holiday | Dec 15 - Jan 5 | Snowscapes, gift giving, advent calendars |
| Valentine's | Feb 10 - Feb 20 | Hearts, couples content, pink/red themes |
| Easter/Spring | Late March - April | Egg hunts, pastel colors, gardening |
| Summer | June 15 - Aug 15 | Beach themes, tropical, outdoor activities |
| Halloween | Oct 15 - Nov 5 | Spooky themes, costumes, haunted areas |
| Back to School | Late Aug - Sept | New beginnings, fresh starts |

**Event Design Framework:**

1. **Pre-Event Hype (1-2 weeks before)**
   - Teasers on social media and in-game
   - Countdown timers visible in the game
   - Preview of exclusive event items

2. **Event Launch**
   - New temporary area, mechanics, or game mode
   - Event currency or collectible system
   - Exclusive cosmetics and items (time-limited)
   - Daily event quests for sustained engagement

3. **Mid-Event Refresh (if event > 1 week)**
   - Add new items or challenges halfway through
   - Release "phase 2" content to reignite interest
   - Community milestones (collective goals)

4. **Event Conclusion**
   - Final rewards for accumulated event progress
   - "Last chance" messaging for unclaimed items
   - Transition period before normal operations resume

### 4.2 Limited-Time Content

Limited-time content creates urgency and drives both engagement and spending. However, it must be balanced to avoid toxic FOMO (Fear of Missing Out).

**Healthy Limited-Time Patterns:**
- Seasonal cosmetics that return annually (players know they can get them next year)
- Event participation rewards (effort-based, not purchase-based)
- Rotating shop with items that cycle back periodically
- Time-limited game modes that offer unique rewards

**Unhealthy Patterns to Avoid:**
- One-time-only items that never return (creates extreme FOMO)
- Requiring excessive play time or spending during short windows
- Combining random mechanics with limited time (gacha + time pressure)
- Making limited items significantly more powerful than permanent ones

### 4.3 Community Engagement

**In-Game Community Features:**
- Voting systems for upcoming content (let players choose the next update theme)
- Community challenges with collective progress bars
- Player showcases (featured builds, top scores, creative submissions)
- In-game bulletin boards with update notes and upcoming events

**External Community Management:**
- Regular developer updates (weekly or bi-weekly)
- Patch notes for every update, no matter how small
- "Behind the scenes" content showing development process
- Responding to player feedback visibly and specifically
- Community spotlights featuring player achievements or creations

### 4.4 Update Cadence and Communication

**Recommended Cadence (from official Roblox documentation):**
- **Content Drops**: Every 2-4 weeks (new items, cosmetics, quests)
- **Feature Updates**: Every 1-2 months (new mechanics, areas, systems)
- **Major Expansions**: Every 2-3 months (significant new content, gameplay changes)
- **Seasonal Events**: Aligned with holidays/seasons (4-6 per year)

**Cadence Sustainability Guideline:** Spend fewer than three weeks of effort on each content update cycle to maintain a rapid, sustainable schedule. Focus on art-based content that requires minimal programming:
- Cosmetic items and skins
- Pets, vehicles, furniture
- New maps and environmental pieces
- Quest content using existing systems

**Communication Best Practices:**
- Announce updates before they drop (build anticipation)
- Publish patch notes in-game, on social media, and on Discord
- Use a predictable schedule so players know when to expect updates
- Be transparent about delays or changes to planned content
- Collect and respond to feedback publicly

### 4.5 A/B Testing Approaches

Roblox does not provide built-in A/B testing tools for gameplay, but developers can implement their own systems.

**Manual A/B Testing Framework:**

```lua
-- Server-side A/B test assignment
local DataStoreService = game:GetService("DataStoreService")
local abTestStore = DataStoreService:GetDataStore("ABTests")

local function getTestVariant(player: Player, testName: string): string
    local key = testName .. "_" .. player.UserId
    local success, variant = pcall(function()
        return abTestStore:GetAsync(key)
    end)

    if success and variant then
        return variant -- Return existing assignment
    end

    -- Assign new variant (50/50 split)
    local newVariant = if math.random() < 0.5 then "A" else "B"
    pcall(function()
        abTestStore:SetAsync(key, newVariant)
    end)

    return newVariant
end

-- Usage example: testing two different shop layouts
local variant = getTestVariant(player, "shop_layout_v2")
if variant == "A" then
    showShopLayoutOriginal(player)
else
    showShopLayoutNew(player)
end

-- Track conversion metrics per variant
local function trackEvent(player: Player, testName: string, eventName: string)
    local variant = getTestVariant(player, testName)
    -- Log to analytics: { testName, variant, eventName, timestamp }
    -- Use external analytics (GameAnalytics, custom webhooks) for analysis
end
```

**Roblox Thumbnail A/B Testing:**
- Upload up to 5 thumbnail variants simultaneously
- The system automatically identifies and serves the best performer
- Track Qualified Play-Through Rate (qPTR) per variant
- Wait at least 7 days before making changes
- Test visually distinct concepts, not minor variations

**What to A/B Test:**
- Price points for Game Passes and Developer Products
- Shop layouts and item presentation order
- Reward quantities in daily reward systems
- Tutorial flow and FTUE sequences
- UI placement for purchase prompts
- Notification messages and timing

### 4.6 Analytics and KPIs to Track

#### Roblox Analytics Dashboard

Access via Creator Dashboard (requires verified email, 2FA, and 10+ DAU for 7 consecutive days).

**Engagement KPIs:**

| Metric | Description | Good Benchmark |
|---|---|---|
| DAU | Daily Active Users | Growing trend |
| MAU | Monthly Active Users | 10x+ DAU |
| Average Session Time | Time per play session | 15+ minutes (action 90th: 17.1 min) |
| Session Count | Average sessions per user per day | 1.5+ |
| DAU/MAU Ratio | "Stickiness" -- what fraction of monthly users play daily | 0.2+ (20%) |

**Retention KPIs:**

| Metric | Description | Good Benchmark |
|---|---|---|
| D1 Retention | % of new users returning next day | 15-20% |
| D7 Retention | % of new users returning after 1 week | 5-8% |
| D30 Retention | % of new users returning after 1 month | 2-5% |

**Monetization KPIs:**

| Metric | Description | Good Benchmark |
|---|---|---|
| Conversion Rate (CVR) | % of DAU who are paying users | 1-2% |
| ARPDAU | Average Revenue Per Daily Active User | CVR x ARPPU |
| ARPPU | Average Revenue Per Paying User | 455+ Robux (top tier) |
| Revenue | Total daily/weekly/monthly Robux earned | Growing trend |

**Acquisition KPIs:**

| Metric | Description | Notes |
|---|---|---|
| New Users | First-time players per day | Track sources |
| qPTR | Qualified Play-Through Rate | % of impressions that become engaged plays |
| UUQPTR | Unique User Qualified Play-Through Rate | Top: 3.63% |
| Traffic Sources | Where players discover your game | Home, Search, Friends, Ads |

#### Discovery Algorithm Signals

The Recommended For You (RFY) algorithm uses six primary signals:

1. **Qualified Play-Through Rate (qPTR)** -- Engaging plays / impressions from RFY
2. **7-Day Playtime Per User** -- Capped at 60 minutes/day per experience
3. **7-Day Play Days Per User** -- Unique days of engagement within a week
4. **7-Day Spend Days Per User** -- Days users spend Robux
5. **7-Day Robux Spent Per User** -- Total spending metric
6. **7-Day Intentional Co-Play Days** -- Friends joining via invites, sessions, or private servers

Additionally, the 2026 Home improvements added:
- **Deep Play-Through Rate** -- Measures sustained engagement beyond initial clicks
- **7-Day Qualified Play Sessions** -- Tracks meaningful repeat sessions
- **Dismiss/Not Interested Signals** -- User feedback factored into recommendations

**Benchmarking Tiers:**
- The dashboard compares your experience against similar experiences, genre benchmarks, all experiences, and top tier rankings (Top 200, 500, 1000)
- Benchmarks display 50th-90th percentile ranges
- Filter by age group, gender, country, language, traffic source, payer status, platform, and OS
- Export data to CSV for custom analysis

#### Third-Party Analytics

For more advanced analytics beyond Roblox's built-in tools:
- **GameAnalytics** -- Purpose-built Roblox SDK; funnels, custom events, error tracking
- **Custom Webhook Systems** -- Send event data to external databases for custom dashboards
- **HttpService** -- Use `HttpService:PostAsync()` to send analytics events to external endpoints

---

## 5. Growth & Discovery

### 5.1 Roblox Algorithm and Discovery Page

The Roblox Home page serves over 10.5 billion impressions per day. Understanding the discovery algorithm is essential for organic growth.

**How Discovery Works:**

The Home page consists of multiple "sorts" (rows of game tiles):
- **Recommended For You (RFY)** -- Personalized based on the six algorithm signals (see section 4.6)
- **Standout Games** (formerly Today's Picks) -- Curated sort highlighting novel games with new mechanics, distinctive visuals, or underrepresented genres; creators can submit via a nomination form
- **Continue Playing** -- Games the player has recently played
- **Friends Playing** -- Games friends are currently in
- **Popular** -- High-CCU games
- **Sponsored** -- Paid placement (separate sort, clearly labeled)
- **Avatar Sort** -- Personalized section promoting avatar discovery

**Four Factors Affecting Impressions:**
1. Developer updates and gameplay changes
2. Roblox algorithm modifications
3. Platform seasonality (weekly patterns, holidays, back-to-school)
4. Competitive performance of other games

**Algorithm Optimization Summary:**
Games that appear in the "green zone" across all six metrics receive maximum algorithmic promotion. Focus on:
- Keeping players engaged longer (session time)
- Encouraging return visits (retention)
- Facilitating co-play with friends (social)
- Supporting in-game spending (monetization)
- Optimizing thumbnails for click-through (qPTR)

### 5.2 Thumbnail and Icon Optimization

Thumbnails are the single most controllable factor in discovery conversion. Roblox's Thumbnail Personalization system can automatically serve the best-performing variant.

**Technical Specifications:**
- Game icons: 512 x 512 pixels (square)
- Thumbnails: 16:9 aspect ratio recommended for primary display
- Support up to 5 simultaneous thumbnail variants for A/B testing

**5 Tips from Roblox Staff:**

1. **Do not restart tests within 7 days** -- Allow the algorithm time to identify top performers
2. **Keep multiple thumbnails active** -- Upload up to 5 variations; more options allow better optimization
3. **Showcase new content and gameplay** -- Update thumbnails when new features launch; signals active maintenance
4. **Avoid overly similar thumbnails** -- Test distinct visual concepts (different gameplay scenes, characters, environments)
5. **Monitor qPTR over time** -- Temporary dips after recommendation surges are normal; track patiently

**Measured Impact:**
- Experiences using thumbnail personalization average +12% relative lift in qPTR
- Some experiences see up to +56% increase
- Games with professionally designed icons report 20-30% increase in initial plays

**Visual Design Best Practices:**
- Use vibrant, high-contrast colors (neon pinks, electric blues, glowing greens)
- Highlight key gameplay moments or characters
- Include text sparingly -- the image should communicate the genre/theme
- Maintain consistent visual branding across all marketing materials
- Test one variable at a time when iterating on designs
- Avoid misleading imagery that does not represent actual gameplay

### 5.3 Game Title and Description SEO

**Title Optimization:**
- Include primary keywords that describe the genre/gameplay (e.g., "Tycoon," "Simulator," "RPG," "Obby")
- Keep titles concise and memorable (2-4 words ideal)
- Avoid keyword stuffing or misleading terms
- Match the title to what players would search for
- Study titles of successful games in your genre

**Description Best Practices:**
- Lead with the most compelling gameplay description in the first 1-2 sentences
- Naturally integrate relevant keywords (genre, mechanics, unique features)
- Include a feature list with bullet points
- Mention update frequency and recent additions
- Add social proof if applicable (player count milestones, community size)
- Avoid keyword stuffing -- prioritize readability and flow
- Update descriptions when new content launches

**Game Tags:**
- Research trending tags and tags used by successful games in your genre
- Use all available tag slots
- Combine broad tags (e.g., "Adventure") with specific ones (e.g., "Pets," "Building")

### 5.4 Social Media Promotion

**Platform-Specific Strategies:**

| Platform | Best Content | Audience |
|---|---|---|
| TikTok | Short gameplay clips, funny moments, update teasers | Younger players, viral potential |
| YouTube | Trailers, dev updates, tutorials, lore videos | Engaged community, discovery |
| Twitter/X | Announcements, sneak peeks, polls, community interaction | Developers, core fans |
| Instagram | Visual content, behind-the-scenes, event art | Visual/creative audience |
| Discord | Community hub, feedback, announcements, support | Dedicated player base |

**Content Mix:**
- Game trailers and update previews (30-60 seconds)
- Behind-the-scenes development content
- Challenge videos and shareable moments
- Community spotlight content (player creations, achievements)
- Polls and interactive content that drives engagement
- Lore and worldbuilding content for deeper engagement

### 5.5 YouTuber/Influencer Partnerships

A single video from a top-tier Roblox YouTuber can drive hundreds of thousands of concurrent players within hours. Influencer marketing is the most powerful external growth lever for Roblox games.

**Roblox Star/Video Stars Program:**
- Requires 10+ million cumulative Roblox video views
- 25,000+ average views per Roblox video
- 100,000+ followers on their channel
- Members receive special benefits and early access to features

**Partnership Approaches:**
- **Gifted Access** -- Provide early/exclusive access for content creation
- **Sponsored Videos** -- Pay for dedicated gameplay videos
- **In-Game Integration** -- Create custom content featuring the creator (NPC, item, area)
- **Event Collaboration** -- Partner on limited-time events tied to the creator's brand
- **Revenue Share** -- Offer affiliate commission on players they bring in

**Identifying the Right Partners:**
- Match audience demographics with your game's target audience
- Prioritize engagement rate over raw subscriber count
- Look for creators who genuinely enjoy your game's genre
- Start with mid-tier creators (10K-100K subscribers) for better ROI
- Track referral data to measure actual player acquisition per creator

### 5.6 Cross-Promotion Between Games

**Sponsored Experiences:**
- Pay Robux to place your experience in the "Sponsored" sort on Home and Discover pages
- Clearly labeled as sponsored; separate from organic recommendations
- Set daily budgets and track impressions/clicks

**In-Game Cross-Promotion:**
- If you operate multiple games, add teleport portals or links between them
- Offer rewards in Game A for playing Game B
- Share a common currency or progression system across games
- Create a "game hub" experience that connects all your titles

**Roblox Advertising System (2025-2026):**
- **Sponsored Experiences** -- Sort placement on Home and Discover
- **Immersive Ads** -- In-game image and portal ad units
- **Rewarded Video** -- Opt-in video ads within experiences
- **Homepage Feature** -- Premium 24-hour homepage takeover (brand-tier pricing)
- **Programmatic Buying** -- Available through Google, Amazon DSP, Liftoff, and other DSPs

**Teleportation API for Cross-Game Promotion:**

```lua
local TeleportService = game:GetService("TeleportService")

-- Teleport player to another experience
local TARGET_PLACE_ID = 123456789

local function teleportToGame(player: Player)
    local success, result = pcall(function()
        return TeleportService:TeleportAsync(TARGET_PLACE_ID, { player })
    end)
    if not success then
        warn("Teleport failed:", result)
    end
end
```

---

## 6. Community Building

### 6.1 Discord Servers for Game Communities

Discord is the standard external community platform for Roblox games. It enables real-time communication, feedback collection, and community culture building.

**Server Structure Template:**

```
#welcome-and-rules     -- Server rules and onboarding
#announcements         -- Game updates and events (read-only)
#patch-notes           -- Detailed update logs (read-only)
#general-chat          -- Open discussion
#gameplay-tips         -- Strategy and help
#bug-reports           -- Structured bug reporting
#suggestions           -- Feature requests and ideas
#screenshots           -- Player content sharing
#trading               -- Player-to-player item discussion
#looking-for-group     -- Party finding
#dev-blog              -- Behind-the-scenes content (read-only)
```

**Key Discord Features to Implement:**
- **Verification Bot** -- Link Discord accounts to Roblox accounts for role assignment
- **Update Notifications** -- Automated posting when game updates go live
- **Feedback Forms** -- Structured channels with templates for bug reports and suggestions
- **Moderation Bots** -- Auto-moderation for spam, inappropriate content, and scam prevention
- **Role System** -- Progression-based roles (new player, veteran, VIP, tester)
- **Event Announcements** -- Scheduled events with reminders

### 6.2 In-Game Social Features

**Essential Social Systems:**

1. **Chat Enhancements**
   - Team/party chat channels
   - Proximity-based voice chat (13+)
   - Quick communication emotes/pings
   - Chat customization (color, effects) as monetizable cosmetics

2. **Friends and Groups**
   - Friends list with online status
   - Party/group system for playing together
   - Guild/clan system for long-term social investment
   - Friend activity indicators ("Your friend just found a Legendary item!")

3. **Competitive Social Features**
   - Leaderboards (global, friends-only, daily, weekly, all-time)
   - Achievement showcases on player profiles
   - Ranked competitive modes with visible tier/rank
   - Tournament systems

4. **Cooperative Features**
   - Co-op quests and dungeons
   - Shared progression goals
   - Gift giving between players
   - Trading systems with fair-trade safeguards

### 6.3 User-Generated Content Systems

UGC systems dramatically increase content volume and player investment. When players create content, they become invested in the game's success.

**UGC Implementation Options:**
- **Building Systems** -- Let players build bases, houses, or worlds within the game
- **Custom Avatars/Outfits** -- Allow mixing and matching of appearance elements
- **Map Creation** -- Player-designed levels or areas
- **Pet/Character Customization** -- Detailed customization of companions or characters
- **Player Shops** -- Let players set up in-game storefronts

**Roblox UGC Tools:**
- **Captures API** -- Lets users record gameplay moments within your experience; creators can customize prompts to celebrate in-game events
- **Upload API** (upcoming) -- Enables users to publish and share captured content within the experience
- **Moderation Services** -- All user-uploaded content is subject to moderation before publication

**Moderation Considerations:**
- All player-created content should pass through Roblox's `TextService:FilterStringAsync()` for text
- Use Roblox's content moderation APIs for images and 3D models
- Implement reporting systems for inappropriate player content
- Consider approval queues for publicly visible player creations

```lua
local TextService = game:GetService("TextService")

-- Filter user-generated text content
local function filterText(text: string, fromUserId: number): string
    local success, filteredText = pcall(function()
        local result = TextService:FilterStringAsync(text, fromUserId)
        return result:GetNonChatStringForBroadcastAsync()
    end)
    if success then
        return filteredText
    else
        return "[ Content filtered ]"
    end
end
```

### 6.4 Feedback Collection

**In-Game Feedback Systems:**

```lua
-- Simple rating prompt after key milestones
local function promptRating(player: Player, context: string)
    -- Show UI with 1-5 star rating
    -- context examples: "tutorial_complete", "first_hour", "event_end"
    remoteEvents.ShowRatingPrompt:FireClient(player, context)
end

-- Collect rating response
remoteEvents.SubmitRating.OnServerEvent:Connect(
    function(player: Player, context: string, rating: number, feedback: string)
        -- Validate inputs
        if rating < 1 or rating > 5 then return end
        if #feedback > 500 then return end -- Limit length

        -- Filter feedback text
        local filteredFeedback = filterText(feedback, player.UserId)

        -- Store or send to external analytics
        logFeedback({
            userId = player.UserId,
            context = context,
            rating = rating,
            feedback = filteredFeedback,
            timestamp = os.time(),
        })
    end
)
```

**Feedback Collection Best Practices:**
- Prompt for ratings at natural pause points, not during gameplay
- Keep surveys short (1-2 questions maximum)
- Offer optional open-text feedback for motivated players
- Track satisfaction trends over time, especially around updates
- Use NPS (Net Promoter Score) style questions periodically: "How likely are you to recommend this game to a friend?"
- Act on feedback visibly -- announce changes that came from player suggestions

**External Feedback Channels:**
- Discord #suggestions and #bug-reports channels with structured templates
- Roblox DevForum or game group wall for broader reach
- Social media polls for quick community sentiment checks
- In-game voting systems for upcoming features

### 6.5 Community Moderation

**In-Game Moderation Systems:**
- **Report System** -- Allow players to report others for violations
- **Chat Filtering** -- Always use Roblox's `TextService:FilterStringAsync()` for all user text
- **Kick/Ban System** -- Server-side tools for removing disruptive players

```lua
-- Basic moderation data structure
local DataStoreService = game:GetService("DataStoreService")
local banStore = DataStoreService:GetDataStore("BannedPlayers")

local function isPlayerBanned(userId: number): boolean
    local success, banData = pcall(function()
        return banStore:GetAsync("ban_" .. userId)
    end)
    if success and banData then
        -- Check if ban has expired
        if banData.expiry == 0 then
            return true -- Permanent ban
        end
        return os.time() < banData.expiry
    end
    return false
end

local Players = game:GetService("Players")
Players.PlayerAdded:Connect(function(player)
    if isPlayerBanned(player.UserId) then
        player:Kick("You are banned from this experience.")
    end
end)
```

**Roblox Platform Moderation Tools:**
- Roblox's AI-powered moderation monitors text, voice, images, and 3D models
- The PII Classifier (open-sourced) achieves 98% recall for detecting personal information
- Voice chat moderation provides real-time feedback for policy violations
- All uploaded content undergoes automated and human moderation review

**Community Moderation Best Practices:**
- Establish clear, written rules visible in-game and on Discord
- Train and empower community moderators from your player base
- Use automated tools for first-pass filtering, human review for nuanced situations
- Document moderation actions for consistency and appeal handling
- Respond to reports promptly -- slow moderation erodes community trust
- Create a culture of positive behavior through recognition, not just punishment

---

## Quick Reference: Key Roblox Services and APIs

| Service | Primary Use | Key Methods |
|---|---|---|
| `MarketplaceService` | All monetization | `UserOwnsGamePassAsync()`, `PromptGamePassPurchase()`, `PromptProductPurchase()`, `ProcessReceipt`, `PromptSubscriptionPurchase()`, `GetUserSubscriptionStatusAsync()` |
| `DataStoreService` | Player data persistence | `GetAsync()`, `SetAsync()`, `UpdateAsync()`, `GetDataStore()` |
| `SocialService` | Friend invites, social features | `PromptGameInvite()`, `CanSendGameInviteAsync()` |
| `TeleportService` | Cross-game navigation | `TeleportAsync()` |
| `TextService` | Content moderation | `FilterStringAsync()` |
| `Players` | Player management | `PlayerAdded`, `PlayerRemoving`, `GetPlayerByUserId()` |
| `HttpService` | External API calls | `PostAsync()`, `GetAsync()`, `JSONEncode()`, `JSONDecode()` |

---

## Sources

- [Roblox Creator Documentation -- Monetization Analytics](https://create.roblox.com/docs/production/analytics/monetization)
- [Roblox Creator Documentation -- Retention Analytics](https://create.roblox.com/docs/production/analytics/retention)
- [Roblox Creator Documentation -- Analytics Dashboard](https://create.roblox.com/docs/production/analytics/analytics-dashboard)
- [Roblox Creator Documentation -- Content Updates](https://create.roblox.com/docs/production/game-design/content-updates)
- [Roblox Creator Documentation -- Private Servers](https://create.roblox.com/docs/production/monetization/private-servers)
- [Roblox Creator Documentation -- Subscriptions](https://create.roblox.com/docs/production/monetization/subscriptions)
- [Roblox Creator Documentation -- Immersive Ads](https://create.roblox.com/docs/production/monetization/immersive-ads)
- [Roblox Creator Documentation -- Regional Pricing](https://create.roblox.com/docs/production/monetization/regional-pricing)
- [Roblox Creator Documentation -- Sponsoring Experiences](https://create.roblox.com/docs/production/promotion/sponsoring-experiences)
- [MarketplaceService API Reference](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)
- [SocialService API Reference](https://create.roblox.com/docs/reference/engine/classes/SocialService)
- [Roblox Game Monetization: Complete Revenue Strategy Guide 2025](https://generalistprogrammer.com/tutorials/roblox-game-monetization-complete-revenue-strategy-guide)
- [Roblox Monetization Guide 2025 -- Gamepasses & Dev Products](https://boostroom.com/blog/monetization-for-creators-gamepasses-dev-products)
- [Roblox Rewarded Video Ads: Explaining Roblox Ad Monetization in 2026](https://www.gamebizconsulting.com/blog/roblox-ad-monetization-guide-2026)
- [Introducing Creator Rewards -- Roblox DevForum](https://devforum.roblox.com/t/introducing-creator-rewards-earn-more-by-growing-the-community/3777628)
- [Creator Rewards -- Roblox Wiki](https://roblox.fandom.com/wiki/Creator_Rewards)
- [Boost Your Discovery with the Improved RFY Algorithm -- Roblox DevForum](https://devforum.roblox.com/t/boost-your-discovery-with-the-improved-recommended-for-you-algorithm-and-analytics-for-creators/3587441)
- [How We Are Improving Home This Year -- Roblox DevForum](https://devforum.roblox.com/t/how-we-are-improving-home-this-year/4502571)
- [5 Tips from Roblox Staff for Thumbnail Personalization -- Roblox DevForum](https://devforum.roblox.com/t/5-tips-from-roblox-staff-to-get-the-most-out-of-thumbnail-personalization/3471689)
- [Introducing Experience Notifications -- Roblox DevForum](https://devforum.roblox.com/t/introducing-experience-notifications/2826474)
- [Player Invite Prompts -- Roblox DevForum](https://devforum.roblox.com/t/player-invite-prompts/2170724)
- [Updates to Invites: Joining Friends Just Got Easier -- Roblox DevForum](https://devforum.roblox.com/t/updates-to-invites-joining-friends-just-got-easier/2729692)
- [Guidelines Around Users Paying for Random Virtual Items -- Roblox DevForum](https://devforum.roblox.com/t/guidelines-around-users-paying-for-random-virtual-items/307189)
- [Earn a Higher Revenue Share for Paid Access -- Roblox DevForum](https://devforum.roblox.com/t/earn-a-higher-revenue-share-for-999-paid-access-experiences/3294010)
- [Roblox Expands Advertising Platform -- Roblox Newsroom](https://about.roblox.com/newsroom/2026/01/roblox-expands-advertising-platform)
- [Launching Regional Pricing -- Roblox Newsroom](https://about.roblox.com/newsroom/2025/04/roblox-launches-regional-pricing-for-in-experience-items)
- [Roblox Moments: User-Generated Discovery -- Roblox Newsroom](https://about.roblox.com/newsroom/2025/09/roblox-moments-user-generated-discovery)
- [Understanding the Roblox Algorithm to Grow Your Game](https://kushaltimsina.com/blog/2025/01/22/understanding-the-roblox-algorithm-to-grow-your-game/)
- [How to Advertise Your Roblox Game: Complete 2025 Strategy](https://mobiledominate.com/advertising-your-roblox-game/)
- [Roblox Community Standards](https://about.roblox.com/community-standards)
- [How to Make a Daily Reward System with Streaks -- Roblox DevForum](https://devforum.roblox.com/t/how-to-make-a-daily-reward-system-with-streaks/2652356)
- [Data Solutions for Roblox Developers -- GameAnalytics](https://www.gameanalytics.com/use-cases/roblox)
- [Ethical Monetization Concerns in Children's Games -- CHI 2025](https://dl.acm.org/doi/10.1145/3706598.3713170)
- [How to Market Your Game in Roblox -- Mapshot](https://mapshot.gg/academy/how-to-market-your-game-in-roblox-strategies-for-success/)
