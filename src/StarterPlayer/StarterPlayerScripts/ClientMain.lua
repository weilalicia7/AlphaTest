-- 🎮 Client Main Script
-- Initializes client-side systems for Abbey Road Rush

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local CrossingController = require(script.Parent:WaitForChild("CrossingController"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))

print("🎮 Abbey Road Rush - Client Initializing...")

local player = Players.LocalPlayer

-- Wait for character
player.CharacterAdded:Wait()

-- Small delay to ensure everything is loaded
task.wait(1)

-- 🏗️ Initialize crossing controller
local crossingController = CrossingController.new()

print("✅ Client initialized for player: " .. player.Name)

-- 🚀 Auto-ready (for testing - remove in production)
if Config.Debug.Enabled then
	print("🐛 Debug: Auto-readying player")
	task.wait(2)

	local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
	remoteEvents.PlayerReady:FireServer()
end

-- 📊 Show welcome message
local function ShowWelcome()
	local playerGui = player:WaitForChild("PlayerGui")

	local welcomeGui = Instance.new("ScreenGui")
	welcomeGui.Name = "WelcomeGui"
	welcomeGui.Parent = playerGui

	local welcomeFrame = Instance.new("Frame")
	welcomeFrame.Size = UDim2.new(0, 600, 0, 300)
	welcomeFrame.Position = UDim2.new(0.5, -300, 0.5, -150)
	welcomeFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	welcomeFrame.BackgroundTransparency = 0.2
	welcomeFrame.BorderSizePixel = 0
	welcomeFrame.Parent = welcomeGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 15)
	corner.Parent = welcomeFrame

	-- Title
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -40, 0, 80)
	title.Position = UDim2.new(0, 20, 0, 20)
	title.Text = "🎵 Abbey Road Rush 🎵"
	title.TextColor3 = Color3.fromRGB(255, 200, 0)
	title.BackgroundTransparency = 1
	title.TextScaled = true
	title.Font = Enum.Font.GothamBold
	title.Parent = welcomeFrame

	-- Instructions
	local instructions = Instance.new("TextLabel")
	instructions.Size = UDim2.new(1, -40, 0, 120)
	instructions.Position = UDim2.new(0, 20, 0, 110)
	instructions.Text = [[
How to Play:
• Click the traffic light OR press SPACE to switch
• GREEN = Pedestrians cross 🚶
• RED = Vehicles cross 🚗
• First to serve 100 entities wins!
]]
	instructions.TextColor3 = Color3.fromRGB(255, 255, 255)
	instructions.BackgroundTransparency = 1
	instructions.TextSize = 20
	instructions.Font = Enum.Font.Gotham
	instructions.TextXAlignment = Enum.TextXAlignment.Left
	instructions.TextYAlignment = Enum.TextYAlignment.Top
	instructions.Parent = welcomeFrame

	-- Ready button
	local readyButton = Instance.new("TextButton")
	readyButton.Size = UDim2.new(0, 200, 0, 50)
	readyButton.Position = UDim2.new(0.5, -100, 1, -70)
	readyButton.Text = "I'm Ready!"
	readyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	readyButton.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
	readyButton.BorderSizePixel = 0
	readyButton.TextScaled = true
	readyButton.Font = Enum.Font.GothamBold
	readyButton.Parent = welcomeFrame

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 10)
	buttonCorner.Parent = readyButton

	-- Ready button click
	readyButton.MouseButton1Click:Connect(function()
		-- Fire ready event
		local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
		remoteEvents.PlayerReady:FireServer()

		-- Update button
		readyButton.Text = "Waiting for opponent..."
		readyButton.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
		readyButton.Active = false

		-- Close after short delay
		task.wait(2)
		welcomeGui:Destroy()
	end)
end

-- Show welcome screen
if not Config.Debug.Enabled then
	ShowWelcome()
end
