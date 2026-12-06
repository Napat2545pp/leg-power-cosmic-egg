# CHATGPT HANDOFF — LEG POWER: COSMIC EGG PET WORLD

Last updated: 2026-12-06 by Claude Code. This file is meant to be enough on its own; details are in `ARCHITECTURE.md`, `DECISIONS.md`, `BUG_REPORT.md`, `PROGRESS.md`.

Status words: **tested** = ran in a Roblox Studio playtest and the result is recorded here. **untested** = code exists, never exercised. **planned** = nothing exists.

## 1. What the game is

An original Roblox simulator. Loop: train with dumbbells → Leg Power + XP → higher jumps → reach egg areas → hatch pets → place pets on your farm → passive coins → upgrades → new worlds → rebirth.
One shared world per server, **max 5 players, 5 personal farms**; each farm has a house, pet display platforms and a training zone in front of it. Progression goes through 8 worlds from Greenland to Infinite Universe. Planned content: 12 eggs, 100+ pets, 10 dumbbell tiers, Robux monetisation through MarketplaceService.

**Only the foundation exists.** There is no training, jumping, egg, pet, economy, world, rebirth, quest, monetisation or designed UI yet.

## 2. Current phase

Phase 1 (Foundation) — implemented and tested with one player in Studio, with the gaps listed in §7. Phase 2 (Farm World) is paused by the owner. Current activity (2026-12-06): real asset production, starting with Dumbbells V2 — **APPROVED by the owner on 2026-12-06 for visual design, all ten tiers (D-022)**, after it had been through the final QC gate (`f84bf73`), a fourth hardening pass (`e43c32c`) and a fifth pass with status sync and the BUG-031 exhaustion test (`38e798f`, §9) and an owner look in Play (§9, last entry). Technical QC items remain open. Eggs and Pets: **NOT STARTED** (they wait for the owner's instruction).

### Current status
| Item | Current value (verified 2026-12-06 with `git status`, `git rev-parse`, `git ls-remote origin`) |
|---|---|
| Current branch | `feature/reference-study` |
| Current remote commit | `4d3ae7f617e162dab0240be1d726bd8c8430d0e2` (short `4d3ae7f`) - owner approval record (D-022) + QC capture set |
| Push status | **PUSHED** to `origin/feature/reference-study` (local HEAD and `git ls-remote` checked separately; both `4d3ae7f`) |
| Parent commit | `5e390c6fba70aaa1b7593871148c335fa0ec8df5` (short `5e390c6`) - pass 6: documentation status sync |
| Merge status | **NOT MERGED** into `main` or `develop` (both at `fcb5f4e90868c8031e063194f04cdaabde036999`) |
| Dumbbells V2 | **APPROVED - Visual Design, all ten tiers** (owner, 2026-12-06, D-022). This does NOT mean technical QC is complete - see the canonical status list |
| Eggs / Pets | **NOT STARTED** |

Recent history of this branch: `f84bf73` third pass (final QC gate) → `e43c32c` fourth pass (QC hardening) → `38e798f` fifth pass (status sync + BUG-031 exhaustion test) → `5e390c6` pass 6 (documentation status sync) → `4d3ae7f` owner approval record (D-022) + QC capture set. This table was last corrected in the post-D-022 documentation cleanup, written after `4d3ae7f`. A commit cannot name its own hash, so if `git log` shows a commit after `4d3ae7f`, it contains only that cleanup; compare with `git ls-remote origin` to see whether it is pushed. Nothing is committed or pushed without the owner's approval.

**Canonical status after D-022 (use these words everywhere; anything older that differs is HISTORICAL):**

| Item | Status |
|---|---|
| Dumbbells V2 | **APPROVED - Visual Design, all ten tiers.** Owner, verbatim: "APPROVED ทั้ง 10". Build method is still Parts (D-016); the approval is of the look, not a statement that technical QC is complete |
| BUG-015 | **CLOSED** - owner approved all ten tiers |
| BUG-016 | Idle carry at `HoldScale` 1.0 **accepted**. This is Claude Code's interpretation of the owner's approval (the owner saw tier 1 held), not a separate explicit owner decision |
| BUG-017 | **OPEN** - frame rate NOT MEASURED |
| BUG-028 | **PARTLY DONE** - 16 captures exist; neutral lighting, a front/side pair per tier, HUD-free frames and lift poses are outstanding |
| Mobile | **NOT TESTED** |
| Layered clothing / accessories | **NOT TESTED** |
| D-018 | **OPEN** - lift pose decision |
| D-021 | **OPEN PROPOSAL** - pet performance budget not yet approved or implemented |
| D-015 | **OPEN** - Studio-to-Git workflow |
| Eggs / Pets | **NOT STARTED** |


How to read status in this file: **Code reviewed** = read only; **TESTED** = ran in Studio, result recorded; **NOT TESTED / NOT MEASURED** = not done; **APPROVED** = owner only (so far: the visual design of the ten Dumbbells V2 tiers, D-022).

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
| `Game/ReplicatedStorage/Config/AssetValidationConfig.luau` | Validation limits for asset builders: shared rules + per-family blocks (data only) |
| `Game/StarterPlayer/StarterPlayerScripts/Client/DisplayAnimator.client.luau` | Cosmetic tag-driven motion (LPDisplay / LPPulse / LPSpin), client only |
| `tools/builders/build_dumbbells_v2.luau` | Edit-mode generator for `Dumbbells_v2` + `Showcase_v2`; transactional, self-validating |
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
- Git (verified 2026-12-06 with `git ls-remote origin`): `main` and `develop` at `fcb5f4e`; `feature/reference-study` at **`4d3ae7f617e162dab0240be1d726bd8c8430d0e2`** (`4d3ae7f`) on `origin` - **PUSHED** 2026-12-06 with the owner's approval, parent `5e390c6fba70aaa1b7593871148c335fa0ec8df5` (history: `f8b0884` prototype → `feb5f84` status docs → `a3e2e8c` review fix → `f84bf73` final QC gate → `e43c32c` fourth-pass QC hardening → `38e798f` fifth-pass status sync + BUG-031 exhaustion test → `5e390c6` pass-6 documentation sync → `4d3ae7f` owner approval record D-022 + QC capture set). **NOT MERGED** into `main` or `develop`. Later work: see "Current status" in §2; all three branches on `origin` (`https://github.com/Napat2545pp/leg-power-cosmic-egg`). `feature/farm-world` (`a06ebf0`) exists only as a local branch name; its commit is inside `feature/reference-study`.

## 7. Untested — please review these with extra care

1. **Live DataStore path** in `PlayerDataService.luau` (`loadLive`, `saveLive`, session lock, autosave loop, `BindToClose`). Never executed.
2. Two or more real clients; leave-and-rejoin in one server.
3. `reconcile` against an old or malformed save (only a fresh profile was loaded).
4. Farm visuals: Studio screenshots came back black, so the blockouts were verified by attributes and positions, not by eye.

## 8. Known bugs

See `BUG_REPORT.md` (BUG-001 … BUG-031; BUG-015..031 are the Dumbbells V2 set and that table is their single source). Highest: BUG-001 Live data untested, BUG-002 place unsaved, BUG-003 MaxPlayers is 30 in place settings.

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

### HISTORICAL (first pass) — Dumbbells V2 prototype (committed as `f8b0884`; pushed to `origin/feature/reference-study` together with the follow-up status commit (verify with `git log origin/feature/reference-study`))
- *This entry describes the first pass. Its test statements and gaps were superseded by the two entries below.*
- What a reviewer can and cannot see: the 3D models are **not** in this repository; they exist only in the owner's unsaved Studio place. In git are the builder script that generates them, the animator script, the documents and 8 PNG captures in `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06/`.
- Status vocabulary changed to NOT STARTED / IN PROGRESS / PROTOTYPE / IMPLEMENTED / TESTED / APPROVED (`Documentation/DESIGN_STANDARD.md`).
- New code: `tools/builders/build_dumbbells_v2.luau` (Edit-mode builder, creates only `Dumbbells_v2` and `Showcase_v2`), `Game/StarterPlayer/StarterPlayerScripts/Client/DisplayAnimator.client.luau` (cosmetic, tag-driven, no remotes). No server code, remote, or data shape changed.
- Built in Studio: 10 dumbbells, 52–146 parts each, each with `Handle` + `Grip`; tiers and hero features in `Documentation/DUMBBELLS_V2.md` §4. v1 kept as backup.
- Tests with real results (one player, Studio): all ten have grip and zero unwelded parts; Toxic Core (scale 1.0) and Divine (scale 0.8) held in `RightHand`, handle 0.150 stud from the hand; display motion 10/10; pulse and orbit measured; 16/16 emitters enabled; no script errors.
- Honest gaps: performance not measured (Studio was throttled to exactly 300 ms/frame under MCP, with or without the assets — BUG-017); no phone test; no lift animation; Crystal is visibly the weakest (BUG-015); hold scale undecided (BUG-016); UI architecture (Phase 4) not started.
- Reviewer attention: (a) is a Parts builder an acceptable interim route versus waiting for D-012, given 806 parts for the set? (b) `DisplayAnimator` runs one Heartbeat loop over every tagged instance and calls `IsDescendantOf` per instance per frame — fine at ~150 instances, should it be bucketed before pets arrive? (c) with StreamingEnabled a Model replicates before its parts (cause of BUG-018) — the same trap will apply to farms and pets.

### HISTORICAL — Review fix, second pass on 2026-12-06 (answers the review of `f8b0884`; committed as `a3e2e8c`, pushed)
- **Builder**: transactional (off-tree build, validate, swap, keep previous on failure) with automated validation of root part, grip, welds, part count, dimensions, anchoring, collision flags, emitters, lights, grip-zone clearance. Tested with a forced validation failure and a forced runtime error.
- **Models**: Crystal, Flame, Neon Energy reworked; other seven unchanged. Part counts now 52/60/60/148/124/84/106/62/86/146.
- **Hold test, all ten**: overlap query on a blocky R15 rig and the owner's avatar. Scale 1.0 is clean for every tier (Galaxy needs 0.15 outward); 0.8 makes four tiers touch the leg. Stored as `HoldScale` / `HoldOffset` attributes - no game code reads them yet.
- **DisplayAnimator**: no `WaitForChild`, lazy resolution in a 0.5 s cull pass, distance cull 220 studs, pulses at 20 Hz, one Heartbeat, stats as script attributes. Measured 3.23 ms per Heartbeat for 352 updates on a throttled Studio client (worst case).
- **Not done / not tested**: real frame rate (BUG-017), mobile, stream-out/in cycle, other avatars and accessories (BUG-024), lift animation, shop thumbnail. Status stays PROTOTYPE; the owner has not approved any tier.
- Bug statuses BUG-015..024: `BUG_REPORT.md` is the single source.
- Reviewer attention: (a) is 3.2 ms for 352 per-instance updates a reason to batch neon pulses per ring before going further? (b) validation limits live in the builder (`LIMITS`) - should they move to a shared config so eggs and pets reuse them? (c) scale 1.0 means a dumbbell 61-107 % of character height - design opinion wanted. *(a) and (b) are answered in the next entry.*

### HISTORICAL — Final QC gate before Eggs, third pass on 2026-12-06 (committed as `f84bf73`, **pushed** to `origin/feature/reference-study`)
Full record with pasted outputs: `Documentation/DUMBBELLS_V2.md` §9. No model geometry, gameplay system, remote, data field or UI changed. No egg or pet exists.

| Task | State | Result |
|---|---|---|
| 1 Builder transaction | TESTED | Unique backup names, no yield in the swap, both containers installed and verified before the previous ones are destroyed, rollback on any swap error, stale backups reported and never destroyed. Six runs: config missing → `BUILD FAILED`; forced validation failure and injected defects → `VALIDATION FAILED`; forced build error → `BUILD FAILED`; forced swap error → `SWAP FAILED / ROLLED BACK` (rollback verified); normal → `APPLIED`. Previous v2 instances and v1 fingerprints identical after every failure. |
| 2 Validation | TESTED | Added: weld-graph flood fill from `Handle`, joint enabled / both parts in model, Grip position and rotation, exact marked sleeve, HoldScale / HoldOffset ranges, light class / shadows / range / brightness, emitter enabled / rate, showcase counts and attributes, v1 fingerprint. `defects` mode produced 10 distinct FAIL reasons; normal run PASS ×10. |
| 3 Shared config | Done, TESTED (load + fail-closed) | `Game/ReplicatedStorage/Config/AssetValidationConfig.luau`: `Shared`, `Families.Dumbbell` (in use), `Families.Egg` / `Families.Pet` (proposals, config only). Synced by `tools/sync`. |
| 4 Stream-out / in | TESTED | Real stream-out (client descendants 3854 → 20) and back, 4 cycles: Registered 158 → 10 → 158 every time, Active 10/8/140 → 0/0/0 → 10/8/140, one Heartbeat copy. Registry no longer references ReplicatedStorage templates. |
| 5 Performance | Script cost MEASURED; **frame rate NOT MEASURED** | A 0.004 ms, B 1.7–1.9 ms, C 1.8–2.0 ms per Heartbeat (max 3.9) on a render-throttled client (constant 250 ms frames, also when empty). Cost is display-root and spin-weld writes, not pulses; Neon Energy pulse left unchanged. BUG-017 open. |
| 6 Hold follow-up | TESTED (static, overlap query) | Idle carry clean on 5 body scales + owner avatar, all ten tiers; values unchanged. Curl poses clip on every body at scale 1.0; extended-arm lifts are clean (BUG-027). Layered clothing / catalogue accessories NOT TESTED. |
| 7 Visual review | **NOT DONE** | No model changed. New capture set not taken: Studio window was minimised (BUG-028). The four review-fix captures are untouched. |
| 8 Docs | Done | This file, CURRENT_TASK, PROGRESS, BUG_REPORT (BUG-015..029), DUMBBELLS_V2 §9, DESIGN_STANDARD §2c, ASSET / ANIMATION / VFX manifests. |

Claude Code's own assessment: **PROTOTYPE — engineering side ready for owner review; not complete as a QC gate** because frame rate (BUG-017) and the capture set (BUG-028) need the owner's Studio window visible. Not APPROVED.

Reviewer attention: (a) `snapshot()` fingerprint is a rolling hash of names, classes and part placement - enough to prove v1 untouched, or should it include colours/materials? (b) the 5 s `rescan()` in `DisplayAnimator` iterates all tagged instances - acceptable as a safety net at pet scale, or drop it and rely on tag signals only? (c) BUG-027: should the training animation be specified as an extended-arm lift family, or should held scale drop during curls? (d) Egg / Pet numbers in the config are proposals - please challenge them before any egg is built. *All four are answered in the next entry.*

### HISTORICAL — QC hardening, fourth pass on 2026-12-06 (answers the review of `f84bf73`; committed as `e43c32c`, **pushed**)
Full record with pasted outputs: `Documentation/DUMBBELLS_V2.md` §10. No model geometry, gameplay system, remote, data field or UI changed. No egg or pet exists. `HoldScale` values unchanged.

| Task | State | Result |
|---|---|---|
| 1 `snapshot()` | TESTED | Canonical sorted text per instance (path, class, part / attachment / joint / constraint / light / emitter properties, attributes, tags), compared as a whole string. Self-test 78/78: identical for the same model, detects property change, add, delete, rename, reparent. Limitation documented: unlisted properties are not compared. |
| 2 Joint validation | TESTED | Allowlist `Weld`, `WeldConstraint` (exact class). Any other JointInstance / Constraint fails with the class named and never counts as a connection. Injected Motor6D x2, RigidConstraint, RopeConstraint, HingeConstraint, an orphan part and a Motor6D-only part: all reported. Normal run PASS ×10. |
| 3 Failure paths | TESTED (5 new) | Error after folder install, error after showcase install, real verification failure → `SWAP FAILED / ROLLED BACK`, old instances and names intact, no leftovers. Rollback failure → `(INCOMPLETE - manual check needed)`, previous version alive under backup names, exact rename instructions printed and verified by hand. Backup-name collision → existing container left alone, new suffix, `APPLIED`. One branch (no free name after 8 attempts) was Code reviewed only in this pass; TESTED in the next entry. |
| 4 Animator stress | MEASURED (script cost, render-throttled client) | 10 / 50 / 100 / 250 simulated 12-part models: 0.38 / 2.09 / 5.02 / 16.9 ms per Heartbeat; registry exact, back to baseline after removal and churn; rescan ≤ 0.8 ms up to 410 entries, 4.9 ms worst at 1010 - kept. Frame rate NOT MEASURED. |
| 5 Egg / Pet proposals | Config only | Egg 1–15 target / 30 max parts, 2 emitters, 10–20 /s, 0–1 light. Pet 1–20 / 30, 1 emitter, 4–8 /s, 0–1 light. Separate `ActiveBudgets`: 8 active pets per player, 40 per server, 25 (max 50) animated models per client, VFX totals. All `PROPOSAL`. |
| 6 BUG-027 / D-018 | Docs | Per-pose wording: front raise +15° abduction, side raise, overhead press tested clean; front raise without abduction 57/60; half press 55/60; curls collide. D-018 stays open. |
| 7 Docs / git status | Done | `f84bf73` shown as pushed everywhere in the latest status; older "not pushed" lines are inside entries marked historical. |

Status: **PROTOTYPE**. Not APPROVED. Still NOT MEASURED: frame rate (BUG-017). Still NOT DONE: new capture set (BUG-028). Still NOT TESTED: mobile, layered clothing, catalogue accessories. Eggs not started.

Note: the owner saved the Studio place to a local file (`Roblox Map Trian.rbxl`, in the repository folder, untracked). It is **not in git**; D-015 (how Studio content reaches git) is still open, so a reviewer still sees scripts and documents only.

Reviewer attention: (a) is the snapshot property table sufficient, or should class-specific Constraint settings be added before eggs use it? (b) `LPDisplay` writes the root CFrame every Heartbeat (BUG-030) - pets that move need a different driver; opinion on design before pets? (c) the active-pet budget rests on a throttled-client measurement - what would you want measured before accepting 8 per player?

### HISTORICAL — Status sync and BUG-031 test, fifth pass on 2026-12-06 (answers the review of `e43c32c`; committed as `38e798f`, **pushed**)
Git and status: see "Current status" in §2. Scope: documentation status corrections and one isolated builder test hook. No model, gameplay, data, remote, economy, training, jump or UI change; `HoldScale` unchanged; `Dumbbells_v1` untouched; place not saved or published; no merge.

| Task | State | Result |
|---|---|---|
| 1 Status documents | Done | Current-status sections of this file, `CURRENT_TASK.md`, `PROGRESS.md`, `Documentation/DUMBBELLS_V2.md` stated `e43c32c` PUSHED, parent `f84bf73` (HISTORICAL: the remote commit at that time; corrected to `38e798f` in pass 6), no merge, PROTOTYPE, Eggs / Pets NOT STARTED. "Not pushed" wording survives only in entries marked historical. |
| 2 Outstanding statuses | Unchanged | BUG-017 NOT MEASURED, BUG-028 NOT DONE, mobile NOT TESTED, layered clothing / accessories NOT TESTED, D-018 OPEN, D-021 OPEN PROPOSAL (not enforced). |
| 3 BUG-031 | **TESTED** (Studio, Edit mode, run by Claude Code) | New hook `backup_exhaustion` forces the eight candidate suffixes to `QCEXH01..08`; the harness first creates eight real colliding containers (4 in `Equipment`, 4 in `Workspace`). Builder returned `SWAP FAILED - no free backup name after 8 attempts`; old `Dumbbells_v2` / `Showcase_v2` same instances, names and descendants; no temporary container left; the eight collision objects untouched; 11/11 checks PASS. Output in `Documentation/DUMBBELLS_V2.md` §11. The normal naming logic was not changed. |

Limits of the BUG-031 test, stated plainly: identity was checked by instance and descendant debug ids and counts, not by a property-by-property snapshot of the old v2 containers; the eight collisions were forced by the hook (eight natural random collisions cannot be produced); run once. The reviewer has not run Studio; all outputs are from Claude Code's session.

### HISTORICAL — Documentation fix, pass 6 on 2026-12-06 (answers the review of `38e798f`; committed as `5e390c6`, **pushed**)
Documentation only. Current-status sections of this file (§2 table, §6 Git line, §11), `CURRENT_TASK.md`, `PROGRESS.md` and `Documentation/DUMBBELLS_V2.md` §11.1 now name `38e798f` as the current remote commit and `e43c32c` as its parent. `BUG_REPORT.md` and `DECISIONS.md` were inspected and needed no change. No code, builder, model, Studio or place change; no test was run in this pass.

Statuses, unchanged: BUG-031 stays **CLOSED - TESTED** (Studio Edit mode, 11/11 checks PASS) with its limits: eight collisions forced by the isolated test hook; old V2 containers checked by instance identity, names, descendant ids and counts, not a complete property snapshot; executed once; ChatGPT has not independently executed the Studio test. BUG-017 frame rate NOT MEASURED; BUG-028 QC captures NOT DONE; mobile NOT TESTED; layered clothing / accessories NOT TESTED; D-018 OPEN (owner decision); D-021 OPEN PROPOSAL, not implemented or enforced; BUG-015 / BUG-016 owner review / decision pending; D-015 Studio-to-Git workflow OPEN. Dumbbells V2: **PROTOTYPE**, not APPROVED. Eggs / Pets: NOT STARTED.

### Owner look, capture set, frame-rate probes and owner approval on 2026-12-06 (committed as `4d3ae7f`, **pushed**)
Record: `Documentation/DUMBBELLS_V2.md` §12. No code, builder or stored-model change.
- Owner visual review (2026-12-06, in a Play session): Claude Code moved the owner's character to `Workspace.Showcase_v2` and attached a temporary copy of tier 1 to the right hand. The owner then wrote, verbatim: "เค ยืนยันทำต่อได้เลย ผมโอเคละ" ("OK, confirmed, carry on, I'm fine with it"). Recorded as: **owner looked and is satisfied enough to continue QC**. It is NOT recorded as the formal status APPROVED - the owner did not name tiers, BUG-015, BUG-016 or D-018; Claude Code asked for an explicit decision. Status stayed **PROTOTYPE** at that moment. **Asked explicitly "confirm changing Dumbbells V2, all 10 tiers, to APPROVED?", the owner then answered, verbatim: "APPROVED ทั้ง 10" ("APPROVED, all ten"). Status is now APPROVED for visual design (D-022).**
- Capture set: 16 JPG files in `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06_qc_capture_set/` taken with the Studio capture tool during that Play session (window visible): overview, silhouette board, angled row, one close-up per tier (tier 4 twice: front and end-on), held tier 1 (front) and held tier 10 (side) on the owner's avatar. Limits: the place's normal lighting, not a neutral rig; the debug HUD is in frame; display models spin, so each close-up is whatever angle the model had - no systematic front/side pair per tier; no lift pose (none exists). One capture with a neighbouring spinning model across the lens was discarded. BUG-028 is now PARTLY DONE.
- Frame rate: still **NOT MEASURED**. Probes in the same session: `RenderStepped` gave exactly 20.0 fps (50 ms) with the Studio window visible but not focused, and 3.3 fps (302 ms) for an empty-sky view and for the whole showcase alike once the window was covered - both are Studio background throttles, not rendering cost. A client-side watcher was left running in that Play session: when the window becomes focused and unthrottled it runs three 8-second scenes (A farm, B whole showcase + held Divine, C close view) and writes the result to the `QCFpsResult` attribute of the player. No result existed when this was written.
- Unchanged at the time of the look: BUG-031 closed (tested, stated limits); mobile, layered clothing / accessories NOT TESTED; D-018 OPEN; D-021 OPEN PROPOSAL; D-015 OPEN; Eggs / Pets NOT STARTED. BUG-015 / BUG-016 were still pending then (HISTORICAL) and were settled by the approval in the next bullet.
- **Owner approval (D-022).** Owner, verbatim: "APPROVED ทั้ง 10". What the approval covers: the look of the ten tiers as built - silhouette, materials, effects, identity - which the owner saw in `Workspace.Showcase_v2` in Play, plus tier 1 held on the owner's avatar at `HoldScale` 1.0 (tier 10 was put in the hand afterwards for captures). What it does not close: frame rate NOT MEASURED (BUG-017); capture set PARTLY DONE (BUG-028); mobile NOT TESTED; layered clothing / accessories NOT TESTED; lift-pose family D-018 OPEN (no training animation exists and none was shown); D-021 OPEN PROPOSAL; D-015 OPEN. Approval does not start Eggs / Pets: they are still NOT STARTED and wait for the owner's instruction. The showcase title in Studio still reads "PROTOTYPE" because it is written by the builder, which was not changed. BUG-015 closed; BUG-016 idle-carry size accepted (Claude Code's reading).

### Post-D-022 documentation cleanup on 2026-12-06 (answers the review of `4d3ae7f`)
Documentation only. Ten documents audited against D-022; current-status sections use the canonical status list in §2; pass records are labelled HISTORICAL with their test results kept; the next-phase work order is in §11 and is not started. `DESIGN_STANDARD.md` now says an APPROVED status carries its scope. No Luau, builder, stored model, Workspace, ReplicatedStorage or place change; nothing run in Studio.

### LATEST — World 1 GREENLAND Milestone A on 2026-12-06 (after `4d3ae7f`; NOT committed when written)
The owner changed direction (D-023): build the real world, environment and complete UI; isolated asset prototypes and the Eggs-first order are no longer the next step.
- Builder `tools/builders/build_world1_greenland.luau` (Part-based, deterministic, no asset IDs, no mesh generator, nothing published) creates `Workspace.World.Greenland` (attributes `GeneratedBy`, `BuildVersion` 1): 1007 parts, 1256 descendants - `LaunchPlaza` (three tiers), `CosmicEggLandmark`, `PlazaRim` (two display-only leaderboards, daily chest), `Paths` (ring path, radial paths), `Lamps` (26), `Services` (`TrainingShop` 63 deg, `EggShop` 351 deg, `UpgradeWorkshop` 207 deg, `RebirthShrine` 288 deg, `PondDeck` 135 deg; each has attribute `ServiceId`, a pad and an `InteractRing` with attribute `Interact`), `PortalRise` (round terrace radius 41 at z = -224, 12 stairs, `Gates/Gate1..8` with attributes `WorldId`, `WorldName`, `Locked`; eight different frame shapes; gate 1 lit, 2-8 dormant; `PortalPad` attribute `Interact`). It builds off-tree and installs only on success; a rerun replaces only its own previous copy and refuses to touch a `Greenland` it did not generate.
- Other changes the builder made to the Studio place (moved, not deleted): the nine child folders of the old hub `Workspace.World.MainSpawn` went to `ServerStorage.Archive_OldHub` (27 old trees stay in place, 7 that stood inside new footprints are in `Archive_OldHub.Trees_moved`); the fallback `Workspace.SpawnLocation` moved to (0, 17.95, 22) with its old CFrame kept in attribute `OriginalCFrame`; terrain material Grass -> LeafyGrass under 132 footprints including 15 farm pads / mats (removes the grass blades of BUG-013; terrain shape unchanged). Farm models, `SpawnPoint`s, training zones, remotes, services, data template, `StreamingEnabled`, MaxPlayers and Dumbbells V2: not edited. Place NOT saved, NOT published - the result lives only in the owner's open Studio session until the owner saves.
- TESTED (one Studio Play session, one player, Mock data, 2026-12-06): server log `[Main] ... server ready`, `[Farm] lNaPaTl -> Farm1 (4 free)`; player stood at Farm1 `SpawnPoint`; character placed on the terrace, then `TestBridge:Invoke("FarmService", "TeleportHome", player)` returned true and the character was back at Farm1; rays down hit plaza tier 3 (y 17.6), a stair (y 21.0), the terrace (y 26.0), the portal path (y 14.4). No new Output error (the known avatar `ContentId` line appeared). NOT TESTED: walking the routes by hand, collisions of every building, mobile, frame rate, more than one player, streaming-in behaviour of the new parts.
- Seen in the captures and left open: Egg Shop door mostly hidden by the nest (BUG-033); a wing of gate 3 pokes through gate 4 (BUG-033); farm paths stop at r 86 before the training zones; farms are still the grey-box houses (Milestone B); interact rings and gates are visual only - no ProximityPrompt, no teleport, no shop logic; leaderboards show "No data yet".
- Captures: `REFERENCE_SCREENSHOTS/world1_greenland/2026-12-06_milestone_a/`.
- UI inventory: `StarterGui` is empty; none of the 12 planned modules (Theme, UIComponents, WindowController, Button, WindowShell, ItemCard, Tabs, StatRow, Ribbon, Toast, ResponsiveController, UIAnimationController) and none of the 20 windows exist - all NOT STARTED. Only the temporary debug HUD in `Main.client.luau` exists.
- Milestones (D-023): A World 1 structure - **PROTOTYPE**, built, captured, sanity-tested as above, waiting for the owner's look; B World 1 environment art (farm houses, fences, NPCs, trees / rocks / crystals / flowers, props, rim, waterfalls) - NOT STARTED; C UI foundation - NOT STARTED; D 20 windows - NOT STARTED; E Worlds 2-8 - NOT STARTED (only their gates exist); F integration - NOT STARTED.
- Deviations from `Documentation/MAP_VISUAL_DIRECTION.md`, recorded in D-024: shrine at 288 deg (not 279) to clear the portal path; Portal Rise is a round terrace with the gates on an arc because the flat gap between the north hills is about 80 studs; farm plots not yet rebuilt.

## 10. Important decisions

Full list in `DECISIONS.md`. Ones worth a reviewer's opinion:
- **D-004** own DataService instead of ProfileStore-style library.
- **D-008** plain doubles for currency vs. the brief's "Qi+ without precision loss" (open).
- **D-006** farm plot index is per session; farm contents will be saved in the profile.
- **D-015** how Studio-only content gets into git (open).

## 11. Recommended next task

**Superseded by D-023 (2026-12-06): next is World 1 Milestone B (environment art), then Milestone C (UI foundation). The Eggs-first order below is HISTORICAL.**

Current gate: **Dumbbells V2 is APPROVED - Visual Design, all ten tiers (D-022). Its technical QC is not complete (canonical list in §2). Eggs / Pets are NOT STARTED and start only on the owner's instruction.**

**Recommended work order for the next phase (recommendation of the reviewer and Claude Code; documented only, NOT started, and it starts only on the owner's instruction):**
1. Eggs asset design and Egg builder.
2. Egg asset validation and Studio QC.
3. Egg opening animation and hatch presentation.
4. D-021 decision (pet performance budget) before any Pet Runtime is implemented.
5. Pet models and Pet Runtime.
6. Pet follow animation and performance budget.
7. Integration and gameplay testing.

The remaining Dumbbells technical QC (BUG-017, BUG-028, mobile, layered clothing / accessories, D-018) can continue alongside Egg asset development. It is **not** treated as completed.

Owner actions:
1. Owner, with the Studio window focused during a Play session: let Claude Code run the frame-rate scenes (closes BUG-017) and finish the capture set (BUG-028: neutral lighting, front/side pairs, HUD-free frames). Decide D-018 (lift pose family, BUG-027).
2. Owner: decide whether the post-D-022 documentation cleanup is committed and pushed (`4d3ae7f` is already pushed); decide D-015 (the owner saved a local `Roblox Map Trian.rbxl`, untracked; Studio changes after that save are in the open session only).
3. Owner: give the instruction to start step 1 of the work order above (Eggs start from `Families.Egg` in `AssetValidationConfig`, a proposal, and the same builder pattern); decide D-021 before step 5.
4. Unchanged older items: set Max Players 5, enable Studio API access, run the Live data tests (BUG-001) before any system that grants currency; decide D-008, D-012, D-013.

## 12. Questions for the reviewer

1. Is the session-lock logic in `loadLive` / `saveLive` sound? In particular: lock refresh only happens on save (every 60 s) against a 600 s timeout; and `Release` drops the profile from memory even if the final save failed.
2. Should `PlayerData` replication move to path-based deltas now or when pets arrive?
3. Preferred big-number representation for D-008?
