--!strict
-- PlayerDataService.lua
-- Server-side persistence using DataStoreService.

local DataStoreService = game:GetService("DataStoreService")

local PlayerDataService = {}

local store = DataStoreService:GetDataStore("RiseOfTheUnknown_PlayerData_v1")

local cache: { [number]: { [string]: any } } = {}

local function deepCopy(t: { [string]: any }): { [string]: any }
	local out = {}
	for k, v in pairs(t) do
		if type(v) == "table" then
			out[k] = deepCopy(v)
		else
			out[k] = v
		end
	end
	return out
end

function PlayerDataService.LoadProfile(userId: number): ({ [string]: any }?, string)
	local key = "Player_" .. tostring(userId)
	local ok, data = pcall(function()
		return store:GetAsync(key)
	end)
	if not ok then
		warn("[PlayerDataService] GetAsync failed for", userId, data)
		return nil, "error"
	end
	if data == nil then
		return nil, "not_found"
	end
	if type(data) ~= "table" then
		warn("[PlayerDataService] Corrupt data for", userId)
		return nil, "error"
	end
	cache[userId] = data
	return deepCopy(data), "ok"
end

function PlayerDataService.SaveProfile(userId: number, profile: { [string]: any }): boolean
	if type(profile) ~= "table" then
		return false
	end
	profile.UpdatedAt = os.time()
	local key = "Player_" .. tostring(userId)
	local ok, err = pcall(function()
		store:UpdateAsync(key, function(_old)
			return profile
		end)
	end)
	if not ok then
		warn("[PlayerDataService] UpdateAsync failed for", userId, err)
		return false
	end
	cache[userId] = deepCopy(profile)
	return true
end

function PlayerDataService.GetCached(userId: number): { [string]: any }?
	local c = cache[userId]
	if c then
		return deepCopy(c)
	end
	return nil
end

function PlayerDataService.SetCached(userId: number, profile: { [string]: any })
	cache[userId] = deepCopy(profile)
end

function PlayerDataService.ClearCache(userId: number)
	cache[userId] = nil
end

-- Auto-save loop helper (called by Main)
function PlayerDataService.StartAutoSave(getPlayers, interval: number)
	task.spawn(function()
		while true do
			task.wait(interval or 120)
			for _, player in ipairs(getPlayers()) do
				local profile = cache[player.UserId]
				if profile then
					PlayerDataService.SaveProfile(player.UserId, profile)
				end
			end
		end
	end)
end

return PlayerDataService
