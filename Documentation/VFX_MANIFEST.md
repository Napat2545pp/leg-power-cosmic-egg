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
