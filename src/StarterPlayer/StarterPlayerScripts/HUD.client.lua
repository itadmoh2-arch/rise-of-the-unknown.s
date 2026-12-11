--!strict
-- HUD.client.lua
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then
	warn("[HUD] PlayerGui not found")
	return
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 80)
frame.Position = UDim2.new(0.5, -130, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
frame.Parent = screenGui

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(200, 60)
sizeConstraint.MaxSize = Vector2.new(320, 100)
sizeConstraint.Parent = frame

local levelLabel = Instance.new("TextLabel")
levelLabel.Size = UDim2.new(1, 0, 0, 20)
levelLabel.Text = "LV 1"
levelLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
levelLabel.Font = Enum.Font.GothamBold
levelLabel.TextSize = 14
levelLabel.BackgroundTransparency = 1
levelLabel.Parent = frame

local xpBarBg = Instance.new("Frame")
xpBarBg.Size = UDim2.new(1, -10, 0, 12)
xpBarBg.Position = UDim2.new(0, 5, 0, 24)
xpBarBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
xpBarBg.Parent = frame

local xpBar = Instance.new("Frame")
xpBar.Size = UDim2.new(0, 0, 1, 0)
xpBar.BackgroundColor3 = Color3.fromRGB(100, 180, 255)
xpBar.Parent = xpBarBg

local xpText = Instance.new("TextLabel")
xpText.Size = UDim2.new(1, 0, 1, 0)
xpText.Text = "0 / 0"
xpText.TextColor3 = Color3.fromRGB(255, 255, 255)
xpText.Font = Enum.Font.Gotham
xpText.TextSize = 12
xpText.BackgroundTransparency = 1
xpText.Parent = xpBarBg

local hpBarBg = Instance.new("Frame")
hpBarBg.Size = UDim2.new(1, -10, 0, 12)
hpBarBg.Position = UDim2.new(0, 5, 0, 40)
hpBarBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
hpBarBg.Parent = frame

local hpBar = Instance.new("Frame")
hpBar.Size = UDim2.new(1, 0, 1, 0)
hpBar.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
hpBar.Parent = hpBarBg

local hpText = Instance.new("TextLabel")
hpText.Size = UDim2.new(1, 0, 1, 0)
hpText.Text = "0 / 0"
hpText.TextColor3 = Color3.fromRGB(255, 255, 255)
hpText.Font = Enum.Font.Gotham
hpText.TextSize = 12
hpText.BackgroundTransparency = 1
hpText.Parent = hpBarBg

local pointsLabel = Instance.new("TextLabel")
pointsLabel.Size = UDim2.new(1, 0, 0, 16)
pointsLabel.Position = UDim2.new(0, 0, 0, 56)
pointsLabel.Text = "Points : 0"
pointsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
pointsLabel.Font = Enum.Font.Gotham
pointsLabel.TextSize = 12
pointsLabel.BackgroundTransparency = 1
pointsLabel.Parent = frame

local function updateFromAttributes()
	local level = player:GetAttribute("Level") or 1
	local xp = player:GetAttribute("XP") or 0
	local xpToNext = player:GetAttribute("XPToNext") or 1
	local points = player:GetAttribute("AttributePoints") or 0
	levelLabel.Text = "LV " .. tostring(level)
	xpText.Text = tostring(xp) .. " / " .. tostring(xpToNext)
	local ratio = 0
	if xpToNext > 0 then
		ratio = math.clamp(xp / xpToNext, 0, 1)
	end
	xpBar.Size = UDim2.new(ratio, 0, 1, 0)
	pointsLabel.Text = "Points : " .. tostring(points)
end

-- Wait for attributes with timeout
local waited = 0
while waited < 10 and player:GetAttribute("Level") == nil do
	task.wait(0.2)
	waited += 0.2
end
if player:GetAttribute("Level") == nil then
	warn("[HUD] Profile data not available")
end

updateFromAttributes()
for _, attr in ipairs({ "Level", "XP", "XPToNext", "AttributePoints" }) do
	player:GetAttributeChangedSignal(attr):Connect(updateFromAttributes)
end

-- HP updates
local function bindHumanoid(humanoid)
	if not humanoid then return end
	local function updateHp()
		hpText.Text = math.floor(humanoid.Health) .. " / " .. math.floor(humanoid.MaxHealth)
		local ratio = 0
		if humanoid.MaxHealth > 0 then
			ratio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
		end
		hpBar.Size = UDim2.new(ratio, 0, 1, 0)
	end
	humanoid.HealthChanged:Connect(updateHp)
	humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHp)
	updateHp()
end

if player.Character then
	local hum = player.Character:FindFirstChildOfClass("Humanoid")
	bindHumanoid(hum)
end
player.CharacterAdded:Connect(function(char)
	local hum = char:WaitForChild("Humanoid", 5)
	bindHumanoid(hum)
end)
