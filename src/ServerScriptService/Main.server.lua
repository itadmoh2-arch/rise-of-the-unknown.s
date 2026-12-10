--!strict
-- Main.server.lua
-- Server bootstrap for RISE OF THE UNKNOWN foundations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerDataService = require(script.Parent.Services.PlayerDataService)
local StatService = require(script.Parent.Services.StatService)
local CurrencyService = require(script.Parent.Services.CurrencyService)

local _, remotes = Remotes.Init(GameConfig.Remotes)

local AllocateStatRemote = remotes.AllocateStat :: RemoteEvent
local GetPlayerDataRemote = remotes.GetPlayerData :: RemoteFunction

-- Server-side profile cache keyed by UserId.
local profiles: { [number]: { [string]: any } } = {}

local function grantStartingWeapon(player: Player, className: string)
	local weaponName = "Sword"
	local size = Vector3.new(1, 1, 4)
	if className == "Archer" then
		weaponName = "Bow"
		size = Vector3.new(1, 1, 3)
	elseif className == "Mage" then
		weaponName = "MagicStaff"
		size = Vector3.new(1, 1, 4)
	end
	-- Avoid duplicate grants
	for _, container in ipairs({player.Backpack, player.Character}) do
		if container then
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("Tool") and child.Name == weaponName then
					return
				end
			end
		end
	end
	local tool = Instance.new("Tool")
	tool.Name = weaponName
	tool.RequiresHandle = true
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = size
	handle.Parent = tool
	tool.Parent = player.Backpack
end

local loadErrors: { [number]: boolean } = {}

local function loadOrCreateProfile(player: Player)
	local loaded, status = PlayerDataService.LoadProfile(player.UserId)
	if status == "error" then
		loadErrors[player.UserId] = true
		warn("[Main] Load failed for", player.Name, "- profile disabled")
		return
	end
	local profile
	if status == "ok" and loaded then
		profile = loaded
	else
		profile = GameConfig.DefaultProfile(nil)
	end
	if type(profile.Attributes) ~= "table" then
		profile.Attributes = {}
		for _, attr in ipairs(GameConfig.Attributes) do
			profile.Attributes[attr] = 0
		end
	end
	-- Coherence: ensure points non-negative
	if type(profile.AttributePoints) ~= "number" or profile.AttributePoints < 0 then
		profile.AttributePoints = 0
	end
	profiles[player.UserId] = profile
	PlayerDataService.SetCached(player.UserId, profile)
end

Players.PlayerAdded:Connect(function(player)
	loadOrCreateProfile(player)
end)


-- Single OnServerInvoke binding outside PlayerAdded to avoid duplicates.
GetPlayerDataRemote.OnServerInvoke = function(requestingPlayer: Player)
	local p = profiles[requestingPlayer.UserId]
	if not p then
		return nil
	end
	local copy = {}
	for k, v in pairs(p) do
		if type(v) == "table" then
			local t = {}
			for kk, vv in pairs(v) do t[kk] = vv end
			copy[k] = t
		else
			copy[k] = v
		end
	end
	return copy
end

local SelectClassRemote = remotes.SelectClass :: RemoteEvent

SelectClassRemote.OnServerEvent:Connect(function(player: Player, className: any)
	local profile = profiles[player.UserId]
	if not profile or loadErrors[player.UserId] then
		return
	end
	if type(className) ~= "string" then
		return
	end
	local ok, reason = StatService.SelectClass(profile, className)
	if not ok then
		warn("[Main] SelectClass rejected for", player.Name, reason)
		return
	end
	PlayerDataService.SetCached(player.UserId, profile)
		PlayerDataService.SaveProfile(player.UserId, profile)
		grantStartingWeapon(player, className)
		local statsChanged = remotes.StatsChanged
	if statsChanged then
		statsChanged:FireClient(player, profile.Attributes, profile.AttributePoints)
	end
end)

AllocateStatRemote.OnServerEvent:Connect(function(player: Player, attributeName: any)
	local profile = profiles[player.UserId]
	if not profile or loadErrors[player.UserId] then
		return
	end
	-- Server-side validation only.
	if type(attributeName) ~= "string" then
		return
	end
	local ok, reason = StatService.Allocate(profile, attributeName)
	if not ok then
		warn("[Main] AllocateStat rejected for", player.Name, reason)
		return
	end
	PlayerDataService.SetCached(player.UserId, profile)
	-- Notify client (client script would listen; optional).
	local statsChanged = remotes.StatsChanged
	if statsChanged then
		statsChanged:FireClient(player, profile.Attributes, profile.AttributePoints)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player.UserId]
	if profile and not loadErrors[player.UserId] then
		PlayerDataService.SaveProfile(player.UserId, profile)
	end
	profiles[player.UserId] = nil
	loadErrors[player.UserId] = nil
	PlayerDataService.ClearCache(player.UserId)
end)

-- Auto-save
PlayerDataService.StartAutoSave(function()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		table.insert(list, p)
	end
	return list
end, 120)

-- BindToClose
game:BindToClose(function()
	for userId, profile in pairs(profiles) do
		if loadErrors[userId] then
			continue
		end
		PlayerDataService.SaveProfile(userId, profile)
	end
end)

print("[Main] RISE OF THE UNKNOWN foundations loaded.")
