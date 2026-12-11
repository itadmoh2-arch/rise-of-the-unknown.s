--!strict
-- AttributeCalculator.lua
-- Shared calculator for final attribute values.

local GameConfig = require(script.Parent.GameConfig)

local AttributeCalculator = {}

function AttributeCalculator.Calculate(base: number?, invested: number?, raceBonus: number?, classBonus: number?): { base: number, invested: number, raceBonus: number, classBonus: number, final: number }
	base = base or GameConfig.BaseAttribute
	invested = invested or 0
	raceBonus = raceBonus or 0
	classBonus = classBonus or 0
	local totalBonus = (raceBonus + classBonus) / 100
	local final = math.floor((base + invested) * (1 + totalBonus) + 0.5)
	return {
		base = base,
		invested = invested,
		raceBonus = raceBonus,
		classBonus = classBonus,
		final = final,
	}
end

function AttributeCalculator.ForProfile(profile: { [string]: any }): { [string]: any }
	local result = {}
	local race = profile.Race
	local class = profile.Class
	local attrs = profile.Attributes or {}
	local raceInfo = race and GameConfig.RaceInfo[race]
	local classInfo = class and GameConfig.ClassInfo[class]
	for _, attr in ipairs(GameConfig.Attributes) do
		local invested = attrs[attr] or 0
		local rb = raceInfo and raceInfo.Bonus and raceInfo.Bonus[attr] or 0
		local cb = classInfo and classInfo.Bonus and classInfo.Bonus[attr] or 0
		result[attr] = AttributeCalculator.Calculate(GameConfig.BaseAttribute, invested, rb, cb)
	end
	return result
end

return AttributeCalculator
