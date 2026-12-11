-- tests/attribute_calc_test.lua
-- Simple manual test (not executed here; no Lua interpreter available)

local function calc(base, invested, raceBonus, classBonus)
	local total = (raceBonus + classBonus) / 100
	return math.floor((base + invested) * (1 + total) + 0.5)
end

assert(calc(100, 0, 5, 20) == 125)
assert(calc(100, 0, -5, 25) == 120)
assert(calc(100, 0, 5, 15) == 120)

print("OK")
