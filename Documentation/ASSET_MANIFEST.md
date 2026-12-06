# ASSET MANIFEST

Inventory of assets that **exist** on 2026-12-06, where they are, how they were made and what state they are in.
What still has to be made is in `ASSET_REQUIREMENTS.md`.

Quality: **grey-box** (placeholder geometry), **first pass** (made once, below the bar), **approved** (owner accepted). Approved so far: the ten Dumbbells V2 tiers, visual design, 2026-12-06 (D-022).
All 3D content lives only in the unsaved Studio place (BUG-002), not in git.

## Dumbbells V2 (added 2026-12-06) — status vocabulary of `DESIGN_STANDARD.md` §1

Source for all rows: `tools/builders/build_dumbbells_v2.luau` (Roblox Parts, decision D-016). **Asset ID: none** — nothing was published or uploaded. Plan and contract: `DUMBBELLS_V2.md`. Captures: `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06/`.
Instance path prefix: `ReplicatedStorage.Assets.Equipment.Dumbbells_v2.` — display copies (scale 1.4) and grey silhouette copies are in `Workspace.Showcase_v2`.

**The table below is the first-pass record (historical).** Part counts, known issues and test results for Neon Energy, Crystal, Flame and the hold tests were superseded by the two sections under it; current validation output is in `DUMBBELLS_V2.md` §9.3.

| # | Asset Name | Asset ID | Roblox Instance Path | Source | Quality Status | Animation | VFX | Known Issues | Test Result (Studio, 2026-12-06, first pass) |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Basic Iron | none | `…Dumbbells_v2.BasicIron` | builder, 52 parts | APPROVED - Visual Design (D-022); Parts-built | display spin/float only | none (by design) | dark; faceted up close | Seen near + far; grip + welds OK |
| 2 | Heavy Steel | none | `…HeavySteel` | builder, 60 parts | APPROVED - Visual Design (D-022); Parts-built | display only | none (by design) | — | Seen near + far; grip + welds OK |
| 3 | Power Core | none | `…PowerCore` | builder, 60 parts | APPROVED - Visual Design (D-022); Parts-built | core pulse | sparks, light | — | Seen near + far; grip + welds OK |
| 4 | Neon Energy | none | `…NeonEnergy` | builder, 96 parts | APPROVED - Visual Design (D-022); Parts-built | chase pulse on rings | light | 68 pulsing parts — cost unmeasured | Pulse measured 0.28→0.41; grip + welds OK |
| 5 | Crystal | none | `…Crystal` | builder, 86 parts | APPROVED - Visual Design (D-022); Parts-built | heart pulse | sparkles, light | weakest silhouette at first pass (BUG-015, reworked, CLOSED) | Seen near + far; grip + welds OK |
| 6 | Flame | none | `…Flame` | builder, 52 parts | APPROVED - Visual Design (D-022); Parts-built | flame flicker | fire, embers, light | flames are stepped blocks | Seen near + far; grip + welds OK |
| 7 | Frost | none | `…Frost` | builder, 106 parts | APPROVED - Visual Design (D-022); Parts-built | gem pulse | snow, light | — | Seen near + far; grip + welds OK |
| 8 | Toxic Core | none | `…ToxicCore` | builder, 62 parts | APPROVED - Visual Design (D-022); Parts-built | liquid + pipe pulse | bubbles, light | inner head touches leg at scale 1.0 (BUG-016) | **Held by a character in Play** (scale 1.0), handle 0.15 stud from hand, no drift |
| 9 | Galaxy | none | `…Galaxy` | builder, 86 parts | APPROVED - Visual Design (D-022); Parts-built | spinning ring, 2 orbiting moons | star motes, light | ring is thin edge-on | Moon moved 0.704 stud / 0.4 s; grip + welds OK |
| 10 | Divine | none | `…Divine` | builder, 146 parts | APPROVED - Visual Design (D-022); Parts-built | spinning halos, orb pulse | aura, light | widest (5.8 studs); wings near torso when held | **Held in Play** (scale 0.8): halo spinning, orb pulsing, 0 parts drifted |
| — | Showcase v2 | none | `Workspace.Showcase_v2` | builder | PROTOTYPE | `LPDisplay` on 10 models | — | name-plate text renders late after a rebuild | 10/10 display models moving in Play |

Applies to all ten: `Handle` PrimaryPart + `Grip` attachment present, 0 unwelded parts (checked by script in Play); no Output errors in two playtests (only the old BUG-004 warning). **Not tested:** performance (BUG-017), mobile, every tier individually in the hand (only tiers 8 and 10), any lift animation, UI-shop thumbnail rendering (ViewportFrame). HISTORICAL (first pass): "Not APPROVED — owner review pending" when written. Since 2026-12-06: **APPROVED - Visual Design, all ten tiers** (D-022); the Quality column above was updated, the other columns are first-pass records.

### Review fix 2026-12-06 — current state of the ten (supersedes the Test Result column above where it differs)

Rebuilt by the transactional builder; all ten **PASS** automated validation (output in `DUMBBELLS_V2.md` §8.2). Reworked: Neon Energy (now 148 parts), Crystal (124), Flame (84); the other seven unchanged. Every tier was held by an R15 rig in Play at its `HoldScale` / `HoldOffset` (1.0 / 0 for all, Galaxy 1.0 / 0.15): 0 body intersections on a blocky rig and on the owner's avatar; emitters, pulse and spin running while held. HISTORICAL (second pass): Quality Status of all ten stayed PROTOTYPE at that time. Bug status: `BUG_REPORT.md` BUG-015..024. Captures: `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06_review_fix/` (4 PNG).
Still NOT TESTED (as of the review fix; see the QC gate below for what changed): frame rate, mobile, lift animation, shop thumbnail, accessories and other body types, stream-out/in cycle.

### Final QC gate 2026-12-06 (third pass) - current state

No geometry changed; the set was rebuilt by the hardened builder. Quality Status of all ten: **PROTOTYPE** when this was written. **Update 2026-12-06: owner approval given - APPROVED, all ten tiers, visual design (D-022). The Quality column in the table above predates it. Technical QC open: BUG-017, BUG-028 (partly done), mobile, D-018.**

| Aspect | State | Evidence |
|---|---|---|
| Automated validation, all ten + showcase + v1 fingerprints | TESTED - PASS | `DUMBBELLS_V2.md` §9.3 |
| Builder failure paths (5 cases) and normal apply | TESTED | §9.1 |
| Stream-out / stream-in, 4 cycles | TESTED | §9.5 |
| Idle carry on 5 body scales + owner avatar, all ten tiers | TESTED - 0 body hits | §9.7 |
| Lift poses (static) | TESTED - curls clip, extended-arm lifts clean (BUG-027) | §9.7 |
| `DisplayAnimator` script cost, scenarios A/B/C | MEASURED on a render-throttled client | §9.6 |
| Frame rate | NOT MEASURED (BUG-017) | §9.6 |
| New capture set | NOT TAKEN (BUG-028) | §9.8 |
| Mobile, layered clothing / catalogue accessories, shop thumbnail, real animation | NOT TESTED | - |

New source file for validation limits: `Game/ReplicatedStorage/Config/AssetValidationConfig.luau` (in git; a ModuleScript in `ReplicatedStorage.Config` after sync). Asset ID: none - nothing published.
Reminder: the ten models and the showcase exist only in the unsaved Studio place (PlaceId 0). Git holds the script that generates them, not the models.

## Published Roblox assets (owner's account, created by the Studio mesh generator) — v1, superseded for dumbbells, kept as backup

| Asset | Asset ID | Used at | Quality | Issues |
|---|---|---|---|---|
| Tree | 91575399127095 | `ReplicatedStorage.Assets.Environment.Tree`; 34 copies in `Workspace.World.MainSpawn.Trees` | first pass | One species reused; lighter than grass; some stand in farm plots (BUG-014) |
| Arch | 87411151672030 | `…Environment.Arch`; 6 portals | first pass | Same arch on all portals (BUG-007) |
| Statue | 112434675933655 | `…Environment.Statue`; 2 copies | first pass | Used twice |
| BasicDumbbell | 100546394758418 | `ReplicatedStorage.Assets.Equipment.Dumbbells_v1` + `Workspace.Showcase` | first pass | Size/orientation not normalised (applies to all ten) |
| IronDumbbell | 136169589781322 | same | first pass | — |
| PowerDumbbell | 104107941926484 | same | first pass | — |
| NeonDumbbell | 105314927877189 | same | first pass | Off concept (plain round heads); texture 122203886732846 failing (BUG-005) |
| CrystalDumbbell | 127888464516836 | same | first pass | Texture 137513545765141 failing |
| FlameDumbbell | 111045798909066 | same | first pass | Off concept, too small |
| FrostDumbbell | 94011151217920 | same | first pass | — |
| ToxicDumbbell | 88737297810211 | same | first pass | Never checked by eye |
| GalaxyDumbbell | 101870861687888 | same | first pass | Never checked by eye; texture 103499427187380 failing |
| DivineDumbbell | 98753966897666 | same | first pass | Never checked by eye; texture 74530027560575 failing |

Dumbbell names in the brief are Basic Iron, Heavy Steel, Power Core, Neon Energy, Crystal, Flame, Frost, Toxic Core, Galaxy, Divine; the v1 model names above predate that list and will be aligned in v2. `Dumbbells_v1` is kept as backup.

## Part-built content in Studio (no asset IDs)

| Content | Location | Instances | Quality | Issues |
|---|---|---|---|---|
| Island terrain | `Workspace.Terrain` | — | first pass | Hills crowd some farms |
| Farm plots ×5 | `Workspace.Farms.Farm1..5` | 160 | grey-box | Pads and mats hidden under grass (BUG-013) |
| Hub: plaza, wall, lamps, title arch, boards, portal bases, greenery | `Workspace.World.MainSpawn` | 558 | first pass | Flat, old title text, display-only leaderboard |
| Dumbbell showcase | `Workspace.Showcase` | 112 | first pass | Models small, labels overlap |
| Lighting set | `Lighting` | 6 | first pass | — |
| World 1 GREENLAND structure (2026-12-06) | `Workspace.World.Greenland` | 1256 (1007 parts) | **PROTOTYPE** (Milestone A) | Builder `tools/builders/build_world1_greenland.luau`; BUG-033; interactables visual only; captures in `REFERENCE_SCREENSHOTS/world1_greenland/2026-12-06_milestone_a/` |
| Old hub (archived 2026-12-06) | `ServerStorage.Archive_OldHub` | moved from `Workspace.World.MainSpawn` | first pass | Kept as backup; 27 old trees remain in `Workspace.World.MainSpawn.Trees` |

## UI assets

| Asset | Location | Quality |
|---|---|---|
| Debug HUD (built in code) | `Game/StarterPlayer/StarterPlayerScripts/Client/Main.client.luau` | temporary |
| Figma file: tokens (34), text styles (6), components Icon/Dumbbell, Icon/Coin, Price, CloseButton, BuyButton, Tab, ItemCard, Training Shop window | https://www.figma.com/design/SuQdvosdeBBrRw0V9tQ7E8 | first draft, predates current direction |
| Image assets uploaded to Roblox | — | none |

## Other

| Type | Exists |
|---|---|
| Animations | none |
| Sounds / music | none |
| Particle textures | none of our own (emitters use engine defaults) |
| Pets, eggs, NPCs, buildings | none |

## Reference material (not our assets)
`REFERENCE_STUDY/` — 20 owner screenshots of another game, local only, git-ignored. `REFERENCE_SCREENSHOTS/current_map/2026-12-06/` — six captures of our own map, in git.

## Manifest rules
Every new asset gets a row here when it is created: name, asset ID if published, location, source route, quality, known issues. An asset replaced by a new version keeps its row and is marked superseded; it is not deleted from the place until the owner agrees.
