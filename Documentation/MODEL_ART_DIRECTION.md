# MODEL ART DIRECTION

Status: **proposal.** No model is made under this document yet.

## 1. Found in the reference (stills only)
- World props are built from a stud-brick voxel look; pets are chunky, faceted low-poly with strong single-colour families (gold, ice, purple) and few small details.
- Scale is used as a reward: top pets tower over the player.
- Items for sale are shown large, floating, with name and stat; shop icons have thick dark outlines and a glossy highlight.
- Tier ladders use different objects, not recolours (single → pile → sack → truck).
- Equipment silhouettes differ strongly (a spiked "supernova" barbell vs. an ice "aurora" one).

Not seen: NPC models, buildings up close, egg hatch models, any animation.

## 2. Our direction

Style: **soft toy-clay cosmic** — rounded chunky forms, large bevels, clean flat colour with one gradient or emissive accent, no stud texture, no voxel look. Proportions cute: big heads, short limbs, thick handles.

### Rules for every asset
1. Reads in grey: the silhouette alone must tell what it is and which tier (grey-row check in a showcase, as done for `Dumbbells_v1`).
2. A new tier changes at least three of: silhouette, geometry, proportions, material, surface detail, pattern, decorative element, VFX, animation. Colour alone never counts.
3. One hero feature per asset (the thing a player would name it by).
4. VFX supports the shape; it never hides a shared shape.
5. Original only. No Toolbox models, no shapes traced from the reference.
6. Consistent scale: character ≈ 5 studs; door 7; pet common 2–3, top rarity capped at 12 on display platforms.

### Families and their shape language

| Family | Language | Tier/variant driver |
|---|---|---|
| Dumbbells (10) | Thick bar, oversized heads; head shape carries the theme | Head geometry: disc → hex → piston block → hollow ring → crystal cluster → lava core → snowflake → liquid tank → ringed planet → winged sun |
| Eggs (12) | Egg body + world-specific shell feature + base | Shell add-ons: leaf wrap, cloud puff, wind fins, antenna, craters, rings, nebula swirl, star map, spiral arm, prism facets, infinity loop |
| Pets (100+) | Head-dominant, 2-tone, one signature part (ears, horn, tail, wings, orbit) | Species silhouette per pet; rarity adds parts and VFX, never just colour |
| Buildings | Fat walls, curved roofs, one giant sign-object on top | Function shown by the roof object (dumbbell, nest, gear, ring) |
| NPCs (5) | Non-human mascots (robot trainer, bird keeper, mole tinkerer, star spirit, frog elder) | Distinct body type each |
| Portals (8) | Frame shape matches the destination world | Arch material and shape per world |
| Pet platforms | Low dais + ring; grows with farm level | Level adds tiers and ornaments |
| Nature | Trees ×4 species, rocks ×3, crystals ×3, flowers ×3 | Different meshes, not scaled copies |
| Rewards / items | Coins, gems, chests, gift boxes | Size ladder by different objects |

### Technical limits and budgets
- Triangles: prop ≤ 1.5k, pet ≤ 2.5k (top rarity ≤ 6k), building ≤ 8k, dumbbell ≤ 2k.
- Materials: SmoothPlastic/Neon/Glass and vertex colour or one small texture; no 4K textures.
- Pivot at ground centre for props, at grip for equipment, at feet for pets and NPCs.
- Source today: Studio mesh generator (each result is published on the owner's account) or Part-built pieces; Blender upload is blocked (D-012). Generated meshes vary in scale and orientation and must be normalised and reviewed before use (BUG-008).

### Review gate for every model
Concept line → build → showcase capture (colour + grey, 3 angles, next to a 5-stud reference block) → owner review → only then integrate.

## 3. Waiting on the owner
- Close-up references of buildings, NPCs, eggs, pets the owner likes.
- Decision D-012 (mesh source).
- Approval of the family table above, especially NPC concepts and the dumbbell list (unchanged from the earlier proposal).
