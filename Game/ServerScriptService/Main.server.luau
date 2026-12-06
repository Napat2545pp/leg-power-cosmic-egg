--!strict
-- Server entry point. Order on join: load data -> assign farm -> spawn at that farm.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)
local PlayerDataService = require(ServerScriptService.Data.PlayerDataService)
local RateLimiter = require(ServerScriptService.Security.RateLimiter)
local FarmService = require(ServerScriptService.Services.FarmService)

Players.CharacterAutoLoads = false

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local playerDataRemote = Instance.new("RemoteEvent")
playerDataRemote.Name = "PlayerData" -- server -> client only
playerDataRemote.Parent = remotes
local teleportHomeRemote = Instance.new("RemoteEvent")
teleportHomeRemote.Name = "TeleportHome" -- client -> server, no arguments
teleportHomeRemote.Parent = remotes
remotes.Parent = ReplicatedStorage

PlayerDataService.Init(playerDataRemote)
FarmService.Init()

local function onCharacterAdded(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.Died:Once(function()
		task.wait(GameConfig.RespawnDelay)
		if player.Parent == Players then
			player:LoadCharacter()
		end
	end)
end

local function onPlayerAdded(player: Player)
	if not PlayerDataService.Load(player) then
		if player.Parent == Players then
			player:Kick("Your data could not be loaded. Nothing was overwritten. Please rejoin in a moment.")
		end
		return
	end

	if not FarmService.Assign(player) then
		PlayerDataService.Release(player)
		player:Kick("This server has no free farm. Please join another server.")
		return
	end

	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	player:LoadCharacter()
end

local function onPlayerRemoving(player: Player)
	FarmService.Release(player)
	RateLimiter.Clear(player)
	PlayerDataService.Release(player)
end

teleportHomeRemote.OnServerEvent:Connect(function(player: Player)
	local limit = GameConfig.RateLimits.TeleportHome
	if not RateLimiter.Check(player, "TeleportHome", limit.Burst, limit.PerSecond) then
		return
	end
	FarmService.TeleportHome(player)
end)

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

-- Studio only: lets test scripts call the live service instances (a plain require from the
-- command bar / MCP gets its own copy of each module). Lives in ServerStorage, so clients never see it.
if RunService:IsStudio() then
	local services: { [string]: any } = { PlayerDataService = PlayerDataService, FarmService = FarmService }
	local bridge = Instance.new("BindableFunction")
	bridge.Name = "TestBridge"
	bridge.OnInvoke = function(serviceName: string, method: string, ...: any)
		return services[serviceName][method](...)
	end
	bridge.Parent = ServerStorage
end

print(`[Main] {GameConfig.GameName} server ready`)
