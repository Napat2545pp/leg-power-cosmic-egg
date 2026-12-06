# DECISIONS

Newest at the bottom. Status: **accepted**, **open** (needs the owner), **superseded**.

| ID | Date | Decision | Why | Status |
|---|---|---|---|---|
| D-001 | 2026-12-06 | The "LEG POWER: COSMIC EGG PET WORLD" brief is the current one; earlier briefs (EGG JUMP: PET WORLD, LEG POWER: EGG PET WORLD) are obsolete. | Owner confirmed. | accepted |
| D-002 | 2026-12-06 | Disk `Game/` is the source of truth for scripts; Studio is a build target. Studio-made instances (models, terrain, GUI) are not round-tripped to disk. | Reviewable diffs; Studio content has no text form without Rojo. | accepted |
| D-003 | 2026-12-06 | Sync by a local HTTP bundle + a Studio script (`tools/sync`) until Rojo CLI is installed. | Works today with no installs. One-way and never deletes. | accepted, temporary |
| D-004 | 2026-12-06 | Own compact `PlayerDataService` (UpdateAsync session lock) instead of a third-party library such as ProfileService/ProfileStore. | No external code dependency. **Risk:** Live mode is untested; session-lock edge cases are where such code usually fails. Re-evaluate after the first Live test. | accepted, review requested |
| D-005 | 2026-12-06 | Data mode "Auto": Mock when `PlaceId == 0`, Live otherwise. | DataStores do not work in an unpublished place. | accepted |
| D-006 | 2026-12-06 | Farm ownership is per session (lowest free plot), not saved. Farm *contents* will be saved in the profile and rebuilt on whichever plot the player gets. | Five plots are interchangeable; saving the index would cause conflicts. | accepted |
| D-007 | 2026-12-06 | The 5-player cap is enforced by the server (no free farm → kick) in addition to the place's MaxPlayers. | `Players.MaxPlayers` cannot be set from scripts. | accepted |
| D-008 | 2026-12-06 | Currency values are plain Luau numbers for now. | Simple. **Open problem:** doubles lose integer precision above ~9.0e15, and the brief asks for Qi+ "without precision loss". Needs a decision (mantissa/exponent pair or similar) before EconomyService. | open |
| D-009 | 2026-12-06 | Remotes are created by the server at start, in `ReplicatedStorage.Remotes`. | One place defines them; none can be left unhandled in the place file. | accepted |
| D-010 | 2026-12-06 | Studio-only `ServerStorage.TestBridge` BindableFunction for tests. | A `require` from the command bar/MCP gets a separate module copy and cannot see live state. Not created outside Studio. | accepted |
| D-011 | 2026-12-06 | Spawn via `player.RespawnLocation` + `CharacterAutoLoads = false`, not by moving the character after spawn. | Works with StreamingEnabled; no visible teleport. | accepted |
| D-012 | 2026-12-06 | 3D models so far come from the Studio mesh generator, not Blender. | Open Cloud scopes `asset:read` / `asset:write` are not granted, so Blender exports cannot be uploaded. Side effect: each generated mesh is published on the owner's account. | accepted, temporary |
| D-013 | 2026-12-06 | Paid Luck multipliers are not designed yet. | Must be checked against Roblox paid-random-item policy first. | open |
| D-014 | 2026-12-06 | Git: `main` / `develop` / `feature/*`; no push without owner permission. | Owner's workflow. Git installed and repo initialised 2026-12-06; first commit waits for the owner's review. | accepted |
| D-015 | 2026-12-06 | How Studio-only content reaches the reviewer and git (commit the `.rbxl`, or adopt Rojo with model files) is undecided. | Today a reviewer can see scripts and docs only. | open |
