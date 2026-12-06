--!strict
-- Loads, holds and saves player profiles. Server-only; clients get a read-only copy over the PlayerData remote.
--
-- Rules:
--   * A profile exists in memory only if its load succeeded. Nothing else is ever written back.
--   * Live mode takes a session lock so two servers cannot write the same player.
--   * Mock mode keeps data in memory for this server only (used in an unpublished place).

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(ReplicatedStorage.Config.GameConfig)
local DataTemplate = require(script.Parent.DataTemplate)

local Config = GameConfig.Data
local JOB_ID = if game.JobId ~= "" then game.JobId else "studio-" .. HttpService:GenerateGUID(false)

local Service = {}

local profiles: { [Player]: any } = {}
local mockStore: { [number]: any } = {}
local mode = "Mock"
local store: DataStore? = nil
local remote: RemoteEvent? = nil

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = deepCopy(v)
	end
	return copy
end

local function isDictionary(t: any): boolean
	return type(t) == "table" and next(t) ~= nil and #t == 0
end

-- Fills missing or wrongly-typed fields from the template; never removes unknown fields.
local function reconcile(data: any, template: any)
	for key, default in template do
		local current = data[key]
		if current == nil or type(current) ~= type(default) then
			data[key] = deepCopy(default)
		elseif type(default) == "number" then
			if current ~= current or current < 0 then
				data[key] = default
			end
		elseif isDictionary(default) then
			reconcile(current, default)
		end
	end
end

local function key(userId: number): string
	return "Player_" .. userId
end

-- Live load. Returns ok, data (data is nil for a new player).
local function loadLive(userId: number): (boolean, any)
	local dataStore = store :: DataStore
	for attempt = 1, Config.Retries do
		local locked = false
		local loaded: any = nil
		local ok, err = pcall(function()
			dataStore:UpdateAsync(key(userId), function(stored: any)
				stored = stored or {}
				local lock = stored.Lock
				if lock and lock.JobId ~= JOB_ID and os.time() - lock.Time < Config.LockTimeout then
					locked = true
					return nil
				end
				locked = false
				stored.Lock = { JobId = JOB_ID, Time = os.time() }
				loaded = stored.Data
				return stored
			end)
		end)
		if ok and not locked then
			return true, loaded
		end
		warn(`[Data] load {userId} attempt {attempt} failed: {if locked then "session locked" else tostring(err)}`)
		if attempt < Config.Retries then
			task.wait(2 ^ attempt)
		end
	end
	return false, nil
end

-- Live save. data == nil keeps whatever is stored (used to only drop the lock).
local function saveLive(userId: number, data: any, releaseLock: boolean): boolean
	local dataStore = store :: DataStore
	for attempt = 1, Config.Retries do
		local lost = false
		local ok, err = pcall(function()
			dataStore:UpdateAsync(key(userId), function(stored: any)
				stored = stored or {}
				local lock = stored.Lock
				if lock and lock.JobId ~= JOB_ID and os.time() - lock.Time < Config.LockTimeout then
					lost = true
					return nil
				end
				return {
					Data = if data ~= nil then data else stored.Data,
					Lock = if releaseLock then nil else { JobId = JOB_ID, Time = os.time() },
				}
			end)
		end)
		if lost then
			warn(`[Data] save {userId} refused: another server holds the session lock`)
			return false
		end
		if ok then
			return true
		end
		warn(`[Data] save {userId} attempt {attempt} failed: {err}`)
		if attempt < Config.Retries then
			task.wait(2 ^ attempt)
		end
	end
	return false
end

local function write(player: Player, releaseLock: boolean): boolean
	local data = profiles[player]
	if not data then
		return false -- never loaded: nothing may be written
	end
	data.LastSave = os.time()
	if mode == "Mock" then
		mockStore[player.UserId] = deepCopy(data)
		return true
	end
	return saveLive(player.UserId, data, releaseLock)
end

function Service.Init(playerDataRemote: RemoteEvent)
	remote = playerDataRemote

	mode = Config.Mode
	if mode == "Auto" then
		mode = if game.PlaceId == 0 then "Mock" else "Live"
	end
	if mode == "Live" then
		local ok, result = pcall(function()
			return DataStoreService:GetDataStore(Config.StoreName)
		end)
		if ok then
			store = result
		elseif RunService:IsStudio() then
			warn(`[Data] DataStore unavailable in Studio ({result}); using Mock`)
			mode = "Mock"
		else
			warn(`[Data] DataStore unavailable: {result}. Players cannot load.`)
		end
	end
	print(`[Data] mode = {mode}`)

	task.spawn(function()
		while true do
			task.wait(Config.AutosaveInterval)
			for player in profiles do
				task.spawn(write, player, false)
				task.wait(0.5)
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				write(player, true)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait()
		end
	end)
end

function Service.GetMode(): string
	return mode
end

-- Yields. Returns false if the profile could not be loaded; the caller must not let the player play.
function Service.Load(player: Player): boolean
	if profiles[player] then
		return true
	end
	local data: any
	if mode == "Mock" then
		data = deepCopy(mockStore[player.UserId])
	else
		if not store then
			return false
		end
		local ok, loaded = loadLive(player.UserId)
		if not ok then
			return false
		end
		data = loaded
	end

	data = data or deepCopy(DataTemplate)
	reconcile(data, DataTemplate)
	data.Stats.Joins += 1

	if player.Parent ~= Players then
		-- Left while loading: drop the lock, keep stored data untouched.
		if mode == "Live" then
			saveLive(player.UserId, nil, true)
		end
		return false
	end

	profiles[player] = data
	if remote then
		remote:FireClient(player, "Snapshot", data)
	end
	return true
end

-- Server-side read access. Mutate only through Set / Increment so the client copy stays in sync.
function Service.Get(player: Player): any
	return profiles[player]
end

function Service.Set(player: Player, field: string, value: any): boolean
	local data = profiles[player]
	if not data then
		return false
	end
	data[field] = value
	if remote then
		remote:FireClient(player, "Set", field, value)
	end
	return true
end

function Service.Increment(player: Player, field: string, delta: number): number?
	local data = profiles[player]
	if not data or type(data[field]) ~= "number" or delta ~= delta then
		return nil
	end
	local value = math.max(0, data[field] + delta)
	Service.Set(player, field, value)
	return value
end

function Service.Save(player: Player): boolean
	return write(player, false)
end

-- Final save on leave; removes the profile from memory and drops the session lock.
function Service.Release(player: Player): boolean
	if not profiles[player] then
		return false
	end
	local ok = write(player, true)
	profiles[player] = nil
	return ok
end

return Service
