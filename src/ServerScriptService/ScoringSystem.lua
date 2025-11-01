-- 📊 Scoring System
-- Handles points, combos, multipliers, and penalties

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"))

local ScoringSystem = {}
ScoringSystem.__index = ScoringSystem

-- 🏗️ Create new scoring system for a player
function ScoringSystem.new(playerId, gameManager)
	local self = setmetatable({}, ScoringSystem)

	self.PlayerId = playerId
	self.GameManager = gameManager

	-- Score tracking
	self.TotalScore = 0
	self.EntitiesServed = 0
	self.BasePointsEarned = 0

	-- Combo tracking
	self.CurrentCombo = 0
	self.ComboMultiplier = 1
	self.BestCombo = 0
	self.LastServeTime = 0

	-- Statistics
	self.Stats = {
		WalkersServed = 0,
		RunnersServed = 0,
		PosersServed = 0,
		VehiclesServed = 0,
		TotalWaitTime = 0,
		SpeedBonusCount = 0,
		PenaltiesIncurred = 0,
		EntitysLost = 0,
	}

	-- Milestone tracking
	self.MilestonesReached = {}

	return self
end

-- ✅ Handle entity successfully served
function ScoringSystem:OnEntityServed(entity)
	-- Get scoring data
	local scoringData = entity:GetScoringData()

	-- Calculate base points
	local basePoints = scoringData.BasePoints

	-- Apply speed bonus
	local speedMultiplier = 1
	if scoringData.IsSpeedBonus then
		speedMultiplier = Config.Scoring.SpeedBonus
		self.Stats.SpeedBonusCount = self.Stats.SpeedBonusCount + 1
	end

	-- Update combo
	self:UpdateCombo(scoringData.WaitTime)

	-- Calculate total points
	local totalPoints = basePoints * speedMultiplier * self.ComboMultiplier

	-- Apply long wait penalty
	if scoringData.WaitTime > Config.Scoring.LongWaitThreshold then
		totalPoints = totalPoints + Config.Scoring.LongWaitPenalty
		self.Stats.PenaltiesIncurred = self.Stats.PenaltiesIncurred + 1
	end

	-- Update totals
	self.TotalScore = self.TotalScore + totalPoints
	self.BasePointsEarned = self.BasePointsEarned + basePoints
	self.EntitiesServed = self.EntitiesServed + 1

	-- Update statistics
	self:UpdateStats(entity, scoringData)

	-- Check for milestones
	self:CheckMilestones()

	-- Broadcast score update
	self:BroadcastScoreUpdate(totalPoints, speedMultiplier > 1)

	if Config.Debug.ShowScoringDetails then
		print(string.format(
			"Player %d scored %.1f points (%s) - Total: %.1f (Combo: x%.1f)",
			self.PlayerId, totalPoints, entity.Type, self.TotalScore, self.ComboMultiplier
		))
	end

	return totalPoints
end

-- ❌ Handle entity lost (timeout)
function ScoringSystem:OnEntityLeft(entity)
	-- Apply penalty
	local penalty = Config.Scoring.EntityLeftPenalty
	self.TotalScore = self.TotalScore + penalty -- Already negative

	-- Break combo
	self:ResetCombo()

	-- Update statistics
	self.Stats.EntitysLost = self.Stats.EntitysLost + 1
	self.Stats.PenaltiesIncurred = self.Stats.PenaltiesIncurred + 1

	-- Broadcast score update
	self:BroadcastScoreUpdate(penalty, false)

	if Config.Debug.ShowScoringDetails then
		print(string.format(
			"Player %d lost %s (penalty: %d) - Total: %.1f",
			self.PlayerId, entity.Type, penalty, self.TotalScore
		))
	end
end

-- 🔥 Update combo system
function ScoringSystem:UpdateCombo(waitTime)
	-- Check if combo should break
	if waitTime > Config.Scoring.ComboResetWaitTime then
		self:ResetCombo()
		return
	end

	-- Increment combo
	self.CurrentCombo = self.CurrentCombo + 1
	self.LastServeTime = tick()

	-- Update best combo
	if self.CurrentCombo > self.BestCombo then
		self.BestCombo = self.CurrentCombo
	end

	-- Calculate multiplier
	self.ComboMultiplier = self:GetComboMultiplier(self.CurrentCombo)
end

-- 🔢 Get combo multiplier based on combo count
function ScoringSystem:GetComboMultiplier(combo)
	local multiplier = 1

	-- Check thresholds in reverse order (highest first)
	for i = #Config.Scoring.ComboThresholds, 1, -1 do
		local threshold = Config.Scoring.ComboThresholds[i]
		if combo >= threshold.entities then
			multiplier = threshold.multiplier
			break
		end
	end

	return multiplier
end

-- 💔 Reset combo
function ScoringSystem:ResetCombo()
	if self.CurrentCombo > 0 then
		if Config.Debug.ShowScoringDetails then
			print(string.format("Player %d combo broken (was x%.1f)",
				self.PlayerId, self.ComboMultiplier))
		end
	end

	self.CurrentCombo = 0
	self.ComboMultiplier = 1
end

-- 📊 Update statistics
function ScoringSystem:UpdateStats(entity, scoringData)
	-- Count by type
	if entity.Type == "Walker" then
		self.Stats.WalkersServed = self.Stats.WalkersServed + 1
	elseif entity.Type == "Runner" then
		self.Stats.RunnersServed = self.Stats.RunnersServed + 1
	elseif entity.Type == "Poser" then
		self.Stats.PosersServed = self.Stats.PosersServed + 1
	elseif entity.Type == "Vehicle" then
		self.Stats.VehiclesServed = self.Stats.VehiclesServed + 1
	end

	-- Accumulate wait time
	self.Stats.TotalWaitTime = self.Stats.TotalWaitTime + scoringData.WaitTime
end

-- 🎯 Check for milestones
function ScoringSystem:CheckMilestones()
	for _, milestone in ipairs(Config.Scoring.Milestones) do
		if self.EntitiesServed == milestone then
			if not self.MilestonesReached[milestone] then
				self.MilestonesReached[milestone] = true
				self:OnMilestoneReached(milestone)
			end
		end
	end
end

-- 🎊 Handle milestone reached
function ScoringSystem:OnMilestoneReached(milestone)
	print(string.format("Player %d reached milestone: %d entities!",
		self.PlayerId, milestone))

	-- Trigger celebration effects
	self:TriggerConfetti()

	-- Broadcast milestone
	local remoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if remoteEvents and remoteEvents:FindFirstChild("GameStateChanged") then
		remoteEvents.GameStateChanged:FireAllClients({
			Action = "MilestoneReached",
			PlayerId = self.PlayerId,
			Milestone = milestone,
		})
	end
end

-- 🎉 Trigger confetti effect
function ScoringSystem:TriggerConfetti()
	-- This would spawn confetti particles in the world
	-- For now, just a placeholder
	if Config.Debug.Enabled then
		print("🎉 CONFETTI! 🎉")
	end
end

-- 📡 Broadcast score update to client
function ScoringSystem:BroadcastScoreUpdate(pointsEarned, hadSpeedBonus)
	local remoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if remoteEvents and remoteEvents:FindFirstChild("ScoreUpdated") then
		remoteEvents.ScoreUpdated:FireAllClients({
			PlayerId = self.PlayerId,
			TotalScore = self.TotalScore,
			PointsEarned = pointsEarned,
			EntitiesServed = self.EntitiesServed,
			Combo = self.CurrentCombo,
			ComboMultiplier = self.ComboMultiplier,
			HadSpeedBonus = hadSpeedBonus,
		})
	end
end

-- 📊 Get current score data
function ScoringSystem:GetScoreData()
	return {
		TotalScore = self.TotalScore,
		EntitiesServed = self.EntitiesServed,
		Combo = self.CurrentCombo,
		ComboMultiplier = self.ComboMultiplier,
		BestCombo = self.BestCombo,
	}
end

-- 📈 Get detailed statistics
function ScoringSystem:GetDetailedStats()
	local avgWaitTime = 0
	if self.EntitiesServed > 0 then
		avgWaitTime = self.Stats.TotalWaitTime / self.EntitiesServed
	end

	return {
		TotalScore = self.TotalScore,
		EntitiesServed = self.EntitiesServed,
		BasePointsEarned = self.BasePointsEarned,

		-- Combo stats
		BestCombo = self.BestCombo,

		-- Entity breakdown
		WalkersServed = self.Stats.WalkersServed,
		RunnersServed = self.Stats.RunnersServed,
		PosersServed = self.Stats.PosersServed,
		VehiclesServed = self.Stats.VehiclesServed,

		-- Performance metrics
		AverageWaitTime = avgWaitTime,
		SpeedBonusCount = self.Stats.SpeedBonusCount,
		PenaltiesIncurred = self.Stats.PenaltiesIncurred,
		EntitysLost = self.Stats.EntitysLost,

		-- Efficiency rating
		Efficiency = self:CalculateEfficiency(),
	}
end

-- 📊 Calculate efficiency rating (0-100)
function ScoringSystem:CalculateEfficiency()
	if self.EntitiesServed == 0 then
		return 0
	end

	local avgWaitTime = self.Stats.TotalWaitTime / self.EntitiesServed
	local lossRate = self.Stats.EntitysLost / (self.EntitiesServed + self.Stats.EntitysLost)
	local speedBonusRate = self.Stats.SpeedBonusCount / self.EntitiesServed

	-- Calculate efficiency score
	-- Lower wait time = better (max 10s)
	local waitScore = math.max(0, 1 - (avgWaitTime / 10))
	-- Lower loss rate = better
	local lossScore = 1 - lossRate
	-- Higher speed bonus rate = better
	local speedScore = speedBonusRate

	-- Weighted average
	local efficiency = (waitScore * 0.5 + lossScore * 0.3 + speedScore * 0.2) * 100

	return math.floor(efficiency)
end

-- 🏆 Compare with opponent (for end game)
function ScoringSystem:CompareWith(otherScoring)
	local myStats = self:GetDetailedStats()
	local theirStats = otherScoring:GetDetailedStats()

	return {
		ScoreDifference = myStats.TotalScore - theirStats.TotalScore,
		EntitiesDifference = myStats.EntitiesServed - theirStats.EntitiesServed,
		EfficiencyDifference = myStats.Efficiency - theirStats.Efficiency,
		BetterWaitTime = myStats.AverageWaitTime < theirStats.AverageWaitTime,
		BetterCombo = myStats.BestCombo > theirStats.BestCombo,
	}
end

return ScoringSystem
