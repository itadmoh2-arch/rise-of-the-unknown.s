--!strict
-- GameConfig.lua
-- Central configuration for RISE OF THE UNKNOWN foundations.

local GameConfig = {}

GameConfig.RespecGemCost = 500
GameConfig.StartingLevel = 1
GameConfig.AttributePointsPerLevel = 1

GameConfig.MaxLevel = 100
GameConfig.Classes = { "Warrior", "Archer", "Mage", "Assassin", "Paladin" }

GameConfig.Attributes = { "Strength", "Agility", "Intelligence", "Vitality", "Spirit" }

GameConfig.XP = {
	Base = 100,
	Exponent = 1.5,
}

function GameConfig.XPForLevel(level: number): number
	if level < 1 then
		level = 1
	end
	return math.floor(GameConfig.XP.Base * (level ^ GameConfig.XP.Exponent))
end

function GameConfig.TotalXPForLevel(level: number): number
	local total = 0
	for l = 1, level - 1 do
		total += GameConfig.XPForLevel(l)
	end
	return total
end

GameConfig.StartingStats = {
	Warrior = { Strength = 5, Agility = 2, Intelligence = 1, Vitality = 5, Spirit = 2 },
	Archer = { Strength = 2, Agility = 5, Intelligence = 2, Vitality = 3, Spirit = 3 },
	Mage = { Strength = 1, Agility = 2, Intelligence = 5, Vitality = 2, Spirit = 5 },
	Assassin = { Strength = 2, Agility = 5, Intelligence = 1, Vitality = 2, Spirit = 2 },
	Paladin = { Strength = 4, Agility = 1, Intelligence = 2, Vitality = 5, Spirit = 3 },
}

GameConfig.DataStoreName = "RiseOfTheUnknown_PlayerData_v1"

GameConfig.Remotes = {
	SelectRace = "SelectRace",
	SelectClass = "SelectClass",
	Respec = "Respec",
	AllocateStat = "AllocateStat",
	GetPlayerData = "GetPlayerData",
	Attack = "Attack",
	UseSkill = "UseSkill",
	DebugAddXP = "DebugAddXP",
	DebugResetPlayer = "DebugResetPlayer",
	CurrencyChanged = "CurrencyChanged",
	StatsChanged = "StatsChanged",
}

GameConfig.Skills = {
	Warrior = { "PowerStrike" },
	Mage = { "Fireball" },
	Assassin = { "QuickStrike" },
	Archer = { "PreciseShot" },
	Paladin = { "HolyHeal" },
}

GameConfig.BaseAttribute = 100

GameConfig.RaceInfo = {
	Human = { Display = "Human", Description = "Polyvalent.", Passive = "Adaptation", Bonus = { Strength = 5, Agility = 5, Intelligence = 5, Vitality = 5, Spirit = 5 } },
	Elf = { Display = "Elf", Description = "Agilité et mana.", Passive = "Elven Grace", Bonus = { Strength = -5, Agility = 20, Intelligence = 15, Vitality = -5, Spirit = 10 } },
	Dwarf = { Display = "Dwarf", Description = "Défense et endurance.", Passive = "Stone Skin", Bonus = { Strength = 15, Agility = -10, Intelligence = 0, Vitality = 25, Spirit = -5 } },
	Demon = { Display = "Demon", Description = "Puissance offensive.", Passive = "Demonic Rage", Bonus = { Strength = 20, Agility = 10, Intelligence = 15, Vitality = -10, Spirit = -5 } },
	Beastman = { Display = "Beastman", Description = "Vitesse et coups critiques.", Passive = "Wild Instinct", Bonus = { Strength = 15, Agility = 20, Intelligence = -10, Vitality = 10, Spirit = -5 } },
	Celestial = { Display = "Celestial", Description = "Magie et soutien.", Passive = "Blessing", Bonus = { Strength = 5, Agility = 10, Intelligence = 20, Vitality = 10, Spirit = 20 } },
}

GameConfig.ClassInfo = {
	Warrior = { Display = "Warrior", Description = "Force et défense.", Bonus = { Strength = 20, Agility = 5, Intelligence = -10, Vitality = 15, Spirit = -5 } },
	Mage = { Display = "Mage", Description = "Magie.", Bonus = { Strength = -15, Agility = 5, Intelligence = 25, Vitality = -5, Spirit = 20 } },
	Assassin = { Display = "Assassin", Description = "Vitesse.", Bonus = { Strength = 10, Agility = 25, Intelligence = -5, Vitality = -10, Spirit = 0 } },
	Archer = { Display = "Archer", Description = "Précision.", Bonus = { Strength = 10, Agility = 20, Intelligence = 5, Vitality = 0, Spirit = 5 } },
	Paladin = { Display = "Paladin", Description = "Protection.", Bonus = { Strength = 10, Agility = -5, Intelligence = 10, Vitality = 20, Spirit = 15 } },
}

GameConfig.RaceBonuses = {
	Human = { Strength = 1, Agility = 1, Intelligence = 1, Vitality = 1, Spirit = 1 },
	Elf = { Strength = 0, Agility = 2, Intelligence = 1, Vitality = 0, Spirit = 2 },
	Dwarf = { Strength = 2, Agility = 0, Intelligence = 0, Vitality = 2, Spirit = 1 },
	Demon = { Strength = 2, Agility = 1, Intelligence = 1, Vitality = 0, Spirit = 2 },
	Beastman = { Strength = 1, Agility = 2, Intelligence = 0, Vitality = 1, Spirit = 0 },
	Celestial = { Strength = 0, Agility = 0, Intelligence = 2, Vitality = 1, Spirit = 3 },
}

function GameConfig.IsValidRace(race: any): boolean
	for _, r in ipairs(GameConfig.Races) do
		if r == race then
			return true
		end
	end
	return false
end
function GameConfig.DefaultProfile(className: string?): { [string]: any }
	local profile = {
		Version = 1,
		Class = className,
		Level = GameConfig.StartingLevel,
		XP = 0,
		AttributePoints = 0,
		Attributes = nil :: { [string]: number }?,
		Gold = 0,
		Gems = 0,
		Mana = 50,
		Inventory = {},
		CreatedAt = os.time(),
		UpdatedAt = os.time(),
	}
	if className and GameConfig.StartingStats[className] then
		local stats = {}
		for attr, value in pairs(GameConfig.StartingStats[className]) do
			stats[attr] = value
		end
		profile.Attributes = stats
	end
	return profile
end

function GameConfig.IsValidClass(className: any): boolean
	for _, c in ipairs(GameConfig.Classes) do
		if c == className then
			return true
		end
	end
	return false
end

function GameConfig.IsValidAttribute(attr: any): boolean
	for _, a in ipairs(GameConfig.Attributes) do
		if a == attr then
			return true
		end
	end
	return false
end

return GameConfig
