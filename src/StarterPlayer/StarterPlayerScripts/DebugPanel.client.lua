-- À SUPPRIMER AVANT TOUTE OUVERTURE AU PUBLIC
--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local DebugAddXP = remotesFolder:WaitForChild("DebugAddXP") :: RemoteEvent
local DebugResetPlayer = remotesFolder:WaitForChild("DebugResetPlayer") :: RemoteEvent

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 44, 0, 44)
button.Position = UDim2.new(0, 0, 0.5, -22)
button.Text = "DEBUG"
button.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 220, 0, 120)
panel.Position = UDim2.new(0, 50, 0.5, -60)
panel.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
panel.Visible = false
panel.Parent = playerGui

local xpBtn = Instance.new("TextButton")
xpBtn.Size = UDim2.new(1, -10, 0, 30)
xpBtn.Position = UDim2.new(0, 5, 0, 5)
xpBtn.Text = "+50 XP"
xpBtn.Parent = panel

local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.new(1, -10, 0, 30)
nameBox.Position = UDim2.new(0, 5, 0, 40)
nameBox.PlaceholderText = "Nom joueur (vide = vous)"
nameBox.Parent = panel

local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(1, -10, 0, 30)
resetBtn.Position = UDim2.new(0, 5, 0, 75)
resetBtn.Text = "RESET JOUEUR"
resetBtn.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -10, 0, 20)
status.Position = UDim2.new(0, 5, 0, 105)
status.Text = ""
status.TextColor3 = Color3.fromRGB(255, 255, 255)
status.BackgroundTransparency = 1
status.Parent = panel

button.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
end)

xpBtn.MouseButton1Click:Connect(function()
	DebugAddXP:FireServer()
end)
resetBtn.MouseButton1Click:Connect(function()
	DebugResetPlayer:FireServer(nameBox.Text)
end)

DebugAddXP.OnClientEvent:Connect(function(msg)
	status.Text = msg
end)
DebugResetPlayer.OnClientEvent:Connect(function(msg)
	status.Text = msg
end)
