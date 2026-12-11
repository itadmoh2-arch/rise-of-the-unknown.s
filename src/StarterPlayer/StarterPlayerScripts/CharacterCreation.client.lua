--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local SelectRace = remotesFolder:WaitForChild("SelectRace") :: RemoteFunction
local SelectClass = remotesFolder:WaitForChild("SelectClass") :: RemoteFunction
local GetPlayerData = remotesFolder:WaitForChild("GetPlayerData") :: RemoteFunction

local RACES = { "Human", "Elf", "Dwarf", "Demon", "Beastman", "Celestial" }
local CLASSES = { "Warrior", "Mage", "Assassin", "Archer", "Paladin" }
local RACE_INFO = {
	Human = "Polyvalent, bonus équilibrés.",
	Elf = "Agilité et mana.",
	Dwarf = "Défense et endurance.",
	Demon = "Puissance offensive.",
	Beastman = "Vitesse et coups critiques.",
	Celestial = "Magie et soutien.",
}
local CLASS_INFO = {
	Warrior = "Épée, force et défense.",
	Mage = "Bâton magique, sorts.",
	Assassin = "Dagues, vitesse.",
	Archer = "Arc, précision.",
	Paladin = "Épée et bouclier, soins.",
}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CharacterCreation"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.92, 0, 0.85, 0)
frame.Position = UDim2.new(0.04, 0, 0.075, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "Character Creation"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.BackgroundTransparency = 1
title.Parent = frame

-- Race carousel
local raceIndex = 1
local raceLocked = false
local classLocked = false
local raceLabel = Instance.new("TextLabel")
raceLabel.Size = UDim2.new(1, -20, 0, 30)
raceLabel.Position = UDim2.new(0, 10, 0, 50)
raceLabel.Text = "Race: " .. RACES[raceIndex] .. " - " .. RACE_INFO[RACES[raceIndex]]
raceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
raceLabel.Font = Enum.Font.GothamBold
raceLabel.TextSize = 18
raceLabel.BackgroundTransparency = 1
raceLabel.Parent = frame

local leftRace = Instance.new("TextButton")
leftRace.Size = UDim2.new(0, 40, 0, 40)
leftRace.Position = UDim2.new(0, 10, 0, 85)
leftRace.Text = "<"
leftRace.Parent = frame

local rightRace = Instance.new("TextButton")
rightRace.Size = UDim2.new(0, 40, 0, 40)
rightRace.Position = UDim2.new(1, -50, 0, 85)
rightRace.Text = ">"
rightRace.Parent = frame

leftRace.MouseButton1Click:Connect(function()
	raceIndex = math.max(1, raceIndex - 1)
	raceLabel.Text = "Race: " .. RACES[raceIndex] .. " - " .. RACE_INFO[RACES[raceIndex]]
end)
rightRace.MouseButton1Click:Connect(function()
	raceIndex = math.min(#RACES, raceIndex + 1)
	raceLabel.Text = "Race: " .. RACES[raceIndex] .. " - " .. RACE_INFO[RACES[raceIndex]]
end)

local confirmRace = Instance.new("TextButton")
confirmRace.Size = UDim2.new(0, 160, 0, 40)
confirmRace.Position = UDim2.new(0.5, -80, 0, 140)
confirmRace.Text = "Confirm Race"
confirmRace.BackgroundColor3 = Color3.fromRGB(60, 180, 90)
confirmRace.TextColor3 = Color3.fromRGB(255, 255, 255)
confirmRace.Parent = frame

-- Class carousel
local classIndex = 1
local classLabel = Instance.new("TextLabel")
classLabel.Size = UDim2.new(1, -20, 0, 30)
classLabel.Position = UDim2.new(0, 10, 0, 200)
classLabel.Text = "Class: " .. CLASSES[classIndex] .. " - " .. CLASS_INFO[CLASSES[classIndex]]
classLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
classLabel.Font = Enum.Font.GothamBold
classLabel.TextSize = 18
classLabel.BackgroundTransparency = 1
classLabel.Parent = frame

local leftClass = Instance.new("TextButton")
leftClass.Size = UDim2.new(0, 40, 0, 40)
leftClass.Position = UDim2.new(0, 10, 0, 235)
leftClass.Text = "<"
leftClass.Parent = frame

local rightClass = Instance.new("TextButton")
rightClass.Size = UDim2.new(0, 40, 0, 40)
rightClass.Position = UDim2.new(1, -50, 0, 235)
rightClass.Text = ">"
rightClass.Parent = frame

leftClass.MouseButton1Click:Connect(function()
	classIndex = math.max(1, classIndex - 1)
	classLabel.Text = "Class: " .. CLASSES[classIndex] .. " - " .. CLASS_INFO[CLASSES[classIndex]]
end)
rightClass.MouseButton1Click:Connect(function()
	classIndex = math.min(#CLASSES, classIndex + 1)
	classLabel.Text = "Class: " .. CLASSES[classIndex] .. " - " .. CLASS_INFO[CLASSES[classIndex]]
end)

local confirmClass = Instance.new("TextButton")
confirmClass.Size = UDim2.new(0, 160, 0, 40)
confirmClass.Position = UDim2.new(0.5, -80, 0, 290)
confirmClass.Text = "Confirm Class"
confirmClass.BackgroundColor3 = Color3.fromRGB(60, 180, 90)
confirmClass.TextColor3 = Color3.fromRGB(255, 255, 255)
confirmClass.Parent = frame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 20)
statusLabel.Position = UDim2.new(0, 10, 1, -25)
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
statusLabel.BackgroundTransparency = 1
statusLabel.Parent = frame
confirmRace.MouseButton1Click:Connect(function()
	if raceLocked then return end
	raceLocked = true
	confirmRace.Active = false
	confirmRace.Text = "..."
	local ok, res = pcall(function() return SelectRace:InvokeServer(RACES[raceIndex]) end)
	confirmRace.Active = true
	if ok and res == true then
		confirmRace.Text = "Race OK"
		classLabel.Visible = true
		leftClass.Visible = true
		rightClass.Visible = true
		confirmClass.Visible = true
	else
		confirmRace.Text = "Confirm Race"
		statusLabel.Text = "Race failed: " .. tostring(res)
		raceLocked = false
	end
end)

classLabel.Visible = false
leftClass.Visible = false
rightClass.Visible = false
confirmClass.Visible = false

confirmClass.MouseButton1Click:Connect(function()
	if classLocked then return end
	classLocked = true
	confirmClass.Active = false
	confirmClass.Text = "..."
	local ok, res = pcall(function() return SelectClass:InvokeServer(CLASSES[classIndex]) end)
	confirmClass.Active = true
	if ok and res == true then
		screenGui:Destroy()
		local mainMenu = player.PlayerGui:FindFirstChild("MainMenu")
		if mainMenu then mainMenu:Destroy() end
	else
		confirmClass.Text = "Confirm Class"
		statusLabel.Text = "Class failed: " .. tostring(res)
		classLocked = false
	end
end)

-- Auto-show only if needed
task.spawn(function()
	if player.PlayerGui:FindFirstChild("CharacterCreation") and screenGui ~= nil then
		-- already exists
	end
	local attempts = 0
	while attempts < 50 do
		local ok, data = pcall(function() return GetPlayerData:InvokeServer() end)
		if ok and type(data) == "table" then
			if data.Race and data.Class and not _G.OpenCharacterCreation then
				screenGui:Destroy()
				return
			end
			break
		end
		attempts += 1
		task.wait(0.2)
	end
end)
