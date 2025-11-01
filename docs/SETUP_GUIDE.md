# 🚀 Abbey Road Rush - Setup Guide

Welcome! This guide will help you get your game up and running in Roblox Studio.

## 📋 Prerequisites

- Roblox Studio installed ([Download here](https://www.roblox.com/create))
- A Roblox account
- Basic familiarity with Roblox Studio (helpful but not required!)

---

## 🎯 Quick Start (5 Minutes)

### Step 1: Open Roblox Studio

1. Launch Roblox Studio
2. Create a new **Baseplate** project
3. Save your place as "Abbey Road Rush"

### Step 2: Import the Game Scripts

You have all the scripts in the `src/` folder. Here's how to organize them in Roblox Studio:

#### A. ServerScriptService Scripts

In **Explorer**, navigate to `ServerScriptService` and create these scripts:

1. **Main** (Script)
   - Copy contents from `src/ServerScriptService/Main.lua`

2. **GameManager** (ModuleScript)
   - Copy contents from `src/ServerScriptService/GameManager.lua`

3. **EntitySpawner** (ModuleScript)
   - Copy contents from `src/ServerScriptService/EntitySpawner.lua`

4. **ScoringSystem** (ModuleScript)
   - Copy contents from `src/ServerScriptService/ScoringSystem.lua`

#### B. ReplicatedStorage Scripts

In **Explorer**, navigate to `ReplicatedStorage` and create:

1. **Config** (ModuleScript)
   - Copy contents from `src/ReplicatedStorage/Config.lua`

2. **EntityTypes** (ModuleScript)
   - Copy contents from `src/ReplicatedStorage/EntityTypes.lua`

#### C. StarterPlayer Scripts

In **Explorer**, navigate to `StarterPlayer > StarterPlayerScripts` and create:

1. **CrossingController** (ModuleScript)
   - Copy contents from `src/StarterPlayer/StarterPlayerScripts/CrossingController.lua`

2. **ClientMain** (LocalScript)
   - Copy contents from `src/StarterPlayer/StarterPlayerScripts/ClientMain.lua`

### Step 3: Create the Game World (Basic Version)

For MVP testing, you don't need a fancy world yet! But here's a simple setup:

1. **Create the Crossing Areas:**
   - Insert two **Parts** (blocks) for the two crossing lanes
   - Size them approximately: `30, 1, 20` (Length, Height, Width)
   - Position them side-by-side with space between
   - Color one green, one blue (to distinguish players)
   - Set both to **Anchored = true**

2. **Set Spawn Locations:**
   - Insert **SpawnLocation** objects
   - Place them near each crossing area
   - This ensures players spawn in the right spots

### Step 4: Test the Game!

1. Click **Play** (or press F5)
2. To test multiplayer:
   - Click the dropdown next to Play
   - Select **2 Players**
   - This opens two game windows

3. Both "players" should:
   - See the welcome screen
   - Click "I'm Ready!"
   - See the countdown
   - Start playing!

---

## 🎮 How to Play (For Testing)

### Controls
- **Click** the traffic light indicator OR press **SPACE** to toggle
- **Green Light** = Pedestrians cross (Walkers, Runners, Posers)
- **Red Light** = Vehicles cross

### Goal
- Serve 100 entities before your opponent
- Manage the queue to minimize wait times
- Build combos for bonus points!

### Tips
- Watch the queue size
- Don't let entities wait too long (they'll leave!)
- Posers are worth more points but take longer
- Vehicles are fast but impatient

---

## 🐛 Troubleshooting

### "Script timeout: exhausted allowed execution time"
- This might happen if the game loop is running too fast
- In `Config.lua`, set `Debug.FastMode = false`

### "Attempt to index nil with 'WaitForChild'"
- Make sure all ModuleScripts are in the correct locations
- Check that names match exactly (case-sensitive!)

### Entities not spawning
- Check the **Output** window for errors
- Make sure `Main.lua` is running (check for initialization message)
- Verify that the game state reached "Playing"

### Light won't switch
- Check if cooldown is active (2 second minimum)
- Verify the client is connected to the server
- Look for errors in Output

### No UI showing
- Make sure `ClientMain.lua` is a **LocalScript**
- Check that it's in `StarterPlayer > StarterPlayerScripts`
- Verify `CrossingController` is a **ModuleScript** in the same location

---

## ⚙️ Configuration

All game settings are in `Config.lua`. Here are some you might want to tweak:

### For Faster Testing
```lua
Config.Game = {
    WinCondition = 20,  -- Change from 100 to 20
    LightSwitchCooldown = 1,  -- Change from 2 to 1
    CountdownDuration = 1,  -- Change from 3 to 1
}

Config.Debug = {
    Enabled = true,  -- Enable debug mode
    FastMode = true,  -- Speed up game
}
```

### For Harder Gameplay
```lua
Config.Spawning = {
    BaseMinInterval = 0.5,  -- Faster spawning
    BaseMaxInterval = 2,
}

Config.EntityTypes.Runner.Patience = 5,  -- Less patient
```

### For More Visual Effects
```lua
Config.Particles.Confetti.Rate = 200,  -- More confetti!
```

---

## 🎨 Next Steps: Making It Look Amazing

Once the core gameplay is working, here are improvements to add:

### 1. Better 3D Models
- Replace the placeholder Parts with actual 3D models
- Use Roblox's free models or create your own
- Add walking animations for entities

### 2. Abbey Road Theme
- Create a crossing that looks like the famous zebra crossing
- Add Beatles-themed decorations
- Background music (Beatles-inspired, copyright-free)

### 3. Enhanced Particles
- Import or create custom particle effects
- Add trail effects for moving entities
- Improve the confetti celebration

### 4. Better UI
- Design custom UI graphics
- Add smooth animations
- Create a proper results screen with stats

### 5. Sound Effects
- Add crossing sounds
- Light switch "click" sound
- Entity reactions (honking, cheering)
- Background music

---

## 📊 Performance Tips

### If the game is laggy:

1. **Reduce particle effects:**
   ```lua
   Config.Particles.*.Rate = 20  -- Lower rate
   ```

2. **Limit active entities:**
   ```lua
   Config.Spawning.QueueReductionThreshold = 5
   ```

3. **Simplify models:**
   - Use fewer parts per entity
   - Reduce CanCollide on non-essential parts

---

## 🚀 Publishing Your Game

When you're ready to share:

1. **File > Publish to Roblox**
2. Fill in game details:
   - Name: "Abbey Road Rush"
   - Description: Your game concept
   - Genre: "Tycoon" or "Simulation"
3. Set to **Public** or **Friends Only** for testing
4. Click **Create**!

### Before Publishing Checklist:
- [ ] Disable debug mode in Config
- [ ] Remove auto-ready feature
- [ ] Test with real players
- [ ] Add game icon and thumbnails
- [ ] Write clear game description

---

## 💡 Ideas for Expansion

After your MVP is working, consider:

### New Features
- **Upgrades System**: Spend points on crossing improvements
- **Power-ups**: Temporary boosts
- **Daily Challenges**: Special objectives
- **Leaderboards**: Global rankings
- **Cosmetics Shop**: Custom skins and effects

### New Game Modes
- **Time Trial**: Serve entities as fast as possible
- **Endless Mode**: Survive as long as you can
- **Co-op Mode**: Work together
- **Tournament Mode**: Bracket-style competition

### Educational Mode
- Teach queueing theory concepts
- Unlock levels by learning
- Apply real simulation principles

---

## 📚 Resources

- [Roblox Developer Hub](https://developer.roblox.com/)
- [Lua Learning](https://www.lua.org/pil/contents.html)
- [Roblox Creator Community](https://devforum.roblox.com/)

---

## 🤝 Need Help?

- Check the **docs/** folder for detailed documentation
- Review `GAME_DESIGN.md` for mechanics details
- Look at code comments for explanations

---

**Good luck with your game! Have fun and remember: focus on making it FUN first! 🎮✨**
