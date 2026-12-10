--!strict
-- InventoryService.lua
local InventoryService = {}

function InventoryService.Get(profile: { [string]: any }): { [string]: number }
	if type(profile) ~= "table" then
		return {}
	end
	if type(profile.Inventory) ~= "table" then
		profile.Inventory = {}
	end
	return profile.Inventory
end

function InventoryService.AddItem(profile: { [string]: any }, itemId: string, amount: number): boolean
	if type(profile) ~= "table" or type(itemId) ~= "string" or type(amount) ~= "number" or amount <= 0 then
		return false
	end
	local inv = InventoryService.Get(profile)
	inv[itemId] = (inv[itemId] or 0) + amount
	return true
end

function InventoryService.RemoveItem(profile: { [string]: any }, itemId: string, amount: number): boolean
	if type(profile) ~= "table" or type(itemId) ~= "string" or type(amount) ~= "number" or amount <= 0 then
		return false
	end
	local inv = InventoryService.Get(profile)
	if (inv[itemId] or 0) < amount then
		return false
	end
	inv[itemId] -= amount
	if inv[itemId] <= 0 then
		inv[itemId] = nil
	end
	return true
end

return InventoryService
