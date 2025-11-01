-- 🚦 Crossing Controller (Client-side)
-- Handles player input for traffic light control and visual feedback

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local CrossingController = {}
CrossingController.__index = CrossingController

-- 🏗️ Initialize crossing controller
function CrossingController.new()
	local self = setmetatable({}, CrossingController)

	self.Player = Players.LocalPlayer
	self.LightState = "Red" -- Start with red light
	self.LastSwitchTime = 0
	self.CanSwitch = true

	-- UI elements
	self.GUI = nil
	self.LightIndicator = nil
	self.ScoreDisplay = nil

	-- Remote events
	self.RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

	-- Initialize
	self:SetupUI()
	self:SetupInputHandlers()
	self:SetupRemoteListeners()

	return self
end

-- 🎨 Setup UI
function CrossingController:SetupUI()
	-- Create ScreenGui
	local playerGui = self.Player:WaitForChild("PlayerGui")

	self.GUI = Instance.new("ScreenGui")
	self.GUI.Name = "CrossingUI"
	self.GUI.ResetOnSpawn = false
	self.GUI.Parent = playerGui

	-- Traffic Light Indicator (Big visual)
	self.LightIndicator = Instance.new("Frame")
	self.LightIndicator.Name = "LightIndicator"
	self.LightIndicator.Size = UDim2.new(0, 200, 0, 200)
	self.LightIndicator.Position = UDim2.new(0.5, -100, 0.7, -100)
	self.LightIndicator.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	self.LightIndicator.BorderSizePixel = 5
	self.LightIndicator.BorderColor3 = Color3.fromRGB(255, 255, 255)
	self.LightIndicator.Parent = self.GUI

	-- Corner rounding
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = self.LightIndicator

	-- Light color
	local lightColor = Instance.new("Frame")
	lightColor.Name = "LightColor"
	lightColor.Size = UDim2.new(0.8, 0, 0.8, 0)
	lightColor.Position = UDim2.new(0.1, 0, 0.1, 0)
	lightColor.BackgroundColor3 = Color3.fromRGB(255, 0, 0) -- Start red
	lightColor.BorderSizePixel = 0
	lightColor.Parent = self.LightIndicator

	local lightCorner = Instance.new("UICorner")
	lightCorner.CornerRadius = UDim.new(0.5, 0)
	lightCorner.Parent = lightColor

	-- Light label
	local lightLabel = Instance.new("TextLabel")
	lightLabel.Name = "LightLabel"
	lightLabel.Size = UDim2.new(1, 0, 0.3, 0)
	lightLabel.Position = UDim2.new(0, 0, 1.05, 0)
	lightLabel.Text = "RED - Click to switch!"
	lightLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	lightLabel.BackgroundTransparency = 1
	lightLabel.TextScaled = true
	lightLabel.Font = Enum.Font.GothamBold
	lightLabel.Parent = self.LightIndicator

	-- Score Display (Top HUD)
	local scoreFrame = Instance.new("Frame")
	scoreFrame.Name = "ScoreFrame"
	scoreFrame.Size = UDim2.new(0, 400, 0, 120)
	scoreFrame.Position = UDim2.new(0, 20, 0, 20)
	scoreFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	scoreFrame.BackgroundTransparency = 0.3
	scoreFrame.BorderSizePixel = 0
	scoreFrame.Parent = self.GUI

	local scoreCorner = Instance.new("UICorner")
	scoreCorner.CornerRadius = UDim.new(0, 10)
	scoreCorner.Parent = scoreFrame

	-- Entities Served
	local entitiesLabel = Instance.new("TextLabel")
	entitiesLabel.Name = "EntitiesLabel"
	entitiesLabel.Size = UDim2.new(1, -20, 0, 30)
	entitiesLabel.Position = UDim2.new(0, 10, 0, 10)
	entitiesLabel.Text = "🎯 Entities: 0/100"
	entitiesLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	entitiesLabel.BackgroundTransparency = 1
	entitiesLabel.TextScaled = true
	entitiesLabel.Font = Enum.Font.GothamBold
	entitiesLabel.TextXAlignment = Enum.TextXAlignment.Left
	entitiesLabel.Parent = scoreFrame

	-- Score
	local scoreLabel = Instance.new("TextLabel")
	scoreLabel.Name = "ScoreLabel"
	scoreLabel.Size = UDim2.new(1, -20, 0, 30)
	scoreLabel.Position = UDim2.new(0, 10, 0, 45)
	scoreLabel.Text = "⭐ Score: 0"
	scoreLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
	scoreLabel.BackgroundTransparency = 1
	scoreLabel.TextScaled = true
	scoreLabel.Font = Enum.Font.GothamBold
	scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
	scoreLabel.Parent = scoreFrame

	-- Combo
	local comboLabel = Instance.new("TextLabel")
	comboLabel.Name = "ComboLabel"
	comboLabel.Size = UDim2.new(1, -20, 0, 30)
	comboLabel.Position = UDim2.new(0, 10, 0, 80)
	comboLabel.Text = "🔥 Combo: x1"
	comboLabel.TextColor3 = Color3.fromRGB(255, 100, 50)
	comboLabel.BackgroundTransparency = 1
	comboLabel.TextScaled = true
	comboLabel.Font = Enum.Font.GothamBold
	comboLabel.TextXAlignment = Enum.TextXAlignment.Left
	comboLabel.Parent = scoreFrame

	self.ScoreDisplay = scoreFrame
end

-- 🎮 Setup input handlers
function CrossingController:SetupInputHandlers()
	-- Mouse click on light indicator
	self.LightIndicator.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			self:ToggleLight()
		end
	end)

	-- Keyboard input (Spacebar)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end

		if input.KeyCode == Enum.KeyCode.Space then
			self:ToggleLight()
		end
	end)
end

-- 🚦 Toggle traffic light
function CrossingController:ToggleLight()
	-- Check cooldown
	local currentTime = tick()
	local timeSinceLastSwitch = currentTime - self.LastSwitchTime

	if timeSinceLastSwitch < Config.Game.LightSwitchCooldown then
		-- Still on cooldown
		local remainingCooldown = Config.Game.LightSwitchCooldown - timeSinceLastSwitch
		self:ShowCooldownFeedback(remainingCooldown)
		return
	end

	if not self.CanSwitch then
		return
	end

	-- Toggle state
	if self.LightState == "Green" then
		self.LightState = "Red"
	else
		self.LightState = "Green"
	end

	self.LastSwitchTime = currentTime

	-- Update visual
	self:UpdateLightVisual()

	-- Play sound
	self:PlaySwitchSound()

	-- Send to server
	self.RemoteEvents.ToggleLight:FireServer()

	-- Feedback animation
	self:PlaySwitchAnimation()
end

-- 🎨 Update light visual
function CrossingController:UpdateLightVisual()
	local lightColor = self.LightIndicator:FindFirstChild("LightColor")
	local lightLabel = self.LightIndicator:FindFirstChild("LightLabel")

	if not lightColor or not lightLabel then return end

	if self.LightState == "Green" then
		lightColor.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
		lightLabel.Text = "GREEN - Pedestrians cross!"
	else
		lightColor.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
		lightLabel.Text = "RED - Vehicles cross!"
	end
end

-- 🔊 Play switch sound
function CrossingController:PlaySwitchSound()
	-- Placeholder for sound
	-- local sound = Instance.new("Sound")
	-- sound.SoundId = Config.Audio.LightSwitch
	-- sound.Volume = Config.Audio.SFXVolume
	-- sound.Parent = workspace
	-- sound:Play()
	-- sound.Ended:Connect(function() sound:Destroy() end)
end

-- ✨ Play switch animation
function CrossingController:PlaySwitchAnimation()
	local lightColor = self.LightIndicator:FindFirstChild("LightColor")
	if not lightColor then return end

	-- Quick scale animation
	local originalSize = lightColor.Size
	lightColor:TweenSize(
		UDim2.new(0.9, 0, 0.9, 0),
		Enum.EasingDirection.Out,
		Enum.EasingStyle.Bounce,
		0.1,
		false,
		function()
			lightColor:TweenSize(originalSize, Enum.EasingDirection.Out, Enum.EasingStyle.Bounce, 0.1)
		end
	)

	-- Screen flash
	self:ScreenFlash()
end

-- 💫 Screen flash effect
function CrossingController:ScreenFlash()
	local flash = Instance.new("Frame")
	flash.Size = UDim2.new(1, 0, 1, 0)
	flash.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	flash.BackgroundTransparency = 0.7
	flash.BorderSizePixel = 0
	flash.ZIndex = 10
	flash.Parent = self.GUI

	task.wait(0.05)
	flash:Destroy()
end

-- ⏱️ Show cooldown feedback
function CrossingController:ShowCooldownFeedback(remainingTime)
	local lightLabel = self.LightIndicator:FindFirstChild("LightLabel")
	if not lightLabel then return end

	lightLabel.Text = string.format("⏱️ Cooldown: %.1fs", remainingTime)
	lightLabel.TextColor3 = Color3.fromRGB(255, 150, 150)

	task.wait(0.3)
	lightLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	self:UpdateLightVisual()
end

-- 📡 Setup remote event listeners
function CrossingController:SetupRemoteListeners()
	-- Score updates
	self.RemoteEvents.ScoreUpdated.OnClientEvent:Connect(function(data)
		if data.PlayerId == self.Player.UserId then
			self:UpdateScoreDisplay(data)
		end
	end)

	-- Game state changes
	self.RemoteEvents.GameStateChanged.OnClientEvent:Connect(function(data)
		self:OnGameStateChanged(data)
	end)

	-- Game ended
	self.RemoteEvents.GameEnded.OnClientEvent:Connect(function(data)
		self:OnGameEnded(data)
	end)
end

-- 📊 Update score display
function CrossingController:UpdateScoreDisplay(data)
	local entitiesLabel = self.ScoreDisplay:FindFirstChild("EntitiesLabel")
	local scoreLabel = self.ScoreDisplay:FindFirstChild("ScoreLabel")
	local comboLabel = self.ScoreDisplay:FindFirstChild("ComboLabel")

	if entitiesLabel then
		entitiesLabel.Text = string.format("🎯 Entities: %d/100", data.EntitiesServed)
	end

	if scoreLabel then
		scoreLabel.Text = string.format("⭐ Score: %d", math.floor(data.TotalScore))

		-- Animate on point gain
		if data.PointsEarned > 0 then
			self:ShowPointsPopup(data.PointsEarned, data.HadSpeedBonus)
		end
	end

	if comboLabel then
		comboLabel.Text = string.format("🔥 Combo: x%.1f", data.ComboMultiplier)

		-- Special color for high combos
		if data.ComboMultiplier >= 3 then
			comboLabel.TextColor3 = Color3.fromRGB(255, 50, 0)
		else
			comboLabel.TextColor3 = Color3.fromRGB(255, 100, 50)
		end
	end
end

-- 💫 Show points popup
function CrossingController:ShowPointsPopup(points, isBonus)
	local popup = Instance.new("TextLabel")
	popup.Size = UDim2.new(0, 150, 0, 50)
	popup.Position = UDim2.new(0.5, -75, 0.5, -25)
	popup.Text = string.format("+%.1f%s", points, isBonus and " ⚡" or "")
	popup.TextColor3 = isBonus and Color3.fromRGB(255, 255, 0) or Color3.fromRGB(255, 255, 255)
	popup.BackgroundTransparency = 1
	popup.TextScaled = true
	popup.Font = Enum.Font.GothamBold
	popup.ZIndex = 10
	popup.Parent = self.GUI

	-- Animate upward and fade
	popup:TweenPosition(
		UDim2.new(0.5, -75, 0.3, -25),
		Enum.EasingDirection.Out,
		Enum.EasingStyle.Quad,
		0.8,
		false
	)

	task.wait(0.5)
	for i = 0, 1, 0.1 do
		popup.TextTransparency = i
		task.wait(0.05)
	end
	popup:Destroy()
end

-- 🎮 Handle game state changes
function CrossingController:OnGameStateChanged(data)
	if data.State == "Countdown" then
		-- Show countdown
		print("Get ready!")
	elseif data.State == "Playing" then
		self.CanSwitch = true
	elseif data.Message then
		-- Show message
		print(data.Message)
	end
end

-- 🏆 Handle game end
function CrossingController:OnGameEnded(data)
	self.CanSwitch = false

	-- Show results
	local isWinner = data.Winner and data.Winner.UserId == self.Player.UserId

	self:ShowGameResults(isWinner, data)
end

-- 📊 Show game results screen
function CrossingController:ShowGameResults(isWinner, data)
	-- Create results screen
	local resultsFrame = Instance.new("Frame")
	resultsFrame.Name = "ResultsFrame"
	resultsFrame.Size = UDim2.new(0.6, 0, 0.7, 0)
	resultsFrame.Position = UDim2.new(0.2, 0, 0.15, 0)
	resultsFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	resultsFrame.BackgroundTransparency = 0.1
	resultsFrame.BorderSizePixel = 0
	resultsFrame.ZIndex = 100
	resultsFrame.Parent = self.GUI

	local resultsCorner = Instance.new("UICorner")
	resultsCorner.CornerRadius = UDim.new(0, 15)
	resultsCorner.Parent = resultsFrame

	-- Title
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 80)
	title.Position = UDim2.new(0, 0, 0, 20)
	title.Text = isWinner and "🏆 VICTORY! 🏆" or "😞 Defeat"
	title.TextColor3 = isWinner and Color3.fromRGB(255, 200, 0) or Color3.fromRGB(150, 150, 150)
	title.BackgroundTransparency = 1
	title.TextScaled = true
	title.Font = Enum.Font.GothamBold
	title.Parent = resultsFrame

	-- Duration
	local duration = Instance.new("TextLabel")
	duration.Size = UDim2.new(1, 0, 0, 40)
	duration.Position = UDim2.new(0, 0, 0, 110)
	duration.Text = string.format("Time: %.1f seconds", data.Duration or 0)
	duration.TextColor3 = Color3.fromRGB(255, 255, 255)
	duration.BackgroundTransparency = 1
	duration.TextSize = 24
	duration.Font = Enum.Font.Gotham
	duration.Parent = resultsFrame

	-- Confetti if winner
	if isWinner then
		-- Trigger confetti celebration
		print("🎉🎉🎉 YOU WIN! 🎉🎉🎉")
	end
end

return CrossingController
