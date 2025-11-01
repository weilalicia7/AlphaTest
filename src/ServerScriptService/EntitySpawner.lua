-- 🎲 Entity Spawner
-- Handles entity generation and queue management for each player

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local EntityTypes = require(ReplicatedStorage:WaitForChild("EntityTypes"))

local EntitySpawner = {}
EntitySpawner.__index = EntitySpawner

-- 🏗️ Create new spawner for a player
function EntitySpawner.new(playerId, laneId, gameManager)
	local self = setmetatable({}, EntitySpawner)

	self.PlayerId = playerId
	self.LaneId = laneId
	self.GameManager = gameManager

	-- Queue management
	self.EntityQueue = {}
	self.ActiveEntities = {}
	self.EntitiesSpawned = 0
	self.EntitiesServed = 0

	-- Spawning state
	self.IsSpawning = false
	self.LastSpawnTime = 0
	self.ConsecutiveVehicles = 0
	self.PosersInBatch = 0

	-- Traffic light state
	self.CurrentLightState = "Red"  -- Start with red light

	-- Difficulty scaling
	self.CurrentDifficulty = 0

	-- Scoring system (will be set by Main.lua)
	self.ScoringSystem = nil

	return self
end

-- 🚀 Start spawning entities
function EntitySpawner:Start()
	print(string.format("EntitySpawner started for Player %d, Lane %d",
		self.PlayerId, self.LaneId))

	self.IsSpawning = true
	self:SpawnLoop()
end

-- ⏹️ Stop spawning entities
function EntitySpawner:Stop()
	print(string.format("EntitySpawner stopped for Player %d", self.PlayerId))
	self.IsSpawning = false
end

-- 🔄 Main spawn loop
function EntitySpawner:SpawnLoop()
	while self.IsSpawning do
		-- Calculate next spawn time
		local spawnDelay = self:GetNextSpawnDelay()
		task.wait(spawnDelay)

		-- Spawn entity
		self:SpawnEntity()
	end
end

-- ⏱️ Calculate next spawn delay based on difficulty
function EntitySpawner:GetNextSpawnDelay()
	-- Base interval
	local minInterval = Config.Spawning.BaseMinInterval
	local maxInterval = Config.Spawning.BaseMaxInterval

	-- Increase difficulty over time
	local difficultyReduction = self.EntitiesServed / Config.Spawning.DifficultyScale

	minInterval = math.max(Config.Spawning.MinInterval, minInterval - difficultyReduction)
	maxInterval = math.max(Config.Spawning.MinInterval + 0.5, maxInterval - difficultyReduction)

	-- Random interval
	local baseDelay = math.random() * (maxInterval - minInterval) + minInterval

	-- Anti-frustration: Slow down if queue is too long
	if #self.EntityQueue > Config.Spawning.QueueReductionThreshold then
		baseDelay = baseDelay * (1 / Config.Spawning.QueueReductionFactor)
	end

	if Config.Debug.ShowSpawnTimes then
		print(string.format("Next spawn in %.2fs (Queue: %d)", baseDelay, #self.EntityQueue))
	end

	return baseDelay
end

-- 🎲 Spawn a new entity
function EntitySpawner:SpawnEntity()
	-- Get entity type with anti-frustration rules
	local entityType = self:SelectEntityType()

	-- Calculate spawn position
	local spawnPosition = self:GetSpawnPosition()

	-- Create entity
	local entity = EntityTypes.new(entityType, spawnPosition, self.PlayerId)

	if not entity then
		warn("Failed to create entity")
		return
	end

	-- Add to queue
	table.insert(self.EntityQueue, entity)
	table.insert(self.ActiveEntities, entity)
	self.EntitiesSpawned = self.EntitiesSpawned + 1

	-- Update tracking
	if entityType == "Vehicle" then
		self.ConsecutiveVehicles = self.ConsecutiveVehicles + 1
	else
		self.ConsecutiveVehicles = 0
	end

	if entityType == "Poser" then
		self.PosersInBatch = self.PosersInBatch + 1
	end

	-- Reset Poser tracking every 20 entities
	if self.EntitiesSpawned % 20 == 0 then
		self.PosersInBatch = 0
	end

	-- Place entity model in world
	if entity.Model then
		entity.Model.Parent = workspace
	end

	-- Notify clients
	self:BroadcastEntitySpawned(entity)

	if Config.Debug.Enabled then
		print(string.format("Spawned %s for Player %d (Total: %d, Queue: %d)",
			entityType, self.PlayerId, self.EntitiesSpawned, #self.EntityQueue))
	end
end

-- 🎯 Select entity type with anti-frustration rules
function EntitySpawner:SelectEntityType()
	-- Anti-frustration: Don't spawn too many vehicles in a row
	if self.ConsecutiveVehicles >= Config.Spawning.MaxConsecutiveVehicles then
		-- Force spawn a non-vehicle
		local roll = math.random(1, 90) -- Exclude vehicles (91-100)
		if roll <= 40 then
			return "Walker"
		elseif roll <= 70 then
			return "Runner"
		else
			return "Poser"
		end
	end

	-- Anti-frustration: Ensure at least 1 Poser per 20 entities
	if self.EntitiesSpawned % 20 == 19 and self.PosersInBatch == 0 then
		return "Poser"
	end

	-- Normal random selection
	return EntityTypes.GetRandomType()
end

-- 📍 Get spawn position for entity
function EntitySpawner:GetSpawnPosition()
	-- Calculate lane offset
	local laneOffset = (self.LaneId - 1) * Config.Layout.LaneSpacing

	-- Spawn at queue start
	local position = Vector3.new(
		Config.Layout.QueueSpawnPoint.X,
		1, -- Y position (adjust based on terrain)
		laneOffset
	)

	-- Offset based on queue size to prevent overlap
	local queueOffset = #self.EntityQueue * 3 -- 3 studs apart
	position = position + Vector3.new(-queueOffset, 0, 0)

	return position
end

-- ⏱️ Update all entities (called every frame)
function EntitySpawner:Update(deltaTime, lightState)
	-- Update each active entity
	for i = #self.ActiveEntities, 1, -1 do
		local entity = self.ActiveEntities[i]

		-- Get queue position
		local queuePosition = self:GetQueuePosition(entity)

		-- Update entity
		local stillActive = entity:Update(deltaTime, lightState, queuePosition)

		-- Handle entity state changes
		if not stillActive then
			if entity.State == "Left" then
				self:OnEntityLeft(entity)
			end
			table.remove(self.ActiveEntities, i)

		elseif entity.State == "Completed" then
			self:OnEntityCompleted(entity)
			table.remove(self.ActiveEntities, i)
		end
	end

	-- Remove completed entities from queue
	for i = #self.EntityQueue, 1, -1 do
		local entity = self.EntityQueue[i]
		if entity.State ~= "Waiting" then
			table.remove(self.EntityQueue, i)
		end
	end
end

-- 🔍 Get entity's position in queue
function EntitySpawner:GetQueuePosition(entity)
	for i, queuedEntity in ipairs(self.EntityQueue) do
		if queuedEntity == entity then
			return i
		end
	end
	return -1 -- Not in queue (already crossing)
end

-- ✅ Handle entity completion
function EntitySpawner:OnEntityCompleted(entity)
	self.EntitiesServed = self.EntitiesServed + 1

	if Config.Debug.ShowScoringDetails then
		print(string.format("Player %d completed entity %s (%d/%d)",
			self.PlayerId, entity.Type, self.EntitiesServed,
			Config.Game.WinCondition))
	end

	-- Notify scoring system
	if self.ScoringSystem then
		self.ScoringSystem:OnEntityServed(entity)
	end

	-- Check win condition
	if self.EntitiesServed >= Config.Game.WinCondition then
		self:Stop()
		-- Notify GameManager to trigger win
		if self.GameManager then
			local playerData = self.GameManager:GetPlayerDataById(self.PlayerId)
			if playerData then
				self.GameManager:CheckWinCondition(playerData, self.EntitiesServed)
			end
		end
	end
end

-- ❌ Handle entity leaving (timeout)
function EntitySpawner:OnEntityLeft(entity)
	if Config.Debug.ShowScoringDetails then
		print(string.format("Player %d lost entity %s (timeout)",
			self.PlayerId, entity.Type))
	end

	-- Notify scoring system (penalty)
	if self.ScoringSystem then
		self.ScoringSystem:OnEntityLeft(entity)
	end
end

-- 📡 Broadcast entity spawned to client
function EntitySpawner:BroadcastEntitySpawned(entity)
	local remoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if remoteEvents and remoteEvents:FindFirstChild("EntitySpawned") then
		remoteEvents.EntitySpawned:FireAllClients({
			PlayerId = self.PlayerId,
			LaneId = self.LaneId,
			EntityType = entity.Type,
			EntityId = entity, -- Send reference (in real game, use unique ID)
		})
	end
end

-- 📊 Get spawner stats
function EntitySpawner:GetStats()
	return {
		EntitiesSpawned = self.EntitiesSpawned,
		EntitiesServed = self.EntitiesServed,
		QueueSize = #self.EntityQueue,
		ActiveEntities = #self.ActiveEntities,
		CurrentDifficulty = self.CurrentDifficulty,
	}
end

-- 🧹 Cleanup
function EntitySpawner:Destroy()
	self:Stop()

	-- Remove all entities
	for _, entity in ipairs(self.ActiveEntities) do
		if entity.Model then
			entity.Model:Destroy()
		end
	end

	self.ActiveEntities = {}
	self.EntityQueue = {}
end

return EntitySpawner
