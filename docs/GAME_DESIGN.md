# 🎮 Abbey Road Rush - Game Design Document

## 🎯 Core Gameplay Loop (MVP Version 2)

### The 1-Minute Loop
1. **Entities spawn** at random intervals at crossing entrance
2. **Player decides** when to switch traffic light (Green = Pedestrians, Red = Vehicles)
3. **Entities cross** based on their type and behavior
4. **Feedback displays**: Score updates, particle effects, combo multipliers
5. **First to 100 entities** served wins the duel!

### Win Condition
- Serve 100 entities before your opponent
- Efficiency bonus for low average wait times

---

## 👥 Entity Types

### 1. 🚶 Walker (Common - 40%)
- **Speed**: 4 studs/second
- **Patience**: Medium (will wait 15 seconds)
- **Service Time**: ~3 seconds to cross
- **Points**: 1
- **Behavior**: Walks straight across when light is green

### 2. 🏃 Runner (Common - 30%)
- **Speed**: 8 studs/second
- **Patience**: Low (will wait 8 seconds)
- **Service Time**: ~1.5 seconds to cross
- **Points**: 2
- **Behavior**: Sprints across, may risk crossing on red
- **Visual**: Speed lines particle effect

### 3. 📸 Poser (Rare - 20%)
- **Speed**: 2 studs/second
- **Patience**: High (will wait 30 seconds)
- **Service Time**: ~6 seconds (stops in middle!)
- **Points**: 5
- **Behavior**: Walks to center, poses for photo, then continues
- **Visual**: Camera flash particle effect, heart emojis

### 4. 🚗 Vehicle (Common - 10%)
- **Speed**: 12 studs/second
- **Patience**: Very Low (will wait 5 seconds)
- **Service Time**: ~1 second to cross
- **Points**: 3
- **Behavior**: Honks when waiting, zooms across on green
- **Visual**: Exhaust particles, wobble animation

---

## 🎨 Visual Feedback System

### Particle Effects
```lua
ParticleTypes = {
    CameraFlash = {
        trigger = "Poser crosses middle",
        color = Color3.new(1, 1, 1),
        lifetime = 0.2,
        rate = 50
    },
    SpeedLines = {
        trigger = "Runner is moving",
        color = Color3.new(0.5, 0.8, 1),
        velocity = Vector3.new(-20, 0, 0)
    },
    Confetti = {
        trigger = "Milestone reached (25, 50, 75, 100)",
        colors = {"Rainbow"},
        lifetime = 2,
        rate = 100
    },
    AngerSteam = {
        trigger = "Entity waiting too long",
        color = Color3.new(1, 0.2, 0.2),
        rate = 20
    },
    ExhaustSmoke = {
        trigger = "Vehicle moving",
        color = Color3.new(0.3, 0.3, 0.3),
        rate = 30
    }
}
```

### Entity Animations
- **Happy**: Bounce when crossing quickly
- **Angry**: Stomp feet, shake head when waiting >10 seconds
- **Poser**: Strike pose, camera flash, peace sign
- **Vehicle**: Bounce/wobble, headlights flash when honking

---

## 📊 Scoring System

### Base Points
- Walker: 1 point
- Runner: 2 points
- Poser: 5 points
- Vehicle: 3 points

### Multipliers
- **Speed Bonus**: Served in <5 seconds = 1.5x
- **Combo System**:
  - 5 entities in a row without wait >10s = 2x
  - 10 entities = 3x
  - 15+ entities = 5x
  - Resets on long wait

### Penalties
- Entity waits >20 seconds: -2 points
- Entity leaves queue (timeout): -5 points

---

## 🎮 Controls

### Simple Input
- **Mouse Click** or **Spacebar**: Toggle traffic light
- **Visual Indicator**: Light color (Green/Red) and countdown timer
- **Cooldown**: 2 second minimum between switches (prevent spam)

---

## 🏆 UI Elements

### Player HUD (Top of screen)
```
┌─────────────────────────────────────────┐
│ 🎯 Entities Served: 47/100              │
│ ⏱️  Time: 2:34                          │
│ 🔥 Combo: x3                            │
│ ⭐ Score: 234                           │
└─────────────────────────────────────────┘
```

### Crossing Display (Main view)
- Real-time queue visualization
- Entity count in queue
- Average wait time (turns red when >10s)
- Traffic light state (BIG visual indicator)

### Opponent Display (Split screen)
```
You: 47/100        vs        Opponent: 52/100
Score: 234                   Score: 267
```

---

## 🌈 "WOW" Moments

### Must-Have Juicy Feedback
1. **Light Switch**: Satisfying click sound + screen flash
2. **Entity Crosses**: Trail effect + small score popup
3. **Combo Milestone**: Screen shake + fanfare sound
4. **Poser Photo**: Time slows slightly, camera flash fills screen
5. **Race to Finish**: Dramatic music intensifies at 90+ entities
6. **Victory**: Confetti explosion, replay of final moment

---

## 🎲 Spawning Algorithm (Randomness with Control)

### Spawn Rate
```lua
-- Base spawn rate: 1-3 seconds between entities
-- Increases difficulty over time:
spawnInterval = math.random(1, 3) - (entitiesServed / 50)
-- At 50 entities: 0-2 seconds
-- At 100 entities: -1 to 1 seconds (capped at 0.5 minimum)
```

### Entity Distribution
- Roll 1-100:
  - 1-40: Walker
  - 41-70: Runner
  - 71-90: Poser
  - 91-100: Vehicle

### Smart Spawning (Anti-Frustration)
- Never spawn >3 vehicles in a row
- Always spawn at least 1 Poser per 20 entities
- If queue >10 entities, reduce spawn rate by 50%

---

## 🏗️ Technical Architecture

### Game States
1. **Waiting**: Lobby, matchmaking
2. **Ready**: 3-2-1 countdown
3. **Playing**: Active gameplay
4. **Finished**: One player reaches 100
5. **Results**: Show stats, replay, rematch option

### Key Systems
- **GameManager**: Orchestrates game state, matchmaking
- **EntitySpawner**: Generates entities based on algorithm
- **CrossingController**: Handles player input, light switching
- **ScoringSystem**: Tracks points, combos, penalties
- **VisualFeedback**: Manages particles, animations, UI updates

---

## 🎯 Balance Goals

### Target Metrics (Playtesting)
- Average game duration: 3-5 minutes
- Average entities served per minute: 20-30
- Combo achievement rate: 60% of players hit x3 or higher
- Close games: 70% of duels decided by <10 entities difference

### Difficulty Curve
- First 25 entities: Easy (learn mechanics)
- 25-50: Medium (spawn rate increases)
- 50-75: Hard (faster spawns, more vehicles)
- 75-100: Intense (chaos mode, test mastery)

---

## 🚀 Future Expansions (Post-MVP)

### Upgrades
- Faster light switching
- Patience boosters (entities wait longer)
- "Express lane" for Runners
- "Photo booth" zone for Posers (bonus points)

### Power-Ups (Temporary buffs)
- 2x Points (10 seconds)
- Slow Time (5 seconds)
- Auto-Switch (AI helps for 15 seconds)
- Golden Entity (worth 20 points)

### Cosmetics
- Different crossing themes (Tokyo, London, NYC)
- Custom entity skins
- Victory animations
- Trail effects

---

**Next Step**: Implement core mechanics in Lua and test the fun factor! 🎮
