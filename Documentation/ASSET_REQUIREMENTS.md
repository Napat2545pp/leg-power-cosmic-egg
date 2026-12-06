# ASSET REQUIREMENTS

What has to be made, how many, and what exists. Status: **exists (first pass)**, **none**. "First pass" assets are below the bar and listed for replacement. Directions: `MODEL_ART_DIRECTION.md`, `MAP_VISUAL_DIRECTION.md`, `ANIMATION_DIRECTION.md`.

Source column: **Gen** = Studio mesh generator (publishes an asset on the owner's account each time), **Parts** = built from Roblox parts by script, **Blender** = blocked until `asset:read/write` is granted (D-012), **Luau** = drawn in code.

## 3D — world

| Asset | Qty | Unique shapes required | Exists | Source | Priority |
|---|---|---|---|---|---|
| Farm plot kit: plinth, fence segment, gate with owner sign, path slab | 1 kit | — | grey-box (faulty, BUG-013) | Parts | P1 |
| Farm house | 1 design + 5 accent colours | 1 (same house per farm is by design; farms are equal) | grey-box | Parts/Gen | P1 |
| Pet display platform (grows with farm level) | 3 level designs | 3 | grey-box | Parts | P1 |
| Coin collector | 1 | 1 | none | Parts/Gen | P1 |
| Training zone: mat, rack, bench, jump pad, banner | 5 pieces | 5 | grey-box | Parts/Gen | P1 |
| Hub centre landmark (cosmic egg on dais) | 1 | 1 | none | Gen + Parts | P1 |
| Service buildings: Training Shop, Egg Shop, Upgrade Workshop, Rebirth Shrine, Pond Deck | 5 | 5 | none | Gen + Parts | P2 |
| NPCs | 5 | 5 | none | Gen | P2 |
| Portals | 8 | 8 | 6 share one arch (BUG-007) | Gen | P2 |
| Leaderboard boards | 3 | 1 frame, 3 headers | 1 display-only board | Parts | P3 |
| Trees | 4 species | 4 | 1 (reused 34×) | Gen | P2 |
| Rocks / crystals / flowers / bushes | 3 / 3 / 3 / 2 | 11 | none | Gen | P3 |
| Lamps, benches, signs, crates, banners | ~8 | 8 | lamps, signs (plain) | Parts | P3 |
| Statues | 2 | 2 | 1 mesh used twice | Gen | P3 |
| Worlds 2–8 environment kits | 7 kits | 7 | none | — | later phases |

## 3D — gameplay

| Asset | Qty | Unique shapes required | Exists | Priority |
|---|---|---|---|---|
| Dumbbells | 10 | 10 | 10 first pass (`Dumbbells_v1`); Neon and Flame off-concept, 4 textures failing (BUG-005, BUG-008) | P1 (redo as v2, keep v1) |
| Eggs | 12 | 12 | none | P2 |
| Pets | 100+ (first batch 12) | every pet | none | P2 |
| Reward items: coin, gem, chest ×3, gift box | 6 | 6 | none | P3 |

## Animation

| Asset | Qty | Exists | Route |
|---|---|---|---|
| Character: train ×3, jump charge/launch/air/land, equip, cheer | 9 | none | Animation assets — route not yet proven (spike needed) |
| NPC idles | 5 | none | client-side procedural or assets |
| Pet motion | system | none | procedural, client |
| Egg hatch sequence | 1 system, 4 intensity levels | none | tweens + VFX |

## VFX

| Asset | Qty | Exists |
|---|---|---|
| Dumbbell ambient (per tier) | 10 | none |
| Jump launch / trail / landing by tier | 5 tiers × 3 | none |
| Hatch rays by rarity | 8 | none |
| Portal idle / ignite | 8 | 1 swirl reused |
| Interactable ring, guide trail, claimable glow | 3 | none |
| UI particles (stars, confetti) | 2 | none |

## UI

| Asset | Qty | Exists |
|---|---|---|
| Design tokens / Theme module | 1 | Figma draft (34 variables); no Luau |
| Components: Button, Window, Card, Tab, StatRow, Ribbon, Toast, Slider, Toggle | 9 | Figma: 4 drafts; Luau: none |
| Windows | 20 | Figma: Training Shop draft; Luau: debug HUD only |
| Icons: currencies 5, menu ~10, rarity 8, misc ~20 | ~45 | 2 Figma drafts |
| Item portraits (dumbbells, eggs, pets) | per item | none — plan: `ViewportFrame` renders of the 3D model, no painted icons |

## Audio

| Asset | Qty | Exists | Note |
|---|---|---|---|
| UI sounds (click, open, close, buy, fail, reward ×4) | ~10 | none | No licensed source yet. Nothing is inserted without verified rights |
| Gameplay (rep, jump, land, hatch, coin) | ~10 | none | same |
| Music | 8 world loops | none | same |

## Totals (rough)
3D unique meshes for world 1 and core gameplay: about 90 before pets; pets add 100+. UI: 20 windows, 9 components, ~45 icons. At today's rate each generated mesh is also a published asset on the owner's account, which is the main reason D-012 needs a decision before volume production.

## Waiting on the owner
D-012 mesh source; audio source; which Robux products exist (affects shop art); first-batch pet list approval.
