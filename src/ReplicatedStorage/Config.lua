-- ⚙️ Abbey Road Rush - Configuration
-- Central configuration for all game parameters

local Config = {}

-- 🎮 Game Settings
Config.Game = {
	WinCondition = 100,  -- Entities to serve to win
	MaxPlayers = 2,      -- MVP: 2-player duel
	RoundDuration = 600, -- Max 10 minutes per round
	LightSwitchCooldown = 2, -- Seconds between light switches
	CountdownDuration = 3,   -- 3-2-1 countdown before start
}

-- 👥 Entity Type Definitions
Config.EntityTypes = {
	Walker = {
		Name = "Walker",
		Icon = "🚶",
		SpawnWeight = 40, -- 40% spawn chance
		Speed = 4,        -- Studs per second
		Patience = 15,    -- Seconds before leaving
		CrossTime = 3,    -- Approximate time to cross
		Points = 1,
		Color = Color3.fromRGB(100, 150, 255),
		Description = "Basic pedestrian who walks steadily",
	},

	Runner = {
		Name = "Runner",
		Icon = "🏃",
		SpawnWeight = 30, -- 30% spawn chance
		Speed = 8,
		Patience = 8,
		CrossTime = 1.5,
		Points = 2,
		Color = Color3.fromRGB(255, 200, 50),
		Description = "Impatient speedster who rushes across",
		HasSpeedLines = true,
	},

	Poser = {
		Name = "Poser",
		Icon = "📸",
		SpawnWeight = 20, -- 20% spawn chance
		Speed = 2,
		Patience = 30,
		CrossTime = 6,
		Points = 5,
		Color = Color3.fromRGB(255, 100, 200),
		Description = "Tourist who stops for photos in the middle!",
		PhotoDelay = 2, -- Stops for 2 seconds at center
		HasCameraFlash = true,
	},

	Vehicle = {
		Name = "Vehicle",
		Icon = "🚗",
		SpawnWeight = 10, -- 10% spawn chance
		Speed = 12,
		Patience = 5,
		CrossTime = 1,
		Points = 3,
		Color = Color3.fromRGB(200, 50, 50),
		Description = "Honking car that needs the red light",
		CanHonk = true,
		HasExhaust = true,
	},
}

-- 📊 Scoring System
Config.Scoring = {
	-- Multipliers
	SpeedBonus = 1.5,      -- If served in <5 seconds
	SpeedThreshold = 5,    -- Seconds

	-- Combo System
	ComboThresholds = {
		{entities = 5, multiplier = 2},
		{entities = 10, multiplier = 3},
		{entities = 15, multiplier = 5},
	},
	ComboResetWaitTime = 10, -- Seconds of wait to reset combo

	-- Penalties
	LongWaitPenalty = -2,    -- Points lost if wait >20s
	LongWaitThreshold = 20,  -- Seconds
	EntityLeftPenalty = -5,  -- Points lost if entity leaves

	-- Milestones (for celebrations)
	Milestones = {25, 50, 75, 100},
}

-- 🎲 Spawning Algorithm
Config.Spawning = {
	BaseMinInterval = 1,    -- Minimum seconds between spawns
	BaseMaxInterval = 3,    -- Maximum seconds between spawns
	DifficultyScale = 50,   -- Entities served per difficulty tier
	MinInterval = 0.5,      -- Absolute minimum spawn interval

	-- Anti-frustration rules
	MaxConsecutiveVehicles = 3,
	MinPosersPerBatch = 1,  -- At least 1 Poser per 20 entities
	QueueReductionThreshold = 10, -- If queue > this, slow spawns
	QueueReductionFactor = 0.5,   -- Multiply spawn rate by this
}

-- 🎨 Visual Effects
Config.Particles = {
	CameraFlash = {
		Color = Color3.new(1, 1, 1),
		Lifetime = 0.2,
		Rate = 50,
		Size = NumberSequence.new(2),
	},

	SpeedLines = {
		Color = Color3.fromRGB(100, 200, 255),
		Lifetime = 0.3,
		Rate = 40,
		Velocity = Vector3.new(-20, 0, 0),
	},

	Confetti = {
		Colors = {
			Color3.fromRGB(255, 100, 100),
			Color3.fromRGB(100, 255, 100),
			Color3.fromRGB(100, 100, 255),
			Color3.fromRGB(255, 255, 100),
		},
		Lifetime = 2,
		Rate = 100,
		Duration = 1,
	},

	AngerSteam = {
		Color = Color3.fromRGB(255, 50, 50),
		Lifetime = 1,
		Rate = 20,
		Size = NumberSequence.new(0.5),
	},

	ExhaustSmoke = {
		Color = Color3.fromRGB(80, 80, 80),
		Lifetime = 0.8,
		Rate = 30,
		Size = NumberSequence.new(1),
	},
}

-- 🏗️ World Layout
Config.Layout = {
	CrossingWidth = 20,     -- Studs wide
	CrossingLength = 30,    -- Studs long
	LaneSpacing = 50,       -- Distance between Player 1 and Player 2 lanes
	QueueSpawnPoint = Vector3.new(-15, 0, 0),
	CrossingEndPoint = Vector3.new(15, 0, 0),
}

-- 🔊 Audio Settings
Config.Audio = {
	-- Sound IDs (replace with actual Roblox asset IDs)
	LightSwitch = "rbxassetid://123456789",
	EntityCross = "rbxassetid://123456790",
	ComboMilestone = "rbxassetid://123456791",
	CameraFlash = "rbxassetid://123456792",
	CarHonk = "rbxassetid://123456793",
	Victory = "rbxassetid://123456794",
	Defeat = "rbxassetid://123456795",

	-- Volume settings
	MasterVolume = 0.7,
	MusicVolume = 0.5,
	SFXVolume = 0.8,
}

-- 🎯 Balance Targets (for analytics)
Config.Balance = {
	TargetGameDuration = {180, 300}, -- 3-5 minutes
	TargetEntitiesPerMinute = {20, 30},
	TargetComboRate = 0.6, -- 60% of players hit x3 combo
	TargetCloseGameRate = 0.7, -- 70% within 10 entities
}

-- 🚀 Debug Settings
Config.Debug = {
	Enabled = false,
	ShowSpawnTimes = false,
	ShowEntityPaths = false,
	ShowScoringDetails = false,
	FastMode = false, -- Speed up game for testing
}

return Config
