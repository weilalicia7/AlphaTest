# ⚙️ Abbey Road Rush - Mechanics Reference

Technical documentation of game systems and their interactions.

---

## 🏗️ System Architecture

### Overview

```
┌─────────────────────────────────────────────────────┐
│                    Game Manager                      │
│  (Orchestrates game state, matchmaking, win logic)  │
└─────────────┬───────────────────────────────────────┘
              │
         ┌────┴─────┐
         │          │
    ┌────▼────┐  ┌──▼──────┐
    │ Player 1│  │ Player 2 │
    └────┬────┘  └──┬───────┘
         │          │
    ┌────▼────┐  ┌──▼───────┐
    │Spawner 1│  │Spawner 2 │
    │Scoring 1│  │Scoring 2 │
    └─────────┘  └──────────┘
```

### Server-Side (ServerScriptService)

1. **Main.lua**: Entry point, initializes all systems
2. **GameManager.lua**: Game state, matchmaking, round control
3. **EntitySpawner.lua**: Spawns and manages entities per player
4. **ScoringSystem.lua**: Calculates points, combos, penalties

### Client-Side (StarterPlayerScripts)

1. **ClientMain.lua**: Client entry point
2. **CrossingController.lua**: UI, input handling, visual feedback

### Shared (ReplicatedStorage)

1. **Config.lua**: All game configuration and balance
2. **EntityTypes.lua**: Entity definitions, behavior, state

---

## 🎮 Game Flow

### State Machine

```
Waiting → Ready → Countdown → Playing → Finished → [Waiting]
```

#### 1. Waiting State
- **Trigger**: Game starts or round ends
- **Action**: Wait for players to join
- **Exit**: When max players (2) connected

#### 2. Ready State
- **Trigger**: Max players connected
- **Action**: Show ready screen to players
- **Exit**: All players click "Ready"

#### 3. Countdown State
- **Trigger**: All players ready
- **Action**: 3-2-1 countdown
- **Duration**: 3 seconds (configurable)
- **Exit**: Countdown reaches 0

#### 4. Playing State
- **Trigger**: Countdown complete
- **Action**:
  - Start entity spawning for each player
  - Enable light switching
  - Track scores in real-time
- **Exit**: One player reaches win condition OR player disconnects

#### 5. Finished State
- **Trigger**: Win condition met
- **Action**:
  - Stop spawning
  - Show results screen
  - Display statistics
- **Duration**: 10 seconds
- **Exit**: Auto-reset to Waiting

---

## 👥 Entity System

### Entity Lifecycle

```
Spawn → Waiting → Crossing → [Posing] → Completed
                     ↓
                   Left (timeout)
```

### Entity States

1. **Waiting**
   - In queue, waiting for light
   - Accumulates wait time
   - May become angry after 10s
   - Leaves after patience exceeded

2. **Crossing**
   - Moving across the crossing
   - Speed determined by entity type
   - Cannot be interrupted

3. **Posing** (Posers only)
   - Stopped at center of crossing
   - Duration: 2 seconds
   - Triggers camera flash effect
   - Then continues crossing

4. **Completed**
   - Successfully crossed
   - Triggers scoring
   - Removed after 1 second

5. **Left**
   - Patience exceeded while waiting
   - Triggers penalty
   - Removed immediately

### Entity Behavior Logic

```lua
function Entity:Update(deltaTime, lightState, queuePosition)
    if State == "Waiting" then
        waitTime += deltaTime

        if waitTime > patience then
            → Leave (penalty)
        end

        if CanCross(lightState, queuePosition) then
            → StartCrossing
        end

    elseif State == "Crossing" then
        position += speed * deltaTime

        if isPoser and atCenter then
            → StartPosing
        elseif reachedEnd then
            → Complete (score points)
        end

    elseif State == "Posing" then
        if poseTime >= photoDelay then
            → Resume Crossing
        end
    end
end
```

---

## 📊 Scoring Algorithm

### Point Calculation

```
Total Points = Base Points × Speed Bonus × Combo Multiplier + Penalties
```

#### Base Points (by type)
- Walker: 1 point
- Runner: 2 points
- Poser: 5 points
- Vehicle: 3 points

#### Speed Bonus (×1.5)
- Applied if entity served in < 5 seconds
- "Served" = from spawn to completion
- Accounts for wait time + cross time

#### Combo Multiplier
```lua
if combo >= 15 then → ×5
elseif combo >= 10 then → ×3
elseif combo >= 5 then → ×2
else → ×1
```

#### Penalties
- Long wait (>20s): -2 points
- Entity left: -5 points
- **Penalty also breaks combo**

### Combo System

Combos track consecutive efficient serves:

```lua
function UpdateCombo(waitTime)
    if waitTime > 10 then  -- Too long!
        combo = 0
        multiplier = 1
    else
        combo = combo + 1
        multiplier = GetMultiplier(combo)
    end
end
```

**Combo breaks when:**
- Entity waits > 10 seconds
- Entity leaves queue
- Game round ends

---

## 🎲 Spawning Algorithm

### Base Algorithm

```lua
function GetNextSpawnDelay()
    -- Base range: 1-3 seconds
    baseMin = 1
    baseMax = 3

    -- Difficulty increases every 50 entities
    difficulty = entitiesServed / 50

    adjustedMin = max(0.5, baseMin - difficulty)
    adjustedMax = max(1.0, baseMax - difficulty)

    delay = random(adjustedMin, adjustedMax)

    -- Anti-frustration: Slow down if queue too long
    if queueSize > 10 then
        delay = delay * 2  -- Double delay
    end

    return delay
end
```

### Difficulty Curve

| Entities Served | Min Interval | Max Interval | Avg Spawn Rate |
|-----------------|--------------|--------------|----------------|
| 0-49            | 1.0s         | 3.0s         | 2.0s           |
| 50-99           | 0.5s         | 2.0s         | 1.25s          |
| 100+            | 0.5s         | 1.5s         | 1.0s           |

### Entity Type Selection

**Standard Distribution:**
- 40% Walker
- 30% Runner
- 20% Poser
- 10% Vehicle

**Anti-Frustration Rules:**

1. **Vehicle Limiter**
   ```lua
   if consecutiveVehicles >= 3 then
       -- Force spawn non-vehicle
       excludeVehicles = true
   end
   ```

2. **Poser Guaranteer**
   ```lua
   if (entitiesSpawned % 20 == 19) and posersInBatch == 0 then
       -- Force spawn Poser
       return "Poser"
   end
   ```

---

## 🚦 Traffic Light System

### Light States

Only two states:
- **Green**: Pedestrians cross (Walker, Runner, Poser)
- **Red**: Vehicles cross

### Switching Logic

```lua
function CanCross(entityType, lightState)
    if entityType == "Vehicle" then
        return lightState == "Red"
    else
        return lightState == "Green"
    end
end
```

### Player Control

- **Input**: Mouse click or Spacebar
- **Cooldown**: 2 seconds between switches
- **Visual Feedback**:
  - Color change (Red ↔ Green)
  - Scale animation
  - Screen flash
  - Sound effect

### Queue Processing

Only the **first entity** in queue can cross:

```lua
function Entity:CanCross(lightState, queuePosition)
    return queuePosition == 1 and LightMatchesType(lightState)
end
```

This creates strategic depth:
- Must manage mixed queues
- Timing light switches is crucial
- Can't just spam-switch

---

## 🎨 Visual Feedback System

### Particle Effects

All defined in `Config.Particles`:

#### 1. Camera Flash (Posers)
- **Trigger**: Poser reaches center
- **Effect**: White burst
- **Duration**: 0.2s

#### 2. Speed Lines (Runners)
- **Trigger**: Runner crossing
- **Effect**: Blue horizontal lines
- **Duration**: While moving

#### 3. Confetti (Milestones)
- **Trigger**: 25, 50, 75, 100 entities
- **Effect**: Multicolor particles
- **Duration**: 2s

#### 4. Anger Steam (Impatient entities)
- **Trigger**: Wait time > 10s
- **Effect**: Red smoke from head
- **Duration**: While waiting

#### 5. Exhaust Smoke (Vehicles)
- **Trigger**: Vehicle moving
- **Effect**: Gray smoke trail
- **Duration**: While crossing

### UI Animations

#### Score Popup
```lua
-- Shows points earned
-- Floats upward
-- Fades out
Duration: 0.8s
```

#### Light Switch
```lua
-- Bounce scale: 0.8 → 1.0
-- Color transition
-- Screen flash
Duration: 0.2s
```

#### Combo Multiplier
```lua
-- Color changes with multiplier
-- x1: Orange
-- x3+: Bright red
-- Pulses on increase
```

---

## 📈 Performance Considerations

### Entity Limits

**Per Player:**
- Max active entities: Unlimited (spawning slows automatically)
- Max queue size: Soft limit at 10 (spawn rate reduces)
- Typical active: 5-15 entities

**Per Game:**
- Max total entities: ~30-60
- Cleanup: Entities removed 1s after completion/leaving

### Update Frequency

**Server (Heartbeat ~60fps):**
- Entity position updates
- State transitions
- Collision/completion checks

**Client (On-demand):**
- UI updates (only when scores change)
- Particle effects (entity-triggered)
- Input handling (event-based)

### Optimization Tips

1. **Use object pooling** for entities (future improvement)
2. **Batch remote events** instead of firing per entity
3. **Simplify models** for entities (low poly count)
4. **Limit particles** on slower devices

---

## 🔧 Configuration Deep Dive

### Key Balance Parameters

#### Game Pace
```lua
Config.Spawning.BaseMinInterval  -- Faster = harder
Config.Spawning.BaseMaxInterval
Config.Game.LightSwitchCooldown  -- Lower = more control
```

#### Difficulty
```lua
Config.EntityTypes.*.Patience    -- Lower = harder
Config.EntityTypes.*.Speed       -- Affects flow
Config.Spawning.DifficultyScale  -- Rate of ramp-up
```

#### Scoring Feel
```lua
Config.Scoring.SpeedThreshold    -- Time for bonus
Config.Scoring.ComboThresholds   -- When multipliers kick in
Config.Scoring.LongWaitThreshold -- Penalty trigger
```

### Testing Configurations

**Easy Mode** (for learning):
```lua
WinCondition = 20
LightSwitchCooldown = 1
Walker.Patience = 30
Runner.Patience = 20
```

**Hard Mode** (expert players):
```lua
BaseMinInterval = 0.3
BaseMaxInterval = 1.5
Vehicle.Patience = 3
ComboResetWaitTime = 5
```

---

## 🐛 Debug Features

Enable in `Config.Debug.Enabled = true`:

### Debug Logging

```lua
ShowSpawnTimes = true      -- Print spawn intervals
ShowEntityPaths = true     -- Visual path lines
ShowScoringDetails = true  -- Print all score calculations
```

### Fast Mode

```lua
FastMode = true
-- Effects:
-- - Win condition reduced to 20
-- - Spawn rates 2x faster
-- - Cooldowns halved
```

---

## 🚀 Future Expansion Hooks

### Adding New Entity Types

1. Add to `Config.EntityTypes`
2. Define spawn weight, speed, patience, points
3. Optionally add special behaviors in `EntityTypes:Update()`

Example:
```lua
Config.EntityTypes.Cyclist = {
    Name = "Cyclist",
    SpawnWeight = 15,
    Speed = 10,
    Patience = 10,
    Points = 4,
    Color = Color3.fromRGB(0, 255, 0),
    SpecialBehavior = "CanCrossOnEither",  -- Works with both lights!
}
```

### Adding Upgrades

Create new `UpgradeSystem.lua`:
```lua
Upgrades = {
    FasterSwitch = {
        Cost = 100,
        Effect = function()
            Config.Game.LightSwitchCooldown = 1
        end
    },
    PatientPedestrians = {
        Cost = 200,
        Effect = function()
            for type in Config.EntityTypes do
                type.Patience = type.Patience * 1.5
            end
        end
    }
}
```

### Adding Power-Ups

Temporary buffs during gameplay:
```lua
PowerUps = {
    DoublePoints = {
        Duration = 10,
        Effect = "Multiply all points by 2"
    },
    SlowTime = {
        Duration = 5,
        Effect = "Reduce entity speeds by 50%"
    }
}
```

---

## 📊 Analytics Hooks

Track for balance tuning:

```lua
Analytics = {
    -- Per game
    AverageGameDuration,
    WinMargin,  -- Entity difference

    -- Per player
    AverageWaitTime,
    BestCombo,
    EntityBreakdown,  -- % of each type
    LightSwitchCount,

    -- System
    SpawnRateByTime,
    QueueSizeDistribution,
}
```

---

**This mechanics guide is your reference for understanding and modifying the game systems. Happy coding! 🎮**
