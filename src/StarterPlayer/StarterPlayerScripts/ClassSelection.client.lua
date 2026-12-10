--!strict
-- ClassSelection.client.lua
-- Client-side class selection UI. Server validates the choice.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local SelectClass = remotesFolder:WaitForChild("SelectClass") :: RemoteFunction
local GetPlayerData = remotesFolder:WaitForChild("GetPlayerData") :: RemoteFunction
local StatsChanged = remotesFolder:WaitForChild("StatsChanged") :: RemoteEvent

local CLASS_INFO = {
	{
		Name = "Warrior",
		Display = "Guerrier",
		Description = "Combattant au corps a corps. Dégâts physiques et résistance élevés.",
		Weapon = "Épée",
		Stats = "Force et Vitalité",
	},
	{
		Name = "Archer",
		Display = "Archer",
		Description = "Attaques à distance précises. Flèches améliorables plus tard.",
		Weapon = "Arc",
		Stats = "Agilité",
	},
	{
		Name = "Mage",
		Display = "Mage",
		Description = "Maîtrise de la magie et des sorts. Puissance magique élevée.",
		Weapon = "Bâton magique",
		Stats = "Intelligence et Esprit",
	},
}

local selectedClass: string? = nil
local gui: ScreenGui? = nil

local function createUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ClassSelectionGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Name = "MainFrame"
	frame.Size = UDim2.new(0.9, 0, 0.8, 0)
	frame.Position = UDim2.new(0.05, 0, 0.1, 0)
	frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	frame.BorderSizePixel = 0
	frame.Parent = screenGui

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 40)
	title.Text = "Choisissez votre classe"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 22
	title.BackgroundTransparency = 1
	title.Parent = frame

	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -20, 0, 260)
	container.Position = UDim2.new(0, 10, 0, 50)
	container.BackgroundTransparency = 1
	container.Parent = frame

	local buttons = {}
	for i, info in ipairs(CLASS_INFO) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 78)
		btn.Position = UDim2.new(0, 0, 0, (i - 1) * 86)
		btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.Gotham
		btn.TextSize = 14
		btn.Text = info.Display .. " - " .. info.Weapon .. "\n" .. info.Description .. "\nStats: " .. info.Stats
		btn.TextWrapped = true
		btn.Parent = container

		btn.MouseButton1Click:Connect(function()
			selectedClass = info.Name
			for _, b in ipairs(buttons) do
				b.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
			end
			btn.BackgroundColor3 = Color3.fromRGB(70, 120, 200)
		end)
		table.insert(buttons, btn)
	end

	local confirm = Instance.new("TextButton")
	confirm.Size = UDim2.new(0, 200, 0, 44)
	confirm.Position = UDim2.new(0.5, -100, 1, -60)
	confirm.BackgroundColor3 = Color3.fromRGB(60, 180, 90)
	confirm.TextColor3 = Color3.fromRGB(255, 255, 255)
	confirm.Font = Enum.Font.GothamBold
	confirm.TextSize = 18
	confirm.Text = "Confirmer"
	confirm.Parent = frame

	confirm.MouseButton1Click:Connect(function()
		if not selectedClass then
			return
		end
		local ok, result = pcall(function()
			return SelectClass:InvokeServer(selectedClass)
		end)
		if ok and result == true then
			if gui then
				gui:Destroy()
				gui = nil
			end
		else
			warn("[ClassSelection] Selection failed:", result)
		end
	end)

	gui = screenGui
end

local function hasClass(): boolean
	local ok, data = pcall(function()
		return GetPlayerData:InvokeServer()
	end)
	if not ok or type(data) ~= "table" then
		return false
	end
	return data.Class ~= nil
end

-- Hide UI when server confirms stats update
StatsChanged.OnClientEvent:Connect(function()
	if gui then
		gui:Destroy()
		gui = nil
	end
end)

-- Init
task.spawn(function()
	local attempts = 0
	while attempts < 50 do
		local ok, data = pcall(function()
			return GetPlayerData:InvokeServer()
		end)
		if ok and type(data) == "table" then
			if data.Race == nil then
				return
			end
			if data.Class ~= nil then
				return
			end
			createUI()
			return
		end
		attempts += 1
		task.wait(0.2)
	end
end)
