# CHATGPT HANDOFF — LEG POWER: COSMIC EGG PET WORLD

Last updated: 2026-12-06 by Claude Code. This file is meant to be enough on its own; details are in `ARCHITECTURE.md`, `DECISIONS.md`, `BUG_REPORT.md`, `PROGRESS.md`.

Status words: **tested** = ran in a Roblox Studio playtest and the result is recorded here. **untested** = code exists, never exercised. **planned** = nothing exists.

## 1. What the game is

An original Roblox simulator. Loop: train with dumbbells → Leg Power + XP → higher jumps → reach egg areas → hatch pets → place pets on your farm → passive coins → upgrades → new worlds → rebirth.
One shared world per server, **max 5 players, 5 personal farms**; each farm has a house, pet display platforms and a training zone in front of it. Progression goes through 8 worlds from Greenland to Infinite Universe. Planned content: 12 eggs, 100+ pets, 10 dumbbell tiers, Robux monetisation through MarketplaceService.

**Only the foundation exists.** There is no training, jumping, egg, pet, economy, world, rebirth, quest, monetisation or designed UI yet.

## 2. Current phase

Phase 1 (Foundation) — implemented and tested with one player in Studio, with the gaps listed in §7. Phase 2 (Farm World) is paused by the owner. Current activity (2026-12-06): real asset production, starting with Dumbbells V2 — built as a PROTOTYPE and waiting for the owner's review (`CURRENT_TASK.md`, and "Latest" in §9).

## 3. Architecture in short

- Server-authoritative; clients send intents only.
- Luau source lives on disk in `Game/`, mirroring the DataModel, and is pushed one-way into Studio by `tools/sync`.
- Models, terrain, lighting exist **only inside the Studio place**, which is unsaved (`PlaceId 0`). They are not in this repository. A reviewer can see scripts and documents only.

## 4. File locations

| Path | What |
|---|---|
| `Game/ServerScriptService/Main.server.luau` | Server entry: remotes, join/leave flow, respawn, TeleportHome handler, Studio TestBridge |
| `Game/ServerScriptService/Data/PlayerDataService.luau` | Profiles; Mock and Live modes; session lock; autosave; BindToClose |
| `Game/ServerScriptService/Data/DataTemplate.luau` | Save shape |
| `Game/ServerScriptService/Services/FarmService.luau` | Farm ownership, spawn point, teleport home, `IsOwner` |
| `Game/ServerScriptService/GameSystems/FarmAllocator.luau` | Pure 5-plot allocator |
| `Game/ServerScriptService/Security/RateLimiter.luau` | Token bucket per player per action |
| `Game/ReplicatedStorage/Config/GameConfig.luau` | MaxPlayers 5, FarmCount 5, data settings, rate limits |
| `Game/ReplicatedStorage/Modules/NumberFormat.luau` | `Short` (1.23M) and `Commas` |
| `Game/StarterPlayer/StarterPlayerScripts/Client/Main.client.luau` | Client data copy + temporary debug HUD |
| `tools/sync/build_bundle.py`, `tools/sync/studio_sync.luau` | Disk → Studio sync |
| `Documentation/GAME_SYSTEMS.md` | System notes (overlaps `ARCHITECTURE.md`) |
| `Documentation/GAME_DESIGN.md`, `Documentation/SYSTEM_ARCHITECTURE.md`, `TASKS.md` | **Obsolete** (first brief). Do not review against them. |

Remotes (created at runtime in `ReplicatedStorage.Remotes`): `PlayerData` (server → client: `"Snapshot", data` / `"Set", field, value`), `TeleportHome` (client → server, no arguments, 1 per 3 s). No RemoteFunctions.

## 5. Completed and tested (Studio playtest, 2026-12-06, one player, Mock data)

Server checks, 27/27 passed:
- Player gets Farm 1; `FarmId` attribute, farm `OwnerUserId`, sign text "<name>'s Farm"; other four farms unowned.
- Spawned 4.1 studs from own `SpawnPoint`; respawned there after death.
- `IsOwner` true for own farm, false for another.
- `TeleportHome` service call returns the player to the farm.
- Data: mode Mock; new profile equals template with `Stats.Joins == 1`; `Increment` +1500 → 1500; clamps at 0; rejects NaN; rejects non-number field; `Save` returns true.
- `FarmAllocator` unit tests: users 101–105 get farms 1–5; a 6th is refused; assign is idempotent; release frees the plot; next user takes it; releasing an unknown user returns nil.
- `RateLimiter`: first call allowed, immediate second blocked.
- `NumberFormat`: `999 1K 1.23M 999.99K 1.5Qa 2Qi 1,234,567`.

Client checks, 3/3 passed:
- HUD showed `Farm #1`, `Coins 2.5K`, `Leg Power 1.23M` after server-side `Set`.
- `TeleportHome` fired from the client brought the player home; a second fire inside the cooldown with junk arguments (`"junk", {1,2}, NaN`) did nothing; a fire after the cooldown worked.
- Client sees 0 children in `ServerScriptService` and cannot see `ServerStorage.TestBridge`.

No script errors in the output.

## 6. Incomplete / not built

- Every gameplay system beyond join → farm → spawn (see §1).
- Designed UI. A Figma file exists (https://www.figma.com/design/SuQdvosdeBBrRw0V9tQ7E8) with a design system page and a Training Shop window; nothing from it is implemented in Luau.
- Farm art: farms are grey-box Parts. Hub art (`Workspace.World.MainSpawn`) predates the 5-farm layout and is below the owner's quality bar.
- Dumbbells: 10 first-pass generated meshes (`ReplicatedStorage.Assets.Equipment.Dumbbells_v1`), two off-concept, no VFX/animation/system.
- Docs requested by the brief and not written: SECURITY_CHECKLIST only (the other six now exist in `Documentation/`).
- Git (verified 2026-12-06 with `git ls-remote origin`): `main` and `develop` at `fcb5f4e`; `feature/reference-study` at `f8b0884` plus one status-document commit on top; all three on `origin` (`https://github.com/Napat2545pp/leg-power-cosmic-egg`). `feature/farm-world` (`a06ebf0`) exists only as a local branch name; its commit is inside `feature/reference-study`.

## 7. Untested — please review these with extra care

1. **Live DataStore path** in `PlayerDataService.luau` (`loadLive`, `saveLive`, session lock, autosave loop, `BindToClose`). Never executed.
2. Two or more real clients; leave-and-rejoin in one server.
3. `reconcile` against an old or malformed save (only a fresh profile was loaded).
4. Farm visuals: Studio screenshots came back black, so the blockouts were verified by attributes and positions, not by eye.

## 8. Known bugs

See `BUG_REPORT.md` (BUG-001 … BUG-012). Highest: BUG-001 Live data untested, BUG-002 place unsaved, BUG-003 MaxPlayers is 30 in place settings.

## 9. Latest changes (2026-12-06)

- Added the nine scripts in §4 and the sync tool.
- Built `Workspace.Farms.Farm1..5` in Studio; set `Players.CharacterAutoLoads = false`.
- Added `CLAUDE.md`, `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `ARCHITECTURE.md`, `DECISIONS.md`, `BUG_REPORT.md`, `.gitignore`; rewrote `README.md` and `PROGRESS.md` (previous versions kept in `Documentation/_archive/`).
- No gameplay code changed during the documentation task.

### Later on 2026-12-06 — Reference Map system
- Added `REFERENCE_SCREENSHOTS/` (six PNG captures of the current map, folders for owner references) and `REFERENCE_ANALYSIS.md` (please answer in the format of its §5).
- Captures revealed BUG-013: farm pads, pet platforms and training mats are covered by terrain grass. The Phase 1 farm "blockout" therefore works logically (spawn, ownership) but is not visually usable. §7 item 4 is resolved: the farms were seen and are faulty.
- Phase 2 was started (branch `feature/farm-world`) and paused by the owner before any map change. (Written as "uncommitted" at the time; committed as `a06ebf0`, now on GitHub inside `feature/reference-study`.)

### Later on 2026-12-06 — Reference study & visual direction (documents only)
- `REFERENCE_STUDY/` holds 20 unmodified owner screenshots of the reference experience (style reference only; not to be copied; keep out of a public repo).
- `REFERENCE_ANALYSIS.md` §3: what the stills show (world, loop, UI system), what we adopt as principles, what we will not copy, policy flags. §3.0 lists what could **not** be observed (layout, spawn, NPCs, all motion).
- Direction documents for review: `Documentation/MAP_VISUAL_DIRECTION.md`, `MODEL_ART_DIRECTION.md`, `ANIMATION_DIRECTION.md`, `UI_DESIGN_PLAN.md`, `UI_ANIMATION_SPEC.md`, `FIGMA_WORKFLOW.md`, `ASSET_REQUIREMENTS.md`.
- Reviewer attention: (a) the zone plan in MAP_VISUAL_DIRECTION §2 keeps the tested farm ring and model contract; (b) UI_DESIGN_PLAN §3 claims 20 windows with distinct body structures — challenge any that are too similar; (c) ASSET_REQUIREMENTS shows ~90 unique meshes before pets while the only working mesh route publishes each one to the owner's account (D-012).
- Branch `feature/reference-study`, committed as `7f49189`. No code, map or Figma change. (Originally written as "not pushed"; pushed later the same day.)

### Later still on 2026-12-06 — manifest set (documents only; committed as `b400b82`, pushed)
- No new reference evidence. `REFERENCE_ANALYSIS.md` §3.0b now states, per requested topic, what is verified and what is **not verifiable** from stills (character animation, UI animation, NPCs, map overview, VFX in motion).
- Added `Documentation/WORLD_DESIGN.md`, `ART_DIRECTION.md`, `ANIMATION_MANIFEST.md`, `VFX_MANIFEST.md`, `UI_DESIGN_SYSTEM.md`, `ASSET_MANIFEST.md`. Roles of all direction documents are listed in `CURRENT_TASK.md`.
- Everything in the manifests is status "none" except what `ASSET_MANIFEST.md` lists as existing (13 generated meshes, grey-box farms, first-pass hub, a Figma draft).
- Reviewer attention: `WORLD_DESIGN.md` §2 proposes worlds 2–8 as separate streamed areas in one place with jump-validated first arrival, and §5 lists what is unproven (one place vs. TeleportService, per-client lighting). `UI_DESIGN_SYSTEM.md` is a draft pending more owner references; no typeface is chosen.

### Latest on 2026-12-06 — Dumbbells V2 prototype (committed as `f8b0884`; pushed to `origin/feature/reference-study` together with the follow-up status commit (verify with `git log origin/feature/reference-study`))
- What a reviewer can and cannot see: the 3D models are **not** in this repository; they exist only in the owner's unsaved Studio place. In git are the builder script that generates them, the animator script, the documents and 8 PNG captures in `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06/`.
- Status vocabulary changed to NOT STARTED / IN PROGRESS / PROTOTYPE / IMPLEMENTED / TESTED / APPROVED (`Documentation/DESIGN_STANDARD.md`).
- New code: `tools/builders/build_dumbbells_v2.luau` (Edit-mode builder, creates only `Dumbbells_v2` and `Showcase_v2`), `Game/StarterPlayer/StarterPlayerScripts/Client/DisplayAnimator.client.luau` (cosmetic, tag-driven, no remotes). No server code, remote, or data shape changed.
- Built in Studio: 10 dumbbells, 52–146 parts each, each with `Handle` + `Grip`; tiers and hero features in `Documentation/DUMBBELLS_V2.md` §4. v1 kept as backup.
- Tests with real results (one player, Studio): all ten have grip and zero unwelded parts; Toxic Core (scale 1.0) and Divine (scale 0.8) held in `RightHand`, handle 0.150 stud from the hand; display motion 10/10; pulse and orbit measured; 16/16 emitters enabled; no script errors.
- Honest gaps: performance not measured (Studio was throttled to exactly 300 ms/frame under MCP, with or without the assets — BUG-017); no phone test; no lift animation; Crystal is visibly the weakest (BUG-015); hold scale undecided (BUG-016); UI architecture (Phase 4) not started.
- Reviewer attention: (a) is a Parts builder an acceptable interim route versus waiting for D-012, given 806 parts for the set? (b) `DisplayAnimator` runs one Heartbeat loop over every tagged instance and calls `IsDescendantOf` per instance per frame — fine at ~150 instances, should it be bucketed before pets arrive? (c) with StreamingEnabled a Model replicates before its parts (cause of BUG-018) — the same trap will apply to farms and pets.

### Review fix, second pass on 2026-12-06 (answers the review of `f8b0884`)
- **Builder**: transactional (off-tree build, validate, swap, keep previous on failure) with automated validation of root part, grip, welds, part count, dimensions, anchoring, collision flags, emitters, lights, grip-zone clearance. Tested with a forced validation failure and a forced runtime error.
- **Models**: Crystal, Flame, Neon Energy reworked; other seven unchanged. Part counts now 52/60/60/148/124/84/106/62/86/146.
- **Hold test, all ten**: overlap query on a blocky R15 rig and the owner's avatar. Scale 1.0 is clean for every tier (Galaxy needs 0.15 outward); 0.8 makes four tiers touch the leg. Stored as `HoldScale` / `HoldOffset` attributes - no game code reads them yet.
- **DisplayAnimator**: no `WaitForChild`, lazy resolution in a 0.5 s cull pass, distance cull 220 studs, pulses at 20 Hz, one Heartbeat, stats as script attributes. Measured 3.23 ms per Heartbeat for 352 updates on a throttled Studio client (worst case).
- **Not done / not tested**: real frame rate (BUG-017), mobile, stream-out/in cycle, other avatars and accessories (BUG-024), lift animation, shop thumbnail. Status stays PROTOTYPE; the owner has not approved any tier.
- Bug statuses BUG-015..024: `BUG_REPORT.md` is the single source.
- Reviewer attention: (a) is 3.2 ms for 352 per-instance updates a reason to batch neon pulses per ring before going further? (b) validation limits live in the builder (`LIMITS`) - should they move to a shared config so eggs and pets reuse them? (c) scale 1.0 means a dumbbell 61-107 % of character height - design opinion wanted.

## 10. Important decisions

Full list in `DECISIONS.md`. Ones worth a reviewer's opinion:
- **D-004** own DataService instead of ProfileStore-style library.
- **D-008** plain doubles for currency vs. the brief's "Qi+ without precision loss" (open).
- **D-006** farm plot index is per session; farm contents will be saved in the profile.
- **D-015** how Studio-only content gets into git (open).

## 11. Recommended next task

1. Owner: save the place, set Max Players 5, enable Studio API access, install git (or approve its install).
2. Run the Live data tests (BUG-001) before any system that grants currency is built.
3. Then Phase 2: farm art and hub rebuild around the five farms; in parallel decide D-008 before Phase 3 (training) starts granting Leg Power.

## 12. Questions for the reviewer

1. Is the session-lock logic in `loadLive` / `saveLive` sound? In particular: lock refresh only happens on save (every 60 s) against a 600 s timeout; and `Release` drops the profile from memory even if the final save failed.
2. Should `PlayerData` replication move to path-based deltas now or when pets arrive?
3. Preferred big-number representation for D-008?
