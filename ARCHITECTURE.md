# ARCHITECTURE — LEG POWER: COSMIC EGG PET WORLD

Describes what exists on 2026-12-06. Status words: **tested**, **untested**, **planned** (defined in `CLAUDE.md`).
Supersedes `Documentation/SYSTEM_ARCHITECTURE.md` (first brief, obsolete).

## 1. Principles
- Server-authoritative. Clients send intents with no trusted values.
- Config-driven content; systems hold no content constants.
- Dependencies point one way: Config ← Modules ← Services ← Main.
- `--!strict` Luau.

## 2. Repository ↔ Studio mapping

| Disk (`Game/…`) | Studio instance | Class | Lines |
|---|---|---|---|
| `ReplicatedStorage/Config/GameConfig.luau` | `ReplicatedStorage.Config.GameConfig` | ModuleScript | 28 |
| `ReplicatedStorage/Modules/NumberFormat.luau` | `ReplicatedStorage.Modules.NumberFormat` | ModuleScript | 41 |
| `ServerScriptService/Main.server.luau` | `ServerScriptService.Main` | Script | 93 |
| `ServerScriptService/Data/DataTemplate.luau` | `ServerScriptService.Data.DataTemplate` | ModuleScript | 25 |
| `ServerScriptService/Data/PlayerDataService.luau` | `ServerScriptService.Data.PlayerDataService` | ModuleScript | 274 |
| `ServerScriptService/GameSystems/FarmAllocator.luau` | `ServerScriptService.GameSystems.FarmAllocator` | ModuleScript | 60 |
| `ServerScriptService/Security/RateLimiter.luau` | `ServerScriptService.Security.RateLimiter` | ModuleScript | 35 |
| `ServerScriptService/Services/FarmService.luau` | `ServerScriptService.Services.FarmService` | ModuleScript | 84 |
| `StarterPlayer/StarterPlayerScripts/Client/Main.client.luau` | `StarterPlayer.StarterPlayerScripts.Client.Main` | LocalScript | 103 |

These nine are the only scripts in the place. `StarterGui`, `ServerStorage`, `ReplicatedFirst`, `StarterPack`, `SoundService` are empty.

### Studio-only content (not on disk, not in git)
| Instance | Content |
|---|---|
| `Workspace.Terrain` | Island (ground y=14), rim hills, pond, beach, ocean, 4 cobble paths |
| `Workspace.Farms.Farm1..5` | Farm blockouts, 160 instances total (contract in §5) |
| `Workspace.World.MainSpawn` | Earlier hub art, 558 instances; predates the 5-farm layout |
| `Workspace.Showcase` | Dumbbell showcase at (0, 300, 900) |
| `Workspace.SpawnLocation` | Fallback spawn at island centre |
| `ReplicatedStorage.Assets.Environment` | `Tree`, `Statue`, `Arch` (generated meshes) |
| `ReplicatedStorage.Assets.Equipment.Dumbbells_v1` | 10 first-pass dumbbell models |
| `Lighting` | Sky, SunRays, Atmosphere, Bloom, DepthOfField (off), ColorCorrection |

Place settings: `PlaceId 0` (never saved to Roblox), `StreamingEnabled true`, `Players.CharacterAutoLoads false`, `Players.MaxPlayers 30` (should be 5; see BUG-003).

## 3. Runtime flow — tested with one player

`ServerScriptService.Main`:
1. Sets `Players.CharacterAutoLoads = false`.
2. Creates `ReplicatedStorage.Remotes` with the two remotes below.
3. `PlayerDataService.Init(remote)`, `FarmService.Init()`.
4. On `PlayerAdded`: `PlayerDataService.Load` → on failure kick, nothing written. `FarmService.Assign` → no free farm: release data, kick. Otherwise `LoadCharacter()`.
5. `Humanoid.Died` → wait `GameConfig.RespawnDelay` (3 s) → `LoadCharacter()`.
6. On `PlayerRemoving`: `FarmService.Release`, `RateLimiter.Clear`, `PlayerDataService.Release` (final save, lock dropped).

## 4. Networking

Remotes are created at runtime by the server in `ReplicatedStorage.Remotes`. There are no RemoteFunctions.

| Remote | Direction | Payload | Validation |
|---|---|---|---|
| `PlayerData` (RemoteEvent) | server → client | `"Snapshot", data` or `"Set", field, value` | Server never listens on it |
| `TeleportHome` (RemoteEvent) | client → server | none; extra arguments ignored | `RateLimiter.Check` 1 per 3 s; server resolves the farm from its own allocator |

Other signalling: `ServerStorage.TestBridge` (BindableFunction, Studio only, created by `Main`) forwards `Invoke(serviceName, method, ...)` to the live `PlayerDataService` / `FarmService` for tests. Clients cannot see `ServerStorage`.

Replicated state: `player:GetAttribute("FarmId")`; farm model attributes `FarmId`, `OwnerUserId` (0 = empty), `OwnerName`.

Handler order for every future remote: rate limit → type/shape check → state check → mutate → replicate.

## 5. Farm system

- `FarmAllocator.new(count)`: `Assign(userId) → index?` (lowest free, idempotent), `Release(userId) → index?`, `GetFarm`, `GetOwner`, `FreeCount`. Pure tables, no instances.
- `FarmService`: `Init`, `Assign(player)`, `Release(player)`, `GetFarmIndex`, `GetFarm`, `IsOwner(player, index)`, `TeleportHome(player)`. Sets `player.RespawnLocation` to the farm's `SpawnPoint`.
- Farm index is per session; it is not saved.
- Model contract `Workspace.Farms.FarmN`: `Pad` (PrimaryPart), `Border`, `House/{Body, RoofLower, RoofUpper, Door}`, `PetPlatforms/PetPlatform1..4` (attribute `Slot`), `CornerPost` ×4, `SpawnPoint` (SpawnLocation, Neutral), `OwnerSign/{Post, Board/{Number SurfaceGui, Gui BillboardGui/Label}}`, `TrainingZone/{Mat, Stripe, Station1..3 (attribute Station), Zone (attribute FarmId, non-colliding)}`.
- Farms sit on a ring of radius 140 at 27°, 99°, 171°, 243°, 315°, facing the centre; the training zone is in front of each farm.

## 6. Data

`DataTemplate`: `Version, Coins, Gems, LegPower, XP, Level, Rebirths, World, UnlockedWorlds, Equipment{Owned, Equipped}, Pets, Eggs, Farm{Level}, Stats{Joins, PlayTime}, LastSave`.

`PlayerDataService` API: `Init(remote)`, `GetMode()`, `Load(player) → boolean` (yields), `Get(player)`, `Set(player, field, value)`, `Increment(player, field, delta) → number?` (clamps at 0, rejects NaN and non-number fields), `Save(player)`, `Release(player)`.

| Aspect | Implementation | Status |
|---|---|---|
| Mode selection | `GameConfig.Data.Mode = "Auto"` → Mock when `PlaceId == 0`, else Live | tested (Mock) |
| Mock store | in-memory table per server | tested |
| Live store | DataStore `PlayerData_v1`, key `Player_<UserId>`, value `{Data, Lock}` | untested |
| Session lock | `UpdateAsync`; lock `{JobId, Time}`, stale after 600 s | untested |
| Retries | 4 attempts, backoff `2^attempt` s | untested |
| Autosave | every 60 s, 0.5 s stagger | untested in Live |
| Shutdown | `BindToClose`, up to 25 s | untested |
| Load failure | no profile in memory → nothing can be saved; player kicked | tested by code path only in Mock |
| Reconcile | missing / wrongly typed fields filled from template; unknown fields kept | tested for a new profile only |
| Replication | whole snapshot on load, top-level field on `Set` | tested |

Known limits: `Set` replicates top-level fields only; nested edits (e.g. `Pets`) need a path-based delta before the pet system. Numbers are doubles, exact up to 2^53 (~9.0e15); beyond that precision is lost — a big-number representation is needed before values reach Qa/Qi (see DECISIONS D-008).

## 7. Client

`Client/Main.client.luau`: keeps a read-only copy of the profile from `PlayerData`, builds a `ScreenGui` named `DebugHUD` in code (Farm, Coins, Gems, Leg Power, Level, "GO TO MY FARM" button firing `TeleportHome`). Temporary; the designed UI comes from the Figma file in Phase 7. No other UI exists.

## 8. Sync (disk → Studio)

1. `python tools/sync/build_bundle.py` → `tools/sync/out/bundle.json` (all scripts under `Game/`).
2. Serve `tools/sync/out` on `127.0.0.1:8123` (`python -m http.server`).
3. Run `tools/sync/studio_sync.luau` in Studio (Edit mode). It creates or updates scripts; it never deletes.

One-way. Editing a script inside Studio is lost on the next sync. Rojo is the planned replacement (Rojo CLI not installed; Studio plugin present).

## 9. Planned services (none exist yet)
TrainingService, JumpService, EggService, HatchService, PetService, PetFarmService, EquipmentService, EconomyService, RebirthService, WorldService, MonetizationService; configs for pets, eggs, equipment, worlds, economy.
