-- À SUPPRIMER AVANT TOUTE OUVERTURE AU PUBLIC
--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local StatService = require(script.Parent.Services.StatService)
local PlayerDataService = require(script.Parent.Services.PlayerDataService)

Players.PlayerAdded:Connect(function(player)
	player.Chatted:Connect(function(msg)
		if player.UserId ~= game.CreatorId then return end
		local amount = tonumber(msg:match("^/xp%s+(%d+)$"))
		if not amount then return end
		local profile = nil
		-- profile cache not accessible here; reload
		local loaded, status = PlayerDataService.LoadProfile(player.UserId)
		if status ~= "ok" or not loaded then return end
		profile = loaded
		StatService.AddXP(profile, amount)
		PlayerDataService.SaveProfile(player.UserId, profile)
	end)
end)
