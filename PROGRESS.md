# PROGRESS — LEG POWER: COSMIC EGG PET WORLD

Last updated: 2026-12-06

Current brief: "LEG POWER: COSMIC EGG PET WORLD" (confirmed final by the owner on 2026-12-06).
Implemented systems are described in `Documentation/GAME_SYSTEMS.md`.
`README.md`, `TASKS.md`, `Documentation/GAME_DESIGN.md` and `Documentation/SYSTEM_ARCHITECTURE.md` still describe the first brief and are **out of date**.

## Collaboration setup (2026-12-06)

Documents for an external reviewer were added: `CLAUDE.md`, `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `ARCHITECTURE.md`, `DECISIONS.md`, `BUG_REPORT.md`; `README.md` rewritten; `.gitignore` added. Earlier README/PROGRESS are in `Documentation/_archive/`.
Git 2.56.1 is installed; `D:\Roblox` is a repository on `main` with `origin` set to the owner's GitHub URL. The remote was checked after the owner signed in and is empty. First commit `fcb5f4e` is on `main` and `develop`, both pushed to GitHub on 2026-12-06 with the owner's approval.

## Reference study & visual direction (2026-12-06)

Study and documents only. 20 owner screenshots stored in `REFERENCE_STUDY/`; analysis in `REFERENCE_ANALYSIS.md` §3; seven direction documents in `Documentation/` (map, models, animation, UI plan, UI animation, Figma workflow, asset requirements). The reference experience could not be entered by Claude Code, and no motion was observed, so animation and transition specs are our own proposals. UI design is **not** finished — more references are expected. Nothing was built.

A second pass added the manifest set requested by the owner: `WORLD_DESIGN.md`, `ART_DIRECTION.md`, `ANIMATION_MANIFEST.md`, `VFX_MANIFEST.md`, `UI_DESIGN_SYSTEM.md`, `ASSET_MANIFEST.md`, and a per-topic coverage table in `REFERENCE_ANALYSIS.md` §3.0b. No new evidence; of the brief's required documents only `SECURITY_CHECKLIST.md` is still missing.

## Reference Map system (2026-12-06)

`REFERENCE_SCREENSHOTS/` holds six PNG captures of the current map and empty folders for the owner's reference images; `REFERENCE_ANALYSIS.md` is the shared analysis document for the reviewer. Captures showed that farm pads and training mats are buried under terrain grass (BUG-013). Phase 2 is paused at the owner's request; the map was not changed.

## Phase 1 — Foundation

| Item | State |
|---|---|
| Project structure on disk (`Game/`) and in Studio | Done. 9 scripts, synced disk → Studio with `tools/sync`. |
| Farm assignment (server-side, 5 plots, release on leave) | **Tested**, 1 real player + allocator unit tests for 5/6 users. Not tested with 2+ real clients. |
| Spawn at own farm, respawn after death, "go to my farm" remote | **Tested** in a Studio playtest. |
| Rate limiting + junk-argument handling on the one client remote | **Tested**. |
| Data system, Mock mode (load, set, increment, save, client copy) | **Tested**. Rejoin-restore not tested (needs a second join in one server). |
| Data system, Live mode (DataStore, session lock, autosave, BindToClose) | Written, **untested** — place is unpublished. |
| Shared map blockout: 5 farms with house, 4 pet platforms, training zone in front | Built from plain Parts. **Checked by eye later and found faulty**: pads, platforms and training mats are hidden under terrain grass; only houses, posts and signs show (BUG-013). |
| 5-player cap | Enforced by the server (6th player is kicked: no free farm). `Players.MaxPlayers` is still 30 — it is read-only from scripts and must be set in Game Settings. |
| Debug HUD (farm, coins, gems, leg power, level, home button) | **Tested**. Temporary; not the designed UI. |

Playtest result 2026-12-06: 27/27 server checks passed, 3/3 client remote checks passed, no script errors in the output.
One unrelated warning: `rbxassetid://203785492 … Asset type does not match requested type` (source not found in Workspace; not from the new scripts).

## Earlier art work (predates the 5-farm layout)

- Island terrain, Main Spawn hub (`Workspace.World.MainSpawn`), lighting — below the art bar; title sign still reads the old name; 6 portals share one arch mesh.
- 10 first-pass dumbbell models in `ReplicatedStorage.Assets.Equipment.Dumbbells_v1` and `Workspace.Showcase` — Neon and Flame need a redo; no VFX, animation or system hookup.
- 13 assets were published on the owner's account by the Studio mesh generator:
  Tree 91575399127095 · Arch 87411151672030 · Statue 112434675933655 ·
  Dumbbells 100546394758418, 136169589781322, 104107941926484, 105314927877189, 127888464516836, 111045798909066, 94011151217920, 88737297810211, 101870861687888, 98753966897666

## Figma

https://www.figma.com/design/SuQdvosdeBBrRw0V9tQ7E8 — pages 01 Design System and 03 Training Shop (Starter plan: 3 pages max).
Not done: Luau design spec, real mobile layout, prototype click-test, update to the 10-tier list.

## Owner actions

1. **Save the place** (File → Save to Roblox). Everything in Studio is unsaved.
2. Game Settings → Players → Max players = 5.
3. Game Settings → Security → Enable Studio Access to API Services (to test Live data).
4. `asset:read` / `asset:write` MCP scopes (to upload Blender meshes).
5. Decide on paid Luck multipliers (Roblox paid-random-item rules).
7. Optional: install Rojo CLI.

Known bugs: `BUG_REPORT.md`. Four dumbbell textures and one unknown asset id fail to load in playtests (BUG-004, BUG-005).

## Next

Phase 2 — Farm World: real farm art (house, platforms, fences), rebuild the hub around the five farms, fix the title sign and portals.
