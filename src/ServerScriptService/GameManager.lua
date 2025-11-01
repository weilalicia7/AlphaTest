-- 🎮 Game Manager
-- Orchestrates game flow, matchmaking, and state management

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local GameManager = {}
GameManager.__index = GameManager

-- 🏗️ Initialize Game Manager
function GameManager.new()
	local self = setmetatable({}, GameManager)

	self.State = "Waiting" -- Waiting, Ready, Playing, Finished
	self.Players = {}
	self.StartTime = nil
	self.Winner = nil

	-- Create remote events for client communication
	self.RemoteEvents = self:CreateRemoteEvents()

	-- Listen for player joins
	Players.PlayerAdded:Connect(function(player)
		self:OnPlayerJoin(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		self:OnPlayerLeave(player)
	end)

	return self
end

-- 📡 Create remote events for client-server communication
function GameManager:CreateRemoteEvents()
	local remoteFolder = Instance.new("Folder")
	remoteFolder.Name = "RemoteEvents"
	remoteFolder.Parent = ReplicatedStorage

	local events = {
		-- Client to Server
		ToggleLight = Instance.new("RemoteEvent"),
		PlayerReady = Instance.new("RemoteEvent"),

		-- Server to Client
		GameStateChanged = Instance.new("RemoteEvent"),
		EntitySpawned = Instance.new("RemoteEvent"),
		ScoreUpdated = Instance.new("RemoteEvent"),
		GameEnded = Instance.new("RemoteEvent"),
	}

	for name, event in pairs(events) do
		event.Name = name
		event.Parent = remoteFolder
	end

	-- Bind client requests
	events.ToggleLight.OnServerEvent:Connect(function(player)
		self:OnLightToggle(player)
	end)

	events.PlayerReady.OnServerEvent:Connect(function(player)
		self:OnPlayerReady(player)
	end)

	return events
end

-- 👤 Handle player joining
function GameManager:OnPlayerJoin(player)
	print(string.format("Player %s joined", player.Name))

	-- Check if game is full
	if #self.Players >= Config.Game.MaxPlayers then
		player:Kick("Game is full. Please try again later.")
		return
	end

	-- Create player data
	local playerData = {
		Player = player,
		PlayerId = player.UserId,
		IsReady = false,
		LaneId = #self.Players + 1, -- Assign lane 1 or 2
	}

	table.insert(self.Players, playerData)

	-- If we have 2 players, prepare to start
	if #self.Players == Config.Game.MaxPlayers then
		self:PrepareGame()
	end
end

-- 👋 Handle player leaving
function GameManager:OnPlayerLeave(player)
	print(string.format("Player %s left", player.Name))

	-- Remove from players list
	for i, playerData in ipairs(self.Players) do
		if playerData.Player == player then
			table.remove(self.Players, i)
			break
		end
	end

	-- If game is in progress, end it
	if self.State == "Playing" then
		self:EndGame(nil, "Player left")
	end
end

-- ✅ Player ready up
function GameManager:OnPlayerReady(player)
	for _, playerData in ipairs(self.Players) do
		if playerData.Player == player then
			playerData.IsReady = true
			print(string.format("Player %s is ready", player.Name))
			break
		end
	end

	-- Check if all players ready
	if self:AllPlayersReady() then
		self:StartCountdown()
	end
end

-- 🔍 Check if all players are ready
function GameManager:AllPlayersReady()
	if #self.Players < Config.Game.MaxPlayers then
		return false
	end

	for _, playerData in ipairs(self.Players) do
		if not playerData.IsReady then
			return false
		end
	end

	return true
end

-- 🎬 Prepare game (waiting for ready)
function GameManager:PrepareGame()
	self.State = "Ready"
	self:BroadcastStateChange("Ready")

	print("All players connected. Waiting for ready...")
end

-- ⏱️ Start countdown before game
function GameManager:StartCountdown()
	print("Starting countdown...")
	self:BroadcastStateChange("Countdown")

	-- 3... 2... 1... GO!
	for i = Config.Game.CountdownDuration, 1, -1 do
		self:BroadcastMessage(tostring(i))
		task.wait(1)
	end

	self:BroadcastMessage("GO!")
	self:StartGame()
end

-- 🚀 Start the actual game
function GameManager:StartGame()
	print("Game started!")

	self.State = "Playing"
	self.StartTime = tick()
	self:BroadcastStateChange("Playing")

	-- Initialize each player's crossing system
	-- This will be handled by EntitySpawner and CrossingController
end

-- 🏆 End game
function GameManager:EndGame(winner, reason)
	print(string.format("Game ended. Winner: %s. Reason: %s",
		winner and winner.Name or "None", reason or "Completed"))

	self.State = "Finished"
	self.Winner = winner

	-- Broadcast results
	self.RemoteEvents.GameEnded:FireAllClients({
		Winner = winner,
		Reason = reason,
		Duration = tick() - self.StartTime,
	})

	-- Wait before resetting
	task.wait(10)
	self:ResetGame()
end

-- 🔄 Reset game for new round
function GameManager:ResetGame()
	print("Resetting game...")

	self.State = "Waiting"
	self.StartTime = nil
	self.Winner = nil

	-- Reset player ready states
	for _, playerData in ipairs(self.Players) do
		playerData.IsReady = false
	end

	self:BroadcastStateChange("Waiting")

	-- If we still have enough players, prepare again
	if #self.Players == Config.Game.MaxPlayers then
		self:PrepareGame()
	end
end

-- 🚦 Handle light toggle request
function GameManager:OnLightToggle(player)
	-- This will be forwarded to the player's CrossingController
	-- Each player manages their own light
	-- The GameManager just validates the request

	if self.State ~= "Playing" then
		return -- Can't toggle light if not playing
	end

	-- Find player data
	for _, playerData in ipairs(self.Players) do
		if playerData.Player == player then
			-- Broadcast light toggle to that player's crossing
			self.RemoteEvents.GameStateChanged:FireClient(player, {
				Action = "LightToggled",
				LaneId = playerData.LaneId,
			})
			break
		end
	end
end

-- 📊 Check win condition
function GameManager:CheckWinCondition(playerData, entitiesServed)
	if entitiesServed >= Config.Game.WinCondition then
		self:EndGame(playerData.Player, "Reached " .. Config.Game.WinCondition .. " entities")
	end
end

-- 📡 Broadcast state change to all clients
function GameManager:BroadcastStateChange(newState)
	self.RemoteEvents.GameStateChanged:FireAllClients({
		State = newState,
		Players = self:GetPlayerList(),
	})
end

-- 💬 Broadcast message to all clients
function GameManager:BroadcastMessage(message)
	self.RemoteEvents.GameStateChanged:FireAllClients({
		Message = message,
	})
end

-- 📋 Get player list for UI
function GameManager:GetPlayerList()
	local playerList = {}
	for _, playerData in ipairs(self.Players) do
		table.insert(playerList, {
			Name = playerData.Player.Name,
			LaneId = playerData.LaneId,
			IsReady = playerData.IsReady,
		})
	end
	return playerList
end

-- ⏱️ Get game time elapsed
function GameManager:GetElapsedTime()
	if self.StartTime then
		return tick() - self.StartTime
	end
	return 0
end

-- 🎮 Get game state
function GameManager:GetState()
	return {
		State = self.State,
		PlayerCount = #self.Players,
		ElapsedTime = self:GetElapsedTime(),
		Winner = self.Winner,
	}
end

return GameManager
