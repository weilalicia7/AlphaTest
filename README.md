# 🎮 Abbey Road Rush

**A competitive traffic management tycoon game for Roblox**

## 🎯 Core Concept

Manage the world's most famous pedestrian crossing! Balance efficiency with chaos as different entity types (Walkers, Runners, Posers, Vehicles) compete for crossing time. Race against opponents to serve 100 entities the fastest!

## 🌟 What Makes It Fun

- **Competitive Multiplayer**: Side-by-side duels with real-time competition
- **Visual Chaos**: Particle effects, animations, and reactive feedback everywhere
- **Strategic Depth**: Learn real queueing theory while playing
- **Progression System**: Unlock upgrades, cosmetics, and advanced mechanics
- **Abbey Road Theme**: Iconic Beatles aesthetic with instant recognition

## 🚀 MVP Version 2: "2-Player Duel"

**Current Focus**: Get the competitive core loop working!

### Core Features
- ✅ 2 identical crossings side-by-side
- ✅ Race to serve 100 entities fastest
- ✅ Simple real-time leaderboard
- ✅ Basic entity types (Walkers, Runners, Posers, Vehicles)
- ✅ Timer and scoring system

### Coming Later
- Upgrades and progression
- Advanced analytics
- Global leaderboards
- Replay system
- Educational mode

## 📁 Project Structure

```
AlphaTest/
├── README.md
├── docs/
│   ├── GAME_DESIGN.md
│   └── MECHANICS.md
├── src/
│   ├── ServerScriptService/
│   │   ├── GameManager.lua
│   │   ├── EntitySpawner.lua
│   │   └── ScoringSystem.lua
│   ├── ReplicatedStorage/
│   │   ├── Config.lua
│   │   └── EntityTypes.lua
│   └── StarterPlayer/
│       └── StarterPlayerScripts/
│           └── CrossingController.lua
└── assets/
    └── (visual effects, sounds, etc.)
```

## 🎓 Based On Real Research

This game applies concepts from:
- Kingman's VUT equation
- Queueing theory (M/M/1, M/G/1)
- Distribution fitting (Lognormal vs Exponential)
- Coefficient of Variation analysis

## 🎨 Visual Style

- **Theme**: Abbey Road / Beatles-inspired
- **Colors**: Vibrant, high-contrast
- **Effects**: Particle systems, smooth animations
- **Feedback**: Instant visual/audio response to actions

## 📊 Success Metrics

- Time to serve 100 entities
- Average wait time per entity
- "Happiness" rating (based on queue time)
- Combo multipliers for efficiency
- Win/loss ratio in duels

---

**Built with ❤️ for fun-first gameplay and educational value**
