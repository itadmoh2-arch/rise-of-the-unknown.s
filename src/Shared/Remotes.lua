--!strict
-- Remotes.lua
-- Server-only helper that ensures the Remotes folder and all RemoteEvent/RemoteFunction
-- instances exist in ReplicatedStorage. Clients should WaitForChild these paths.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local FOLDER_NAME = "Remotes"

local function getOrCreateFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function getOrCreateRemote(parent: Instance, name: string, className: string): Instance
	local existing = parent:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	local remote = Instance.new(className)
	remote.Name = name
	remote.Parent = parent
	return remote
end

function Remotes.Init(configRemotes: { [string]: string })
	local folder = getOrCreateFolder(ReplicatedStorage, FOLDER_NAME)
	local result = {}
	for key, name in pairs(configRemotes) do
		-- RemoteFunctions end with "Function" suffix convention? Keep explicit mapping.
		local className = "RemoteEvent"
		if key == "GetPlayerData" or key == "SelectClass" or key == "SelectRace" or key == "Respec" then
			className = "RemoteFunction"
		end
		result[key] = getOrCreateRemote(folder, name, className)
	end
	return folder, result
end

function Remotes.Get(name: string): Instance?
	local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if not folder then
		return nil
	end
	return folder:FindFirstChild(name)
end

return Remotes
