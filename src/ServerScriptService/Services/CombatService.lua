--!strict
local CombatService = {}

function CombatService.PhysicalDamage(attacker: { [string]: any }, defender: { [string]: any }): number
	local str = (attacker.Attributes and attacker.Attributes.Strength) or 0
	local def = (defender.Attributes and defender.Attributes.Vitality) or 0
	local dmg = math.max(1, str * 2 - def)
	return dmg
end

function CombatService.MagicalDamage(attacker: { [string]: any }, defender: { [string]: any }, power: number): number
	local intel = (attacker.Attributes and attacker.Attributes.Intelligence) or 0
	local def = (defender.Attributes and defender.Attributes.Spirit) or 0
	local dmg = math.max(1, (intel + (power or 0)) * 2 - def)
	return dmg
end

return CombatService
