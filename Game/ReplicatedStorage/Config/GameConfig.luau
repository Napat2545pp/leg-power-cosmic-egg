--!strict
-- Global tunables. Content tables (pets, eggs, equipment, worlds) get their own config modules.

local GameConfig = {
	GameName = "LEG POWER: COSMIC EGG PET WORLD",

	-- One shared world, five personal farms. Players.MaxPlayers must match (place setting).
	MaxPlayers = 5,
	FarmCount = 5,
	RespawnDelay = 3,

	Data = {
		-- "Auto": Mock in an unpublished place (PlaceId 0), Live otherwise.
		Mode = "Auto",
		StoreName = "PlayerData_v1",
		AutosaveInterval = 60,
		LockTimeout = 600, -- seconds before another server may take over a stale session lock
		Retries = 4,
	},

	-- Token buckets per remote: Burst = bucket size, PerSecond = refill rate.
	RateLimits = {
		TeleportHome = { Burst = 1, PerSecond = 1 / 3 },
	},
}

return GameConfig
