--!strict
-- MonsterService.lua
local MonsterService = {}

MonsterService.Monsters = {}

local function createMonster(name: string, level: number, position: Vector3): Model
	local model = Instance.new("Model")
	model.Name = name
	local part = Instance.new("Part")
	part.Name = "HumanoidRootPart"
	part.Size = Vector3.new(2, 2, 2)
	part.Position = position
	part.Anchored = false
	part.Parent = model
	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = 20 + level * 10
	humanoid.Health = humanoid.MaxHealth
	humanoid.Parent = model
	model.PrimaryPart = part
	model.Parent = workspace
	return model
end

function MonsterService.Spawn(name: string, level: number, position: Vector3)
	local m = createMonster(name, level, position)
	MonsterService.Monsters[m] = {
		Name = name,
		Level = level,
		SpawnPos = position,
		RewardXP = level * 10,
		RewardGold = level * 5,
		LastAttack = 0,
	}
	return m
end

function MonsterService.Get(model: Model)
	return MonsterService.Monsters[model]
end

function MonsterService.Damage(model: Model, amount: number, attacker: Player): (boolean, boolean)
	local data = MonsterService.Monsters[model]
	if not data or data.Dead then
		return false, false
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false, false
	end
	humanoid.Health = math.max(0, humanoid.Health - amount)
	local killed = humanoid.Health <= 0
	if killed then
		data.Dead = true
		task.delay(5, function()
			if model and model.Parent then
				model:Destroy()
			end
			MonsterService.Monsters[model] = nil
			MonsterService.Spawn(data.Name, data.Level, data.SpawnPos)
		end)
	end
	return true, killed
end

function MonsterService.StartAI()
	task.spawn(function()
		while true do
			task.wait(0.5)
			for model, data in pairs(MonsterService.Monsters) do
				if data.Dead then
					continue
				end
				local humanoid = model:FindFirstChildOfClass("Humanoid")
				local root = model.PrimaryPart
				if not humanoid or humanoid.Health <= 0 or not root then
					continue
				end
				-- find nearest player
				local nearest, dist = nil, 30
				for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
					local char = plr.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					if hrp then
						local d = (hrp.Position - root.Position).Magnitude
						if d < dist then
							dist = d
							nearest = plr
						end
					end
				end
				if nearest and nearest.Character then
					local hrp = nearest.Character:FindFirstChild("HumanoidRootPart")
					if hrp then
						humanoid:MoveTo(hrp.Position)
						if dist < 5 then
							-- attack (placeholder damage)
							local now = tick()
							if now - data.LastAttack > 1.5 then
								data.LastAttack = now
								local targetHum = nearest.Character:FindFirstChildOfClass("Humanoid")
								if targetHum then
									targetHum:TakeDamage(5 + data.Level)
								end
							end
						end
					end
				else
					humanoid:MoveTo(data.SpawnPos)
				end
			end
		end
	end)
end

return MonsterService
