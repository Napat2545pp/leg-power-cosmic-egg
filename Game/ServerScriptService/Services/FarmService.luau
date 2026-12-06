--!strict
-- Gives each player one of the five farms in Workspace.Farms, and takes it back when they leave.
-- Ownership lives on the server; the farm model's attributes (OwnerUserId, OwnerName) mirror it for clients.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)
local FarmAllocator = require(ServerScriptService.GameSystems.FarmAllocator)

local Service = {}

local farms: { [number]: Model } = {}
local allocator = FarmAllocator.new(GameConfig.FarmCount)

local function setOwner(index: number, player: Player?)
	local farm = farms[index]
	farm:SetAttribute("OwnerUserId", if player then player.UserId else 0)
	farm:SetAttribute("OwnerName", if player then player.DisplayName else "")
	local label = farm:FindFirstChild("Label", true)
	if label and label:IsA("TextLabel") then
		label.Text = if player then `{player.DisplayName}'s Farm` else "Empty Farm"
	end
end

function Service.Init()
	local folder = workspace:WaitForChild("Farms")
	for index = 1, GameConfig.FarmCount do
		local farm = folder:FindFirstChild("Farm" .. index)
		assert(farm and farm:IsA("Model"), `Workspace.Farms.Farm{index} is missing`)
		assert(farm:FindFirstChild("SpawnPoint"), `Farm{index}.SpawnPoint is missing`)
		farms[index] = farm
		setOwner(index, nil)
	end
end

-- Returns the farm index, or nil if all farms are taken.
function Service.Assign(player: Player): number?
	local index = allocator:Assign(player.UserId)
	if not index then
		return nil
	end
	setOwner(index, player)
	player:SetAttribute("FarmId", index)
	player.RespawnLocation = farms[index]:FindFirstChild("SpawnPoint") :: SpawnLocation
	print(`[Farm] {player.Name} -> Farm{index} ({allocator:FreeCount()} free)`)
	return index
end

function Service.Release(player: Player)
	local index = allocator:Release(player.UserId)
	if index then
		setOwner(index, nil)
		print(`[Farm] Farm{index} released by {player.Name} ({allocator:FreeCount()} free)`)
	end
end

function Service.GetFarmIndex(player: Player): number?
	return allocator:GetFarm(player.UserId)
end

function Service.GetFarm(player: Player): Model?
	local index = allocator:GetFarm(player.UserId)
	return if index then farms[index] else nil
end

-- Use for every "edit my farm" request: the client only names the farm, the server decides.
function Service.IsOwner(player: Player, index: number): boolean
	return allocator:GetOwner(index) == player.UserId
end

function Service.TeleportHome(player: Player): boolean
	local farm = Service.GetFarm(player)
	local character = player.Character
	if not farm or not character then
		return false
	end
	local spawnPoint = farm:FindFirstChild("SpawnPoint") :: BasePart
	character:PivotTo(spawnPoint.CFrame + Vector3.new(0, 4, 0))
	return true
end

return Service
