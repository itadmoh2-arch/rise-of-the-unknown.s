--!strict
-- CurrencyService.lua
-- Server-side currency operations with validation.

local CurrencyService = {}

function CurrencyService.ValidateAmount(amount: any): boolean
	return type(amount) == "number" and amount > 0 and amount == math.floor(amount)
end

function CurrencyService.AddGold(profile: { [string]: any }, amount: number): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "invalid_profile"
	end
	if not CurrencyService.ValidateAmount(amount) then
		return false, "invalid_amount"
	end
	profile.Gold = (profile.Gold or 0) + amount
	profile.UpdatedAt = os.time()
	return true, nil
end

function CurrencyService.RemoveGold(profile: { [string]: any }, amount: number): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "invalid_profile"
	end
	if not CurrencyService.ValidateAmount(amount) then
		return false, "invalid_amount"
	end
	if (profile.Gold or 0) < amount then
		return false, "insufficient_funds"
	end
	profile.Gold -= amount
	profile.UpdatedAt = os.time()
	return true, nil
end

function CurrencyService.AddGems(profile: { [string]: any }, amount: number): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "invalid_profile"
	end
	if not CurrencyService.ValidateAmount(amount) then
		return false, "invalid_amount"
	end
	profile.Gems = (profile.Gems or 0) + amount
	profile.UpdatedAt = os.time()
	return true, nil
end

function CurrencyService.RemoveGems(profile: { [string]: any }, amount: number): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "invalid_profile"
	end
	if not CurrencyService.ValidateAmount(amount) then
		return false, "invalid_amount"
	end
	if (profile.Gems or 0) < amount then
		return false, "insufficient_funds"
	end
	profile.Gems -= amount
	profile.UpdatedAt = os.time()
	return true, nil
end

return CurrencyService
