--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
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
	local ok, data = pcall(function() return GetPlayerData:InvokeServer() end)
	if ok and type(data) == "table" and data.Race and data.Class then
		screenGui:Destroy()
	else
		local cc = player.PlayerGui:FindFirstChild("CharacterCreation")
		if not cc then
			-- trigger by requiring? Instead just destroy menu and let CharacterCreation handle
		end
		screenGui:Destroy()
	end
end)
