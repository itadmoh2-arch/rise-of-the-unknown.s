--!strict
-- StatService.lua
-- Server-side attribute allocation with validation.

local StatService = {}

local GameConfig = require(game.ReplicatedStorage.Shared.GameConfig)

function StatService.ValidateAllocate(profile: { [string]: any }, attributeName: string): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "invalid_profile"
	end
	if not GameConfig.IsValidAttribute(attributeName) then
		return false, "invalid_attribute"
	end
	local points = profile.AttributePoints
	if type(points) ~= "number" or points < 1 then
		return false, "no_points"
	end
	local attrs = profile.Attributes
	if type(attrs) ~= "table" then
		return false, "invalid_attributes"
	end
	if type(attrs[attributeName]) ~= "number" then
		attrs[attributeName] = 0
	end
	return true, nil
end

function StatService.Allocate(profile: { [string]: any }, attributeName: string): (boolean, string?)
	local ok, reason = StatService.ValidateAllocate(profile, attributeName)
	if not ok then
		return false, reason
	end
	profile.Attributes[attributeName] += 1
	profile.AttributePoints -= 1
	profile.UpdatedAt = os.time()
	return true, nil
end

function StatService.AwardLevel(profile: { [string]: any }, amount: number?)
	if type(profile) ~= "table" then
		return
	end
	amount = amount or 1
	if type(amount) ~= "number" or amount <= 0 then
		return
	end
	profile.AttributePoints = (profile.AttributePoints or 0) + amount * GameConfig.AttributePointsPerLevel
	profile.UpdatedAt = os.time()
end

function StatService.AddXP(profile: { [string]: any }, xpAmount: number): number
	if type(profile) ~= "table" or type(xpAmount) ~= "number" or xpAmount <= 0 then
		return 0
	end
	profile.XP = (profile.XP or 0) + xpAmount
	local leveled = 0
	while profile.Level < GameConfig.MaxLevel do
		local needed = GameConfig.XPForLevel(profile.Level)
		if profile.XP >= needed then
			profile.XP -= needed
			profile.Level += 1
			StatService.AwardLevel(profile, 1)
			leveled += 1
		else
			break
		end
	end
	if profile.Level >= GameConfig.MaxLevel then
		profile.XP = 0
	end
	profile.UpdatedAt = os.time()
	return leveled
end

function StatService.SelectRace(profile: { [string]: any }, raceName: string): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "invalid_profile"
	end
	if profile.Race ~= nil then
		return false, "race_already_set"
	end
	if not GameConfig.IsValidRace(raceName) then
		return false, "invalid_race"
	end
	profile.Race = raceName
	profile.UpdatedAt = os.time()
	return true, nil
end
function StatService.SelectClass(profile: { [string]: any }, className: string): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "invalid_profile"
	end
	if profile.Class ~= nil then
		return false, "class_already_set"
	end
	if not GameConfig.IsValidClass(className) then
		return false, "invalid_class"
	end
	profile.Class = className
	local stats = GameConfig.StartingStats[className]
	local attrs = {}
	for _, attr in ipairs(GameConfig.Attributes) do
		attrs[attr] = (stats and stats[attr]) or 0
	end
	-- Apply race bonuses
	local race = profile.Race
	if race and GameConfig.RaceBonuses[race] then
		for attr, bonus in pairs(GameConfig.RaceBonuses[race]) do
			attrs[attr] = (attrs[attr] or 0) + bonus
		end
	end
	profile.Attributes = attrs
	profile.Level = GameConfig.StartingLevel
	profile.XP = 0
	profile.AttributePoints = 0
	profile.UpdatedAt = os.time()
	return true, nil
end

function StatService.Respec(profile: { [string]: any }): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "invalid_profile"
	end
	if type(profile.Class) ~= "string" then
		return false, "no_class"
	end
	local stats = GameConfig.StartingStats[profile.Class]
	local attrs = {}
	for _, attr in ipairs(GameConfig.Attributes) do
		attrs[attr] = (stats and stats[attr]) or 0
	end
	if profile.Race and GameConfig.RaceBonuses[profile.Race] then
		for attr, bonus in pairs(GameConfig.RaceBonuses[profile.Race]) do
			attrs[attr] = (attrs[attr] or 0) + bonus
		end
	end
	profile.Attributes = attrs
	profile.AttributePoints = (profile.Level or 1) - 1
	if profile.AttributePoints < 0 then
		profile.AttributePoints = 0
	end
	profile.UpdatedAt = os.time()
	return true, nil
end

return StatService
