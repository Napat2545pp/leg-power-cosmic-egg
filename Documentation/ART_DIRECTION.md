# ART DIRECTION

Status: **proposal.** The top-level visual rules for the whole game. Per-family model rules: `MODEL_ART_DIRECTION.md`. Map layout: `MAP_VISUAL_DIRECTION.md`. Worlds: `WORLD_DESIGN.md`. UI: `UI_DESIGN_SYSTEM.md`.

## 1. From the reference (stills only; `REFERENCE_ANALYSIS.md` §3)
| Verified | Principle we keep | What stays theirs |
|---|---|---|
| One surface motif (studs, checkerboard) on world and UI | One motif of our own across world and UI | Stud texture, checkerboard |
| Very saturated, few hues per object | Clear colour families, high readability | Their palette |
| Thick dark outlines on icons and UI | Outlined icons and panels | Their icon drawings |
| Big, simple silhouettes; size shows status | Silhouette-first design; scale as reward within limits | Their pet and item designs |
| Glow reserved for interactables | Same rule | Their pads and arrows |

Not verifiable: materials up close, lighting setup, post-processing, anything in motion.

## 2. Identity: "Cosmic Candy"
Cute fantasy at ground level that opens into space. Everything looks like a polished toy: rounded, chunky, glossy, with small star details. Friendly first, epic later.

**Three pillars**
1. **Readable** — a player understands an object from its outline at 60 studs and on a phone.
2. **Unique** — no asset is a recolour of another; tiers change shape, material and effect together.
3. **Rewarding** — the more a player earns, the more the world around them glows, grows and moves.

## 3. Shape
- Rounded corners everywhere; minimum bevel ≈ 8 % of the smallest dimension.
- Thick supports, oversized heads/tops, slightly tapered bases.
- Star, ring, orbit, egg and leg/boot shapes are the recurring emblems. No studs, no voxels.

## 4. Colour
| Role | Colour |
|---|---|
| Ground green | #6FCF5A (grass), #4FAE4B (shade) |
| Stone / paths | #F1E6CF, #CDBFA5 |
| Outline / deep navy | #12142B |
| Space body | #1B1F3B → #262B52 |
| Coins | #FFC83D |
| Gems | #45D9FF |
| Leg Power | #FF6B5E |
| XP | #A47BFF |
| Jump Power | #8CF25A |
| Farm accents | red #EB5050, blue #468CF0, green #50C86E, yellow #F5C33C, purple #AA64EB (in use today) |
| Rarity | Common #B8BECC, Uncommon #5BD66B, Rare #4AA3FF, Epic #A565FF, Legendary #FFC53D, Mythical #FF4F8B, Cosmic nebula gradient, Secret black with prismatic edge |

Rules: at most three hue families on one asset; pure black and pure white only as tiny accents; rarity colours are reserved for rarity.

## 5. Material and light
- Materials: SmoothPlastic as default, Neon only for emissive accents, Glass for crystals and tanks, Terrain materials for ground. No noisy textures.
- Lighting world 1: clear afternoon, soft shadows, mild bloom, light atmosphere haze; each world has its own preset (see `WORLD_DESIGN.md`).
- Emissive = interactive or rare. Decoration does not glow.

## 6. Uniqueness test (applies to every tier list)
A new tier must differ from every other tier in at least three of: silhouette, geometry, proportions, material, surface detail, pattern, decorative element, VFX, animation — and must pass the grey-silhouette row in a showcase. Particles and glow may not be the only difference.

## 7. Motion and effects
Every interactive system gets animation and VFX suited to its weight: light tap → small pop; big reward → rays, burst, camera nudge. Lists: `ANIMATION_MANIFEST.md`, `VFX_MANIFEST.md`.

## 8. Do not
Toolbox free models as identity pieces · copied or traced reference art · recolour-only variants · unlicensed audio · effects so dense they hide gameplay or the UI.

## 9. Known gaps against this direction today
Farms and hub are grey-box (BUG-013, BUG-007); trees are one mesh, lighter than the grass; dumbbells v1 are uneven (BUG-008). See `ASSET_MANIFEST.md`.

## 10. Waiting on the owner
Approval of the "Cosmic Candy" identity and palette; more references; decision D-012 on how meshes are produced.
