--!strict
-- Shape of a new player's save. Add fields here; PlayerDataService fills them into older saves on load.

return {
	Version = 1,

	Coins = 0,
	Gems = 0,
	LegPower = 0,
	XP = 0,
	Level = 1,
	Rebirths = 0,

	World = 1,
	UnlockedWorlds = { 1 },

	Equipment = { Owned = { "BasicIron" }, Equipped = "BasicIron" },
	Pets = {}, -- [uid] = { Id = string, Placed = number? }
	Eggs = {}, -- [eggId] = count
	Farm = { Level = 1 },

	Stats = { Joins = 0, PlayTime = 0 },
	LastSave = 0,
}
