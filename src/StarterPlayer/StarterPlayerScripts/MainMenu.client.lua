--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local GetPlayerData = remotesFolder:WaitForChild("GetPlayerData") :: RemoteFunction

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MainMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 60)
title.Position = UDim2.new(0, 0, 0.1, 0)
title.Text = "RISE OF THE UNKNOWN"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 32
title.BackgroundTransparency = 1
title.Parent = screenGui

local playBtn = Instance.new("TextButton")
playBtn.Size = UDim2.new(0, 200, 0, 50)
playBtn.Position = UDim2.new(0.5, -100, 0.5, -25)
playBtn.Text = "PLAY"
playBtn.Font = Enum.Font.GothamBold
playBtn.TextSize = 20
playBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 90)
playBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
playBtn.Parent = screenGui

playBtn.MouseButton1Click:Connect(function()
	if playBtn.Active == false then return end
	playBtn.Active = false
	local ok, data = pcall(function() return GetPlayerData:InvokeServer() end)
	playBtn.Active = true
	if not ok or type(data) ~= "table" then
		playBtn.Text = "Retry"
		return
	end
	playBtn.Text = "PLAY"
	if data.Race and data.Class then
		screenGui:Destroy()
	else
		playerGui:SetAttribute("OpenCharacterCreation", true)
		screenGui:Destroy()
	end
end)
