-- 🎮 Main Game Initialization
-- Starts and manages the entire Abbey Road Rush game

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Wait for all modules to load
local GameManager = require(ServerScriptService:WaitForChild("GameManager"))
local EntitySpawner = require(ServerScriptService:WaitForChild("EntitySpawner"))
local ScoringSystem = require(ServerScriptService:WaitForChild("ScoringSystem"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))

print("🎮 Abbey Road Rush - Initializing...")

-- 🏗️ Create game instance
local gameManager = GameManager.new()

-- Store spawners and scoring for each player
local playerSpawners = {}
local playerScoringSystems = {}

-- 🎬 Setup game loop
local function SetupGameLoop()
	local RunService = game:GetService("RunService")
	local lastUpdateTime = tick()

	-- Main game loop (runs every frame)
	RunService.Heartbeat:Connect(function()
		local currentTime = tick()
		local deltaTime = currentTime - lastUpdateTime
		lastUpdateTime = currentTime

		-- Only update during active gameplay
		if gameManager.State ~= "Playing" then
			return
		end

		-- Update each player's entities
		for playerId, spawner in pairs(playerSpawners) do
			-- Get the player's crossing light state
			local lightState = spawner.CurrentLightState or "Red"

			-- Update entities
			spawner:Update(deltaTime, lightState)

			-- Check win condition
			local playerData = gameManager:GetPlayerDataById(playerId)
			if playerData then
				gameManager:CheckWinCondition(playerData, spawner.EntitiesServed)
			end
		end
	end)
end

-- 👤 Setup player spawner and scoring when game starts
local function SetupPlayerSystems(playerData)
	local playerId = playerData.PlayerId
	local laneId = playerData.LaneId

	-- Create scoring system first
	local scoring = ScoringSystem.new(playerId, gameManager)
	playerScoringSystems[playerId] = scoring

	-- Create spawner with reference to scoring
	local spawner = EntitySpawner.new(playerId, laneId, gameManager)
	spawner.ScoringSystem = scoring  -- Link scoring to spawner
	playerSpawners[playerId] = spawner

	print(string.format("✅ Player systems created for Player %d (Lane %d)", playerId, laneId))

	return spawner, scoring
end

-- 🚀 Start game systems when game begins
local function OnGameStart()
	print("🚀 Game started! Setting up player systems...")

	-- Setup systems for each player
	for _, playerData in ipairs(gameManager.Players) do
		local spawner, scoring = SetupPlayerSystems(playerData)

		-- Start spawning
		spawner:Start()
	end
end

-- 🛑 Cleanup when game ends
local function OnGameEnd()
	print("🛑 Game ended! Cleaning up...")

	-- Stop all spawners
	for playerId, spawner in pairs(playerSpawners) do
		spawner:Stop()
		spawner:Destroy()
	end

	-- Clear systems
	playerSpawners = {}
	playerScoringSystems = {}
end

-- 📡 Hook into game manager state changes
local originalStartGame = gameManager.StartGame
function gameManager:StartGame()
	originalStartGame(self)
	OnGameStart()
end

local originalEndGame = gameManager.EndGame
function gameManager:EndGame(...)
	OnGameEnd()
	originalEndGame(self, ...)
end

-- 🚦 Handle light toggle from clients
local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
remoteEvents.ToggleLight.OnServerEvent:Connect(function(player)
	local playerId = player.UserId
	local spawner = playerSpawners[playerId]

	if spawner then
		-- Toggle light state
		if spawner.CurrentLightState == "Green" then
			spawner.CurrentLightState = "Red"
		else
			spawner.CurrentLightState = "Green"
		end

		if Config.Debug.Enabled then
			print(string.format("Player %d toggled light to %s",
				playerId, spawner.CurrentLightState))
		end
	end
end)

-- 🔧 Helper function for game manager
function gameManager:GetPlayerDataById(playerId)
	for _, playerData in ipairs(self.Players) do
		if playerData.PlayerId == playerId then
			return playerData
		end
	end
	return nil
end

-- 🏁 Setup game loop
SetupGameLoop()

print("✅ Abbey Road Rush initialized successfully!")
print("📊 Waiting for players to join...")
print("🎯 Win condition: " .. Config.Game.WinCondition .. " entities")
print("👥 Max players: " .. Config.Game.MaxPlayers)

-- 🐛 Debug commands (if enabled)
if Config.Debug.Enabled then
	print("🐛 Debug mode enabled")

	-- Example: Force start game (for testing)
	-- game:StartCountdown()
end
