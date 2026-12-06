# GAME SYSTEMS — LEG POWER: COSMIC EGG PET WORLD

Describes what is actually implemented. Status words: **tested** (run in a Studio playtest), **untested** (written, not exercised), **planned**.
This file replaces `SYSTEM_ARCHITECTURE.md` and `GAME_DESIGN.md`, which describe the first brief.

## Layout (disk `Game/` → Studio)

```
ReplicatedStorage
  Config/GameConfig            tunables (5 players, 5 farms, data mode, rate limits)
  Modules/NumberFormat         1234567 -> "1.23M" (truncating)
  Remotes/                     created by the server at start
    PlayerData   (server -> client)  "Snapshot", data | "Set", field, value
    TeleportHome (client -> server)  no arguments, 1 per 3 s
  Assets/                      meshes (built in Studio, not on disk)
ServerScriptService
  Main                         entry point: load data -> assign farm -> spawn
  Data/DataTemplate            shape of a new save
  Data/PlayerDataService       profiles, Mock/Live, session lock, autosave
  Security/RateLimiter         token bucket per player per action
  GameSystems/FarmAllocator    pure "5 plots, one owner each" bookkeeping
  Services/FarmService         farm ownership, spawn point, teleport home
StarterPlayer/StarterPlayerScripts
  Client/Main                  read-only data copy + temporary debug HUD
Workspace
  Farms/Farm1..Farm5           blockout plots (see below)
  World/MainSpawn              earlier hub art (predates this layout)
```

## Join / leave flow — tested (1 player)

1. `PlayerDataService.Load` — on failure the player is kicked and nothing is written.
2. `FarmService.Assign` — lowest free farm; no free farm → data released, player kicked.
3. `player.RespawnLocation` = that farm's `SpawnPoint`; `LoadCharacter`.
4. Death → respawn at the same farm after `RespawnDelay`.
5. Leave → farm released, rate-limit state cleared, final save with lock release.

`Players.CharacterAutoLoads` is false, so nobody spawns before step 3.

## Farm model contract

`Workspace.Farms.FarmN` (Model) — attributes `FarmId`, `OwnerUserId` (0 = empty), `OwnerName`.
Children: `Pad` (PrimaryPart), `Border`, `House`, `PetPlatforms/PetPlatform1..4` (attribute `Slot`),
`SpawnPoint` (SpawnLocation), `OwnerSign/Board/Gui/Label`, `TrainingZone/{Mat, Stripe, Station1..3, Zone}`.
The training zone sits directly in front of the farm, toward the island centre.
Farms are on a ring of radius 140 at 27°, 99°, 171°, 243°, 315°.

Any future "edit my farm" request must go through `FarmService.IsOwner(player, farmIndex)`.

## Data

- Fields: Coins, Gems, LegPower, XP, Level, Rebirths, World, UnlockedWorlds, Equipment, Pets, Eggs, Farm, Stats, LastSave.
- Mutations only through `PlayerDataService.Set / Increment` (server). `Increment` clamps at 0 and rejects NaN.
- **Mock mode** (used now, place is unpublished): tested.
- **Live mode** (DataStore `PlayerData_v1`, `UpdateAsync` session lock, retries with backoff, autosave 60 s, BindToClose): **untested** — needs a saved place with API access enabled.

## Testing in Studio

A plain `require` from the command bar or MCP gets its own copy of a module, so it cannot see live state.
In Studio only, `ServerStorage.TestBridge` (BindableFunction) forwards calls to the running services:
`TestBridge:Invoke("FarmService", "GetFarmIndex", player)`.

## Sync

`python tools/sync/build_bundle.py`, serve `tools/sync/out` on `127.0.0.1:8123`, run `tools/sync/studio_sync.luau` in Studio. One-way, disk → Studio, never deletes.
