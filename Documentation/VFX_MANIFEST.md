# VFX MANIFEST

Itemised list of visual effects. Status values: none · first pass · made · tested.

## Reference evidence (static only)
Seen in stills: translucent glowing discs under eggs and in front of stalls; a warm glow ring under the gift pile; sparkle glints on a gold pet; spike/aura geometry on two barbells; floating "+XP" text near the character; rainbow gradient on a special egg name; sunburst rays behind shop items (UI).
**Not verifiable:** particle motion, rates, timing, hatch effects, purchase effects, trails. Needs video. Designs below are our own.

## What exists today
| Item | Location | State |
|---|---|---|
| Portal swirl particles | `Workspace.World.MainSpawn.Portals.*.Swirl` | first pass, one design reused on six portals |
| Ambient sparkles | `Workspace.World.MainSpawn.AmbientSparkles` | first pass |
| Total `ParticleEmitter` instances in Workspace | 7 | — |

Everything below is **none**.

## Interaction and world

| ID | Effect | Components | Trigger | Budget |
|---|---|---|---|---|
| VFX-W01 | Interactable ground ring | emissive ring, slow pulse | always, on shops/pads/chests | 0 emitters (mesh + tween) |
| VFX-W02 | Guide trail | chevrons scrolling on the ground toward the next goal | while a goal is active, owner only | Beam/texture scroll |
| VFX-W03 | Claimable glow | rays + 6 sparkles/s | reward ready | 1 emitter |
| VFX-W04 | Portal idle ×8 (unique per world) | swirl, colour and shape by world | portal unlocked | 2 emitters each |
| VFX-W05 | Portal ignite | spiral burst, ring flash | first unlock | burst |
| VFX-W06 | Farm income tick | coin pop above a pet platform | each payout tick, throttled | pooled, ≤ 5 at once |
| VFX-W07 | Own-farm marker | soft beam over the gate, owner only | always | 1 Beam |

## Training and equipment

| ID | Effect | Trigger |
|---|---|---|
| VFX-T01 | Rep pop: "+Leg Power" number, small star burst at the feet | rep validated |
| VFX-T02 | Level up: ring shockwave, upward stars, XP bar flash | level gained |
| VFX-T03–T12 | Dumbbell ambient, one per tier: Basic none · Heavy Steel metal glint · Power Core piston steam · Neon light tubes flicker · Crystal prism glints · Flame embers · Frost snow drift · Toxic bubbles · Galaxy orbiting motes · Divine halo rays | equipped / displayed, ≤ 2 emitters each |

## Jump (five tiers: Starter, Advanced, Epic, Legendary, Cosmic)

| ID | Effect | Scales with tier |
|---|---|---|
| VFX-J01 | Charge: leg glow, rising particles, ground crackle | intensity, colour |
| VFX-J02 | Launch: dust ring, shock ring, speed lines | size, added rings |
| VFX-J03 | Air trail | Trail width, colour, star particles from Epic up |
| VFX-J04 | Landing: impact ring, debris puffs | radius, camera nudge |
| VFX-J05 | World arrival flash | once per first arrival |

## Eggs and pets

| ID | Effect | Notes |
|---|---|---|
| VFX-E01 | Egg stand aura (per egg, 12 designs) | matches the egg's shell theme |
| VFX-E02 | Hatch shake sparks | rate rises with each shake |
| VFX-E03 | Hatch burst by rarity (8 levels) | Common puff → Secret prismatic implosion; duration 0.3–1.5 s |
| VFX-E04 | Rarity ambient on pets (Legendary and above) | 1 emitter, culled beyond 80 studs |
| VFX-E05 | Pet place / pick-up pop | small ring |

## Economy and rewards

| ID | Effect |
|---|---|
| VFX-R01 | Coin / gem fly-to-HUD |
| VFX-R02 | Purchase success burst on the item |
| VFX-R03 | Rebirth: column of light, ring wave across the farm, stat counters reset with a sweep |
| VFX-R04 | Daily reward open: lid pop, rays by reward tier |

UI particles and transitions are in `UI_ANIMATION_SPEC.md`.

## Rules
- Effects support a shape; they never stand in for a missing unique model.
- Hard caps: ≤ 12 world emitters in view, ≤ 300 particles from one effect, textures ≤ 256 px, no effect covers the character for more than 0.3 s.
- All VFX are spawned on clients from replicated state; the server never waits for one.
- "Reduce effects" setting halves rates and removes camera nudges.
- Particle textures must be made by us (drawn or generated); none exist yet.

## Waiting on the owner
Video of reference effects (hatch, purchase, training) for feel; approval of the tier lists above.

## Added 2026-12-06 - Dumbbells V2 emitters (prototype)

Note after D-022 (2026-12-06): the look of these effects on the ten tiers is part of the owner's approval (APPROVED - Visual Design). The Status column below describes how they are made (PROTOTYPE = engine textures, no uploaded texture) and is unchanged. Still not verified: frame rate (BUG-017) and readability on a phone. Egg and pet VFX: NOT STARTED.

All use engine textures (`rbxasset://textures/particles/sparkles_main.dds`, `fire_main.dds`, `smoke_main.dds`); no uploaded texture. Two heads per dumbbell, so rates below are per head. Lights: PointLight, no shadows, one per head.
Test (Studio playtest 2026-12-06): 16 emitters streamed in on the showcase, 16 enabled; no Output errors. Looked at in stills only - particle motion, density and readability on a phone are NOT verified.

| ID | Tier | Emitter (per head) | Rate /s | Extra | Status |
|---|---|---|---|---|---|
| VFX-D03 | Power Core | Sparks | 5 | core pulse, amber light | PROTOTYPE |
| VFX-D04 | Neon Energy | none | 0 | chase pulse on 34 ring segments per head, magenta light | PROTOTYPE |
| VFX-D05 | Crystal | Sparkles | 6 | heart pulse, violet light | PROTOTYPE |
| VFX-D06 | Flame | Fire 12 + Embers 4 | 16 | flame-tongue flicker, orange light | PROTOTYPE |
| VFX-D07 | Frost | Snow | 5 | gem pulse, cold light | PROTOTYPE |
| VFX-D08 | Toxic Core | Bubbles (locked to part) | 6 | liquid and pipe pulse, green light | PROTOTYPE |
| VFX-D09 | Galaxy | StarMotes | 6 | spinning ring, two orbiting moons, violet light | PROTOTYPE |
| VFX-D10 | Divine | Aura | 8 | spinning halos, orb pulse, gold light | PROTOTYPE |

Tiers 1-2 deliberately have no VFX. Budget check against `DESIGN_STANDARD.md` section 2.8: max total rate on one item 32 /s (Flame), max 4 emitters, 2 lights - inside the proposed budget; the budget itself is unmeasured.
### Review fix 2026-12-06 (second pass)
- Flame: fire 14 /s + embers 5 /s per head (total 38 /s for the item, budget 40); flame tongues rebuilt from overlapping spheres with a hot inner core.
- Neon Energy: still no emitter; ring pulse changed to a travelling bright lobe (`Sharp`, `Invert`), light brightness lowered so the dark carrier structure stays readable.
- Crystal: sparkles unchanged (6 /s per head); glowing core rod and core band added.
- All PointLights: range x0.75, brightness x0.5 against the first build. Highest value now 0.90 (Divine).
- Test, in a playtest: with each tier held by an R15 rig, every emitter was enabled (PowerCore 2/2, Crystal 2/2, Flame 4/4, Frost 2/2, ToxicCore 2/2, Galaxy 2/2, Divine 2/2). In the captures of the hold row and of the owner's avatar holding Flame, neither the rig nor the avatar is washed out and no effect hides the character (`REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06_review_fix/`).
- NOT TESTED: particle motion by eye (stills only), mobile, low graphics quality levels.

### Final QC gate 2026-12-06 (third pass)
- No emitter, light or colour value changed. IDs VFX-D03..D10 unchanged.
- Now enforced by the builder's validation instead of by eye: every emitter `Enabled` with `Rate` > 0, at most 4 emitters and 40 /s per item, lights are `PointLight` only, `Shadows` off, `Range` <= 12, `Brightness` <= 1.0, at most 2 per item. Result for the ten: PASS (Flame 4 emitters / 38 /s is the highest; highest light brightness 0.90).
- Neon Energy per-segment pulse measured at about 0.16 ms per pulse pass and left unchanged (`DUMBBELLS_V2.md` 9.6).
- NOT TESTED: particle motion by eye, mobile, low graphics quality levels, new captures (BUG-028).