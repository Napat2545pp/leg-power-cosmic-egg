# TASKS — EGG JUMP: PET WORLD

Legend: `[x]` done and tested · `[~]` implemented, unverified · `[ ]` not started · **(owner)** needs manual action

## Phase 0 — Environment inspection
- [x] Inspect project directory (empty)
- [x] Inspect installed tools
- [x] Inspect MCP connections (Roblox Studio connected; Figma absent; Blender via CLI)
- [x] Inspect the open Studio place
- [x] Write README, GAME_DESIGN, SYSTEM_ARCHITECTURE, TASKS, PROGRESS
- [x] Create folder skeleton
- [ ] **(owner)** Approve Phase 1

## Owner actions (blocking items first)
- [ ] **(owner)** Save `Place1` to Roblox (File → Save to Roblox) — required for DataStores, asset uploads, and a real GameId
- [ ] **(owner)** Game Settings → Security → *Enable Studio Access to API Services* (DataStore testing)
- [ ] **(owner)** Assistant Settings → MCP Permissions → *Publish & manage assets*: `asset:read`, `asset:write`; approve upload folder `D:\Roblox\Blender\export` — needed from Phase 2
- [ ] **(owner)** Decide: install Rojo CLI (or stay on MCP push)
- [ ] **(owner)** Decide: install git for version history
- [ ] **(owner)** Decide: connect the Figma connector (or proceed with a written UI spec)

## Phase 1 — Game foundation
- [ ] P1-01 Sync workflow working end to end (Rojo or MCP push)
- [ ] P1-02 Shared: Types, Signal, Trove, NumberFormat, Remotes definition
- [ ] P1-03 GameConfig, EconomyConfig, EquipmentConfig (dumbbell line)
- [ ] P1-04 RateLimiter + remote validation helpers
- [ ] P1-05 DataService (Mock/Test/Live, session lock, retry, autosave, migrations)
- [ ] P1-06 CurrencyService, StatsService + client replica
- [ ] P1-07 TrainingService + TrainingController (one dumbbell station, blockout geometry)
- [ ] P1-08 JumpService + JumpController (stat-scaled jump, charge jump, checkpoint, fall recovery)
- [ ] P1-09 Minimal HUD (coins, gems, strength, jump power, level)
- [ ] P1-10 Spike: player animation route **[verify]**
- [ ] P1-11 Unit tests + remote-abuse test; record in TESTING.md
- [ ] P1-12 ART_DIRECTION.md

## Phase 2 — Original asset pipeline
- [ ] P2-01 Verify mesh limits and import scale from Roblox docs
- [ ] P2-02 Blender `lib/` (primitives, materials, part naming, pivots, GLB export, validation report)
- [ ] P2-03 ASSET_PIPELINE.md (scale, pivot, naming, rig, texture, export conventions)
- [ ] P2-04 5 prototype creatures (render previews → owner review → upload → verify in Studio)
- [ ] P2-05 3 eggs (Forest, Sky, Volcano) with shell fragments for the break
- [ ] P2-06 Dumbbell equipment set (6 tiers)
- [ ] P2-07 Procedural pet rig/animation module

## Phase 3 — Core pet gameplay
- [ ] Egg shop, EggService (single/multi/auto), inventory + caps, equip, followers, index, hatch history

## Phase 4 — Player base
- [ ] Plots, placement, income ticker, collect, base upgrades, offline earnings

## Phase 5 — World and exploration
- [ ] Green Forest complete: gym, platform course, egg areas, checkpoints, unlock gate to World 2

## Phase 6 — Cinematic animation
- [ ] Hatch cinematic (6 intensity tiers, skip), jump/training animations, pet idles, VFX, SFX synthesis

## Phase 7 — UI
- [ ] Design system (Figma or UI_SPEC.md), 10 screens, Luau components, device-simulator pass

## Phase 8 — Content expansion
- [ ] Pets 6 → 105 in batches of ~10, each batch validated; remaining 6 eggs; worlds 2–6

## Phase 9 — Optimization and QA
- [ ] PC / mobile / tablet, multiplayer, save/load, performance, security, economy simulation

## Phase 10 — Release preparation
- [ ] Icon, thumbnail, description, tutorial/onboarding, release checklist — **no publish without owner approval**
