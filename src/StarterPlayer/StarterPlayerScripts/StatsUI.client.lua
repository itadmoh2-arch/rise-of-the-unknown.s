--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local AllocateStat = remotesFolder:WaitForChild("AllocateStat") :: RemoteEvent
local GetPlayerData = remotesFolder:WaitForChild("GetPlayerData") :: RemoteFunction

local ATTRS = { "Strength", "Agility", "Intelligence", "Vitality", "Spirit" }

local gui: ScreenGui? = nil

local function createUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "StatsUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 260, 0, 220)
	frame.Position = UDim2.new(1, -270, 0, 10)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	frame.Parent = screenGui

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 24)
	title.Text = "Attributs"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 16
	title.BackgroundTransparency = 1
	title.Parent = frame

	local y = 30
	for _, attr in ipairs(ATTRS) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -10, 0, 28)
		btn.Position = UDim2.new(0, 5, 0, y)
		btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.Gotham
		btn.TextSize = 14
		btn.Text = attr .. " (+)"
		btn.Parent = frame
		btn.MouseButton1Click:Connect(function()
			AllocateStat:FireServer(attr)
		end)
		y += 34
	end

	local respec = Instance.new("TextButton")
	respec.Size = UDim2.new(1, -10, 0, 28)
	respec.Position = UDim2.new(0, 5, 0, y)
	respec.BackgroundColor3 = Color3.fromRGB(120, 60, 60)
	respec.TextColor3 = Color3.fromRGB(255, 255, 255)
	respec.Font = Enum.Font.GothamBold
	respec.TextSize = 14
	respec.Text = "Respec (gemmes)"
	respec.Parent = frame
	respec.MouseButton1Click:Connect(function()
		local RespecRemote = remotesFolder:WaitForChild("Respec") :: RemoteFunction
		pcall(function() RespecRemote:InvokeServer() end)
	end)
end

task.spawn(function()
	task.wait(2)
	createUI()
end)
