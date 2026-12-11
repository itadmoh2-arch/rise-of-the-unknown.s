--!strict
-- Main.server.lua
-- Server bootstrap for RISE OF THE UNKNOWN foundations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local _, remotes = Remotes.Init(GameConfig.Remotes)

local function safeRequire(path)
	local ok, mod = pcall(require, path)
	if not ok then
		warn("[Main] Require failed:", path, mod)
		return nil
	end
	return mod
end

local PlayerDataService = safeRequire(script.Parent.Services.PlayerDataService)
local StatService = safeRequire(script.Parent.Services.StatService)
local InventoryService = safeRequire(script.Parent.Services.InventoryService)
local CombatService = safeRequire(script.Parent.Services.CombatService)
local CurrencyService = safeRequire(script.Parent.Services.CurrencyService)
local MonsterService = safeRequire(script.Parent.Services.MonsterService)

local AllocateStatRemote = remotes.AllocateStat :: RemoteEvent
local GetPlayerDataRemote = remotes.GetPlayerData :: RemoteFunction
local SelectRaceRemote = remotes.SelectRace :: RemoteFunction
local SelectClassRemote = remotes.SelectClass :: RemoteFunction
local RespecRemote = remotes.Respec :: RemoteFunction
local AttackRemote = remotes.Attack :: RemoteEvent
local UseSkillRemote = remotes.UseSkill :: RemoteEvent

-- Server-side profile cache keyed by UserId.
local profiles: { [number]: { [string]: any } } = {}
local loadErrors: { [number]: boolean } = {}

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

	local function ensureIn(container: Instance?)
		if not container then return end
		local exists = false
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("Tool") and child.Name == weaponName then
				exists = true
				break
			end
		end
		if not exists then
			local tool = Instance.new("Tool")
			tool.Name = weaponName
			tool.RequiresHandle = true
			local handle = Instance.new("Part")
			handle.Name = "Handle"
			handle.Size = size
			handle.Parent = tool
			tool.Parent = container
		end
	end

	ensureIn(player.Backpack)
	local starterGear = player:FindFirstChild("StarterGear")
	if not starterGear then
		starterGear = Instance.new("Folder")
		starterGear.Name = "StarterGear"
		starterGear.Parent = player
	end
	ensureIn(starterGear)
end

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
	if type(profile.AttributePoints) ~= "number" or profile.AttributePoints < 0 then
		profile.AttributePoints = 0
	end
	profiles[player.UserId] = profile
	PlayerDataService.SetCached(player.UserId, profile)
end

SelectRaceRemote.OnServerInvoke = function(player: Player, raceName: any): (boolean, string?)
	local profile = profiles[player.UserId]
	if not profile or loadErrors[player.UserId] then
		return false, "profile_unavailable"
	end
	if type(raceName) ~= "string" then
		return false, "invalid_race"
	end
	local copy = {}
	for k, v in pairs(profile) do
		if type(v) == "table" then
			local t = {}
			for kk, vv in pairs(v) do t[kk] = vv end
			copy[k] = t
		else
			copy[k] = v
		end
	end
	local ok, reason = StatService.SelectRace(copy, raceName)
	if not ok then
		return false, reason or "select_failed"
	end
	local saved = PlayerDataService.SaveProfile(player.UserId, copy)
	if not saved then
		return false, "save_failed"
	end
	profiles[player.UserId] = copy
	PlayerDataService.SetCached(player.UserId, copy)
	return true, nil
end

SelectClassRemote.OnServerInvoke = function(player: Player, className: any): (boolean, string?)
	local profile = profiles[player.UserId]
	if not profile or loadErrors[player.UserId] then
		return false, "profile_unavailable"
	end
	if type(className) ~= "string" then
		return false, "invalid_class"
	end
	-- Transactional: work on a copy
	local copy = {}
	for k, v in pairs(profile) do
		if type(v) == "table" then
			local t = {}
			for kk, vv in pairs(v) do t[kk] = vv end
			copy[k] = t
		else
			copy[k] = v
		end
	end
	local ok, reason = StatService.SelectClass(copy, className)
	if not ok then
		return false, reason or "select_failed"
	end
	local saved = PlayerDataService.SaveProfile(player.UserId, copy)
	if not saved then
		return false, "save_failed"
	end
	-- Success: replace in-memory profile
	profiles[player.UserId] = copy
	PlayerDataService.SetCached(player.UserId, copy)
	grantStartingWeapon(player, className)
	local statsChanged = remotes.StatsChanged
	if statsChanged then
		statsChanged:FireClient(player, copy.Attributes, copy.AttributePoints)
	end
	return true, nil
end

RespecRemote.OnServerInvoke = function(player: Player): (boolean, string?)
	local profile = profiles[player.UserId]
	if not profile or loadErrors[player.UserId] then
		return false, "profile_unavailable"
	end
	local cost = GameConfig.RespecGemCost
	if (profile.Gems or 0) < cost then
		return false, "insufficient_gems"
	end
	-- Transactional copy
	local copy = {}
	for k, v in pairs(profile) do
		if type(v) == "table" then
			local t = {}
			for kk, vv in pairs(v) do t[kk] = vv end
			copy[k] = t
		else
			copy[k] = v
		end
	end
	local ok, reason = StatService.Respec(copy)
	if not ok then
		return false, reason or "respec_failed"
	end
	copy.Gems -= cost
	local saved = PlayerDataService.SaveProfile(player.UserId, copy)
	if not saved then
		return false, "save_failed"
	end
	profiles[player.UserId] = copy
	PlayerDataService.SetCached(player.UserId, copy)
	local statsChanged = remotes.StatsChanged
	if statsChanged then
		statsChanged:FireClient(player, copy.Attributes, copy.AttributePoints)
	end
	return true, nil
end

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
	if not profile or loadErrors[player.UserId] then
		return
	end
	if type(attributeName) ~= "string" then
		return
	end
	local ok, reason = StatService.Allocate(profile, attributeName)
	if not ok then
		warn("[Main] AllocateStat rejected for", player.Name, reason)
		return
	end
	PlayerDataService.SetCached(player.UserId, profile)
	local statsChanged = remotes.StatsChanged
	if statsChanged then
		statsChanged:FireClient(player, profile.Attributes, profile.AttributePoints)
	end
end)

AttackRemote.OnServerEvent:Connect(function(player: Player, target: any)
	local profile = profiles[player.UserId]
	if not profile or loadErrors[player.UserId] then
		return
	end
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not hrp or not humanoid or humanoid.Health <= 0 then
		return
	end
	if typeof(target) ~= "Instance" or not target:IsA("Model") then
		return
	end
	local data = MonsterService.Get(target)
	if not data or data.Dead then
		return
	end
	local targetRoot = target.PrimaryPart
	if not targetRoot then
		return
	end
	if (hrp.Position - targetRoot.Position).Magnitude > 12 then
		return
	end
	-- cooldown
	local now = tick()
	if profile.LastAttack and now - profile.LastAttack < 0.8 then
		return
	end
	profile.LastAttack = now
	local dmg = CombatService.PhysicalDamage(profile, { Attributes = { Vitality = 0 } })
	local _, killed = MonsterService.Damage(target, dmg, player)
	if killed then
		StatService.AddXP(profile, data.RewardXP or 0)
		CurrencyService.AddGold(profile, data.RewardGold or 0)
		PlayerDataService.SetCached(player.UserId, profile)
		PlayerDataService.SaveProfile(player.UserId, profile)
		local statsChanged = remotes.StatsChanged
		if statsChanged then
			statsChanged:FireClient(player, profile.Attributes, profile.AttributePoints)
		end
	end
end)

UseSkillRemote.OnServerEvent:Connect(function(player: Player, skillName: any, target: any)
	local profile = profiles[player.UserId]
	if not profile or loadErrors[player.UserId] then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or humanoid.Health <= 0 or not hrp then
		return
	end
	if type(skillName) ~= "string" then
		return
	end
	local class = profile.Class
	if type(class) ~= "string" or not GameConfig.Skills[class] then
		return
	end
	local allowed = false
	for _, s in ipairs(GameConfig.Skills[class]) do
		if s == skillName then
			allowed = true
			break
		end
	end
	if not allowed then
		return
	end
	local isHeal = skillName == "HolyHeal"
	local targetHumanoid = nil
	local targetRoot = nil
	if isHeal then
		if target == nil then
			targetHumanoid = humanoid
			targetRoot = hrp
		elseif typeof(target) == "Instance" and target:IsA("Player") then
			if not target.Parent then
				return
			end
			local tchar = target.Character
			targetHumanoid = tchar and tchar:FindFirstChildOfClass("Humanoid")
			targetRoot = tchar and tchar:FindFirstChild("HumanoidRootPart")
		else
			return
		end
		if not targetHumanoid or not targetRoot then
			return
		end
		if (hrp.Position - targetRoot.Position).Magnitude > 12 then
			return
		end
	else
		if typeof(target) ~= "Instance" or not target:IsA("Model") then
			return
		end
		local data = MonsterService.Get(target)
		if not data or data.Dead then
			return
		end
		targetRoot = target.PrimaryPart
		if not targetRoot or (hrp.Position - targetRoot.Position).Magnitude > 12 then
			return
		end
	end
	if isHeal and targetHumanoid.Health >= targetHumanoid.MaxHealth then
		return
	end
	local now = tick()
	if profile.LastSkill and now - profile.LastSkill < 2 then
		return
	end
	-- mana check placeholder: require 10 mana (Spirit-based)
	if (profile.Mana or 0) < 10 then
		return
	end
	profile.LastSkill = now
	profile.Mana = (profile.Mana or 0) - 10
	if isHeal then
		local maxHp = targetHumanoid.MaxHealth
		targetHumanoid.Health = math.min(maxHp, targetHumanoid.Health + 25)
	else
		local data = MonsterService.Get(target)
		if data and not data.Dead then
			local dmg = CombatService.MagicalDamage(profile, { Attributes = { Spirit = 0 } }, 10)
			local _, killed = MonsterService.Damage(target, dmg, player)
			if killed then
				StatService.AddXP(profile, data.RewardXP or 0)
				CurrencyService.AddGold(profile, data.RewardGold or 0)
				PlayerDataService.SetCached(player.UserId, profile)
				PlayerDataService.SaveProfile(player.UserId, profile)
			end
		end
	end
end)

local function syncAttributes(player: Player, profile: { [string]: any })
	if not profile then return end
	player:SetAttribute("Level", profile.Level or 1)
	player:SetAttribute("XP", profile.XP or 0)
	local xpToNext = GameConfig.XPForLevel(profile.Level or 1)
	player:SetAttribute("XPToNext", xpToNext)
	player:SetAttribute("AttributePoints", profile.AttributePoints or 0)
end
Players.PlayerAdded:Connect(function(player)
	loadOrCreateProfile(player)
	local profile = profiles[player.UserId]
	if profile then
		syncAttributes(player, profile)
		if profile.Class then
			grantStartingWeapon(player, profile.Class)
		end
	end
	player.CharacterAdded:Connect(function()
		local p = profiles[player.UserId]
		if p and p.Class then
			grantStartingWeapon(player, p.Class)
		end
	end)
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

PlayerDataService.StartAutoSave(function()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		table.insert(list, p)
	end
	return list
end, 120)

game:BindToClose(function()
	for userId, profile in pairs(profiles) do
		if loadErrors[userId] then
			continue
		end
		PlayerDataService.SaveProfile(userId, profile)
	end
end)

-- Spawn starter monsters
MonsterService.Spawn("Goblin", 1, Vector3.new(20, 5, 20))
MonsterService.Spawn("Wolf", 2, Vector3.new(-20, 5, 10))
MonsterService.StartAI()
