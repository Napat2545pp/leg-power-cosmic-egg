# ASSET MANIFEST

Inventory of assets that **exist** on 2026-12-06, where they are, how they were made and what state they are in.
What still has to be made is in `ASSET_REQUIREMENTS.md`.

Quality: **grey-box** (placeholder geometry), **first pass** (made once, below the bar), **approved** (owner accepted). Nothing is approved yet.
All 3D content lives only in the unsaved Studio place (BUG-002), not in git.

## Published Roblox assets (owner's account, created by the Studio mesh generator)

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
