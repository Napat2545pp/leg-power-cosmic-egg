# SYSTEM ARCHITECTURE — EGG JUMP: PET WORLD

Version 0.1 (Phase 0). Decisions marked **[verify]** get confirmed by a spike before anything depends on them.

## 1. Principles

- **Server owns state, client owns presentation.** The client sends *intents* ("I want to hatch egg X"), never results, prices, or amounts.
- **Config-driven.** Pets, eggs, equipment, worlds, and economy are data modules; systems contain no content constants.
- **One-way dependencies.** Config ← Shared modules ← Services/Controllers. Services talk to each other through the service registry, never through remotes.
- **Typed Luau** (`--!strict`) for all shared and server modules.

## 2. Source of truth and sync

Luau source lives on disk under `Game/`. Studio is a build target.

| Option | How | State |
|---|---|---|
| **A. Rojo (preferred)** | `rojo serve` + the Studio plugin live-syncs `Game/` | Plugin is installed; the **CLI is missing** and needs owner approval to install |
| **B. MCP push (fallback, works today)** | `tools/sync` reads `Game/` and writes each script into Studio through the Roblox Studio MCP (`multi_edit` / `execute_luau`) | Available now, slower, one-way |

Both use the same file naming (`*.server.luau`, `*.client.luau`, `*.luau` = ModuleScript, `init.luau` = folder-as-module), so switching later costs nothing.

Non-script instances (worlds, imported meshes, lighting) are built in Studio by scripted builders and saved in the place file; they are not round-tripped to disk.

## 3. DataModel layout

```
ReplicatedStorage
├── Shared
│   ├── Config        PetConfig, EggConfig, EquipmentConfig, WorldConfig,
│   │                 EconomyConfig, RarityConfig, VFXConfig, AudioConfig, GameConfig
│   ├── Modules       Types, NumberFormat, WeightedRandom, Signal, Trove, TableUtil
│   └── Net           Remotes (single definition table → creates RemoteEvents/Functions)
└── Assets            Pets/ Eggs/ Equipment/ Props/ VFX/   (imported meshes, built in Studio)

ServerScriptService
└── Server
    ├── Main.server.luau        boots services in dependency order
    ├── Services                DataService, CurrencyService, StatsService, TrainingService,
    │                           JumpService, EggService, PetService, BaseService,
    │                           WorldService, UpgradeService, RateLimiter
    └── Systems                 IncomeTicker, PlotAllocator, CheckpointSystem

StarterPlayer/StarterPlayerScripts
└── Client
    ├── Main.client.luau        boots controllers
    ├── Controllers             DataController (replica of own profile), TrainingController,
    │                           JumpController, HatchController, PetFollowController,
    │                           BaseController, CameraController, AudioController, SettingsController
    ├── UI                      Components/ (Button, Panel, Card, Toast, Confirm…), Screens/
    └── Effects                 Hatch cinematic, jump trails, auras

Workspace
├── Worlds/<WorldName>          streamed
├── PlayerBases/Plot01..N
├── EggZones
└── TrainingZones
```

## 4. Services (server)

| Service | Responsibility |
|---|---|
| DataService | Load/save profiles, session lock, autosave, schema migration, replicate deltas to the owning client |
| CurrencyService | Only place coins/gems change. `Add`, `TrySpend` (atomic check-and-deduct) |
| StatsService | Strength/Stamina/JumpPower/Level/TotalPower; applies jump properties to the character |
| TrainingService | Validates rep requests (ownership, range, cooldown) and grants stats |
| JumpService | Checkpoints, fall recovery, platform egg pickups (distance-checked) |
| EggService | Price check, inventory cap, server-side weighted roll, returns results for the cinematic |
| PetService | Inventory CRUD with unique instance IDs, equip/unequip, delete, index discovery |
| BaseService | Plot assignment, placement, income accrual, collect, offline earnings |
| WorldService | Unlock checks and teleport |
| UpgradeService | All purchasable upgrades, priced from EconomyConfig |
| RateLimiter | Per-player, per-remote token buckets; every remote handler passes through it |

## 5. Networking

- All remotes are declared in one table (`Shared/Net/Remotes`); the server creates them, the client waits for them.
- Every handler runs: **rate limit → type/shape validation → state validation → mutate → reply**.
- Client never sends: prices, reward amounts, pet IDs for hatch results, stat values.
- State replication: the server pushes profile deltas (path + value) to the owning client; the client keeps a read-only replica that UI binds to.
- Pet followers: the server replicates only *which* pets each player has equipped (attributes on the player); every client renders followers locally.

## 6. Data persistence

- `DataStoreService`, one key per player (`Player_<UserId>`), store name includes an environment suffix.
- **Session lock** via `UpdateAsync` (lock holder = JobId + timestamp, stale after a timeout).
- Retry with backoff; autosave every ~60 s staggered across players; save on `PlayerRemoving` and `BindToClose`.
- **Load failure ⇒ no save.** A profile that failed to load is never written; the player is kicked with a clear message rather than played on blank data.
- Schema version field + ordered migration functions; unknown fields preserved; values validated/clamped on load.
- `GameConfig.DataMode`: `"Live"` | `"Test"` (separate store) | `"Mock"` (in-memory, used automatically in an unpublished place where DataStores are unavailable).
- Pets are stored as `{ uid, id, placedSlot?, equipped? }`; `uid` is server-generated, which is what prevents duplication.

**Decision:** write our own compact DataService rather than vendoring a third-party library, so the project has no external code dependency. Re-evaluate if session-lock edge cases prove costly.

## 7. Asset pipeline (summary; full spec in ASSET_PIPELINE.md, Phase 2)

```
Blender Python generator  →  headless blender.exe  →  GLB in Blender/export/
     →  validation (tri count, names, scale, parts)  →  Open Cloud upload (Model)
     →  insert_asset into ReplicatedStorage.Assets  →  in-Studio verify + screenshot
```

- Creatures are built from **separately exported body parts** (body, head, ears, tail, wings, limbs…) with named pivots.
- **Animation decision:** pets, eggs and props are animated **procedurally on the client** (data-driven Motor6D/CFrame rigs: bob, breathe, flap, tail sway, hop). This needs no uploaded animation assets and is cheap for many followers.
- Player animations (training, jump phases) need real `Animation` assets on the default R15 rig. **[verify]** in Phase 1 which route works here: the MCP `generate_animation` tool, or KeyframeSequences authored by script and published by the owner.
- **[verify]** current per-mesh triangle limit and GLB import scale against the Roblox docs before the first export.

## 8. Audio

There is no licensed audio library in this project, and nothing external will be inserted unverified.
- SFX: synthesised by our own Python script (`tools/sfx`) → WAV/OGG → uploaded as Audio assets (owner approval; audio uploads are quota-limited).
- Music: `AudioConfig` holds one slot per world. Tracks stay empty until the owner supplies or approves a source; the game runs silently without them.

## 9. Performance budget (initial targets)

| Item | Budget |
|---|---|
| Pet mesh | ≤ ~2.5k tris common, ≤ ~6k tris top rarities |
| Visible followers | 3 per player rendered at full rate nearby; distant players' pets throttled or hidden |
| Particles | Per-effect caps in VFXConfig, scaled by a Low/Medium/High quality setting |
| Worlds | StreamingEnabled on (already true in the place); one world loaded around the player |
| Remotes | Batched profile deltas; no per-frame remotes |

## 10. UI

- Figma is the intended design source of truth, but **Figma MCP is not connected** (see PROGRESS.md). Until it is, the design system is written as a structured spec (`Documentation/UI_SPEC.md`, Phase 7) with tokens that map 1:1 to a Luau `Theme` module.
- UI is built in code from reusable components; `UIScale` driven by viewport size; safe-area aware; tested with the Studio Device Simulator.

## 11. Testing

- Pure logic (weighted random, economy curves, migrations, number formatting) → unit tests run in Studio.
- Systems → scripted playtests through the MCP (start play, drive actions, read console and state).
- Security → a test script fires each remote with malformed, out-of-range and spammed payloads and asserts rejection.
- Results are recorded in `Documentation/TESTING.md`; nothing is logged as passed unless it was actually run.
