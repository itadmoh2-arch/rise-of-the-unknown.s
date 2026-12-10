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

local function getProfile(player: Player): { [string]: any }?
	return profiles[player.UserId]
end

local function loadOrCreateProfile(player: Player)
	local className = player:GetAttribute("Class") -- optional; default nil
	local loaded = PlayerDataService.LoadProfile(player.UserId, function()
		return GameConfig.DefaultProfile(nil)
	end)
	local profile
	if loaded then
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

AllocateStatRemote.OnServerEvent:Connect(function(player: Player, attributeName: any)
	local profile = profiles[player.UserId]
	if not profile then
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
	if profile then
		PlayerDataService.SaveProfile(player.UserId, profile)
	end
	profiles[player.UserId] = nil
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
		PlayerDataService.SaveProfile(userId, profile)
	end
end)

print("[Main] RISE OF THE UNKNOWN foundations loaded.")
