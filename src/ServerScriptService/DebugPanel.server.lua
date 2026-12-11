-- À SUPPRIMER AVANT TOUTE OUVERTURE AU PUBLIC
--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerDataService = require(script.Parent.Services.PlayerDataService)
local StatService = require(script.Parent.Services.StatService)

local _, remotes = Remotes.Init(GameConfig.Remotes)
local DebugAddXP = remotes.DebugAddXP :: RemoteEvent
local DebugResetPlayer = remotes.DebugResetPlayer :: RemoteEvent

local allowedIds = {}
local ok, creatorId = pcall(function() return game.CreatorId end)
if ok and type(creatorId) == "number" then
	allowedIds[creatorId] = true
end
task.spawn(function()
	local ok2, id = pcall(function()
		return Players:GetUserIdFromNameAsync("minimum10an")
	end)
	if ok2 and type(id) == "number" then
		allowedIds[id] = true
	end
end)

local function isAllowed(player)
	return allowedIds[player.UserId] == true
end

local function resetProfile(profile)
	profile.Level = 1
	profile.XP = 0
	profile.AttributePoints = 0
	profile.Race = nil
	profile.Class = nil
	profile.Attributes = {}
	for _, attr in ipairs(GameConfig.Attributes) do
		profile.Attributes[attr] = 0
	end
	profile.Gold = 0
	profile.Gems = 0
	profile.Mana = 50
	profile.Inventory = {}
	profile.UpdatedAt = os.time()
end

DebugAddXP.OnServerEvent:Connect(function(player)
	if not isAllowed(player) then
		DebugAddXP:FireClient(player, "Non autorisé")
		return
	end
	local profile = nil
	-- access Main profile cache? Not available; reload
	local loaded, status = PlayerDataService.LoadProfile(player.UserId)
	if status ~= "ok" or not loaded then
		loaded = GameConfig.DefaultProfile(nil)
	end
	profile = loaded
	StatService.AddXP(profile, 50)
	PlayerDataService.SaveProfile(player.UserId, profile)
	player:SetAttribute("Level", profile.Level)
	player:SetAttribute("XP", profile.XP)
	player:SetAttribute("XPToNext", GameConfig.XPForLevel(profile.Level))
	player:SetAttribute("AttributePoints", profile.AttributePoints)
	DebugAddXP:FireClient(player, "XP +50")
end)

DebugResetPlayer.OnServerEvent:Connect(function(player, targetName)
	if not isAllowed(player) then
		DebugResetPlayer:FireClient(player, "Non autorisé")
		return
	end
	local target = player
	if type(targetName) == "string" and targetName ~= "" then
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Name == targetName then
				target = p
				break
			end
		end
		if target == player and targetName ~= player.Name then
			DebugResetPlayer:FireClient(player, "Joueur introuvable")
			return
		end
	end
	local profile = nil
	local loaded, status = PlayerDataService.LoadProfile(target.UserId)
	if status == "ok" and loaded then
		profile = loaded
	else
		profile = GameConfig.DefaultProfile(nil)
	end
	resetProfile(profile)
	PlayerDataService.SaveProfile(target.UserId, profile)
	target:SetAttribute("Level", 1)
	target:SetAttribute("XP", 0)
	target:SetAttribute("XPToNext", GameConfig.XPForLevel(1))
	target:SetAttribute("AttributePoints", 0)
	DebugResetPlayer:FireClient(player, "Profil de " .. target.Name .. " réinitialisé")
end)
