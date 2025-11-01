-- 👥 Entity Types Module
-- Handles entity creation, behavior, and state management

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"))

local EntityTypes = {}
EntityTypes.__index = EntityTypes

-- 🎲 Get random entity type based on spawn weights
function EntityTypes.GetRandomType()
	local totalWeight = 0
	for _, entityData in pairs(Config.EntityTypes) do
		totalWeight = totalWeight + entityData.SpawnWeight
	end

	local roll = math.random(1, totalWeight)
	local currentWeight = 0

	for typeName, entityData in pairs(Config.EntityTypes) do
		currentWeight = currentWeight + entityData.SpawnWeight
		if roll <= currentWeight then
			return typeName
		end
	end

	return "Walker" -- Fallback
end

-- 🏗️ Create a new entity instance
function EntityTypes.new(typeName, spawnPosition, playerId)
	local self = setmetatable({}, EntityTypes)

	-- Get entity configuration
	local entityConfig = Config.EntityTypes[typeName]
	if not entityConfig then
		warn("Unknown entity type: " .. tostring(typeName))
		return nil
	end

	-- Entity properties
	self.Type = typeName
	self.Config = entityConfig
	self.PlayerId = playerId

	-- State
	self.State = "Waiting" -- Waiting, Crossing, Posing, Completed, Left
	self.Position = spawnPosition
	self.WaitTime = 0
	self.CrossProgress = 0
	self.IsAngry = false
	self.ServeTime = nil

	-- Timestamps
	self.SpawnedAt = tick()
	self.StartCrossAt = nil
	self.CompletedAt = nil

	-- Create visual representation (placeholder)
	self.Model = self:CreateModel()

	return self
end

-- 🎨 Create visual model for entity
function EntityTypes:CreateModel()
	-- This is a placeholder - replace with actual 3D models
	local model = Instance.new("Model")
	model.Name = self.Type .. "_Entity"

	-- Simple part as placeholder
	local part = Instance.new("Part")
	part.Name = "Body"
	part.Size = Vector3.new(2, 5, 2)
	part.Color = self.Config.Color
	part.Anchored = false
	part.CanCollide = false
	part.Position = self.Position
	part.Parent = model

	-- Add humanoid for animations
	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = model

	-- Add BillboardGui for icon
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 50, 0, 50)
	billboard.Adornee = part
	billboard.AlwaysOnTop = true
	billboard.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.Text = self.Config.Icon
	label.TextSize = 36
	label.BackgroundTransparency = 1
	label.Parent = billboard

	model.PrimaryPart = part
	return model
end

-- ⏱️ Update entity state (called every frame)
function EntityTypes:Update(deltaTime, lightState, queuePosition)
	-- Update wait time
	if self.State == "Waiting" then
		self.WaitTime = self.WaitTime + deltaTime

		-- Check patience
		if self.WaitTime > self.Config.Patience then
			self:Leave()
			return false -- Entity left
		end

		-- Check if angry
		if self.WaitTime > 10 and not self.IsAngry then
			self.IsAngry = true
			self:ShowAnger()
		end

		-- Check if can cross
		if self:CanCross(lightState, queuePosition) then
			self:StartCrossing()
		end

	elseif self.State == "Crossing" then
		self:MoveCrossing(deltaTime)

	elseif self.State == "Posing" then
		self:HandlePosing(deltaTime)
	end

	return true -- Entity still active
end

-- 🚦 Check if entity can cross based on light state
function EntityTypes:CanCross(lightState, queuePosition)
	-- Must be first in queue
	if queuePosition ~= 1 then
		return false
	end

	-- Pedestrians need green, vehicles need red
	if self.Type == "Vehicle" then
		return lightState == "Red"
	else
		return lightState == "Green"
	end
end

-- 🏃 Start crossing
function EntityTypes:StartCrossing()
	self.State = "Crossing"
	self.StartCrossAt = tick()
	self.ServeTime = self.WaitTime

	-- Play crossing animation
	self:PlayAnimation("Cross")

	-- Add particle effects
	if self.Config.HasSpeedLines then
		self:AddSpeedLines()
	end

	if Config.Debug.ShowScoringDetails then
		print(string.format("%s started crossing after waiting %.1fs",
			self.Type, self.WaitTime))
	end
end

-- 🚶 Move entity while crossing
function EntityTypes:MoveCrossing(deltaTime)
	-- Move towards crossing end
	local distance = self.Config.Speed * deltaTime
	self.CrossProgress = self.CrossProgress + distance

	-- Update visual position
	local targetPos = Vector3.new(
		Config.Layout.QueueSpawnPoint.X + self.CrossProgress,
		self.Position.Y,
		self.Position.Z
	)

	if self.Model and self.Model.PrimaryPart then
		self.Model:SetPrimaryPartCFrame(CFrame.new(targetPos))
	end
	self.Position = targetPos

	-- Check for Poser photo moment
	if self.Type == "Poser" and self.CrossProgress >= Config.Layout.CrossingLength / 2
		and self.State == "Crossing" then
		self:StartPosing()
		return
	end

	-- Check if completed crossing
	if self.CrossProgress >= Config.Layout.CrossingLength then
		self:CompleteCrossing()
	end
end

-- 📸 Poser stops for photo
function EntityTypes:StartPosing()
	self.State = "Posing"
	self.PoseStartTime = tick()

	-- Play pose animation
	self:PlayAnimation("Pose")

	-- Camera flash effect
	self:AddCameraFlash()
end

-- 📸 Handle posing duration
function EntityTypes:HandlePosing(deltaTime)
	local poseTime = tick() - self.PoseStartTime
	if poseTime >= self.Config.PhotoDelay then
		self.State = "Crossing"
		self:PlayAnimation("Cross")
	end
end

-- ✅ Complete crossing
function EntityTypes:CompleteCrossing()
	self.State = "Completed"
	self.CompletedAt = tick()

	-- Play happy animation
	self:PlayAnimation("Happy")

	-- Remove model after short delay
	task.delay(1, function()
		if self.Model then
			self.Model:Destroy()
		end
	end)
end

-- 😡 Entity leaves due to impatience
function EntityTypes:Leave()
	self.State = "Left"

	-- Play angry animation
	self:PlayAnimation("Angry")

	-- Remove model
	task.delay(0.5, function()
		if self.Model then
			self.Model:Destroy()
		end
	end)
end

-- 🎭 Play animation (placeholder)
function EntityTypes:PlayAnimation(animName)
	-- TODO: Load and play actual animations
	if Config.Debug.Enabled then
		print(string.format("%s playing animation: %s", self.Type, animName))
	end
end

-- 😤 Show anger particles
function EntityTypes:ShowAnger()
	if not self.Model or not self.Model.PrimaryPart then return end

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Config.Particles.AngerSteam.Color)
	emitter.Lifetime = NumberRange.new(Config.Particles.AngerSteam.Lifetime)
	emitter.Rate = Config.Particles.AngerSteam.Rate
	emitter.Size = Config.Particles.AngerSteam.Size
	emitter.Enabled = true
	emitter.Parent = self.Model.PrimaryPart
end

-- ⚡ Add speed lines for runners
function EntityTypes:AddSpeedLines()
	if not self.Model or not self.Model.PrimaryPart then return end

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Config.Particles.SpeedLines.Color)
	emitter.Lifetime = NumberRange.new(Config.Particles.SpeedLines.Lifetime)
	emitter.Rate = Config.Particles.SpeedLines.Rate
	emitter.Velocity = Config.Particles.SpeedLines.Velocity
	emitter.Enabled = true
	emitter.Parent = self.Model.PrimaryPart

	-- Disable when crossing complete
	task.delay(self.Config.CrossTime, function()
		emitter.Enabled = false
	end)
end

-- 📸 Add camera flash for posers
function EntityTypes:AddCameraFlash()
	if not self.Model or not self.Model.PrimaryPart then return end

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Config.Particles.CameraFlash.Color)
	emitter.Lifetime = NumberRange.new(Config.Particles.CameraFlash.Lifetime)
	emitter.Rate = Config.Particles.CameraFlash.Rate
	emitter.Size = Config.Particles.CameraFlash.Size
	emitter.Enabled = false
	emitter.Parent = self.Model.PrimaryPart

	-- One-shot flash
	emitter:Emit(50)
end

-- 📊 Get scoring information
function EntityTypes:GetScoringData()
	return {
		Type = self.Type,
		BasePoints = self.Config.Points,
		WaitTime = self.WaitTime,
		ServeTime = self.ServeTime,
		State = self.State,
		IsSpeedBonus = self.ServeTime and self.ServeTime < Config.Scoring.SpeedThreshold,
	}
end

return EntityTypes
