--!strict
-- InventoryService.lua
local InventoryService = {}

local inventories: { [number]: { [string]: number } } = {}

function InventoryService.Get(userId: number): { [string]: number }
	if not inventories[userId] then
		inventories[userId] = {}
	end
	return inventories[userId]
end

function InventoryService.AddItem(userId: number, itemId: string, amount: number): boolean
	if type(itemId) ~= "string" or type(amount) ~= "number" or amount <= 0 then
		return false
	end
	local inv = InventoryService.Get(userId)
	inv[itemId] = (inv[itemId] or 0) + amount
	return true
end

function InventoryService.RemoveItem(userId: number, itemId: string, amount: number): boolean
	if type(itemId) ~= "string" or type(amount) ~= "number" or amount <= 0 then
		return false
	end
	local inv = InventoryService.Get(userId)
	if (inv[itemId] or 0) < amount then
		return false
	end
	inv[itemId] -= amount
	if inv[itemId] <= 0 then
		inv[itemId] = nil
	end
	return true
end

function InventoryService.Clear(userId: number)
	inventories[userId] = {}
end

return InventoryService
