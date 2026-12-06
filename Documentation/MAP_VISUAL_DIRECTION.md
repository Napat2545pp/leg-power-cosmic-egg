# MAP VISUAL DIRECTION

Status: **proposal, nothing built.** Needs owner approval before any map change (Phase F).
Evidence base: `REFERENCE_ANALYSIS.md` §2 (our map) and §3.1 (reference). Architecture constraints: `ARCHITECTURE.md` §5.

## 1. Found in the reference (stills only)
- Flat play field, but never empty: fenced plots, stalls, floating items, pads, signs, boards every few steps.
- One enclosing wall and a skyline backdrop give depth without a large map.
- Every interactable has a glowing pad, a floating label and a ground guide.
- Plots are side by side and identical in structure, told apart by fence colour and owner sign.

Not seen: the whole layout, the spawn, any NPC, any path network. Not assumed.

## 2. Our direction

Theme: a floating cosmic garden island — cute fantasy at ground level, sky and space overhead. Greenland is world 1 of 8; the sky above it should already hint at the worlds to come (ring planet, drifting islets, aurora at dusk).

### Fixed by architecture (do not change)
- One shared island, 5 farms on a ring, radius 140, at 27°, 99°, 171°, 243°, 315°, facing the centre.
- Farm model contract (`SpawnPoint`, `OwnerSign…Label`, `PetPlatforms`, `TrainingZone/Zone`, attributes) — art may be replaced, names stay.
- Training zone directly in front of each farm, toward the hub.

### Zone plan (top view, stud radii from centre)

| Zone | Where | Landmark and purpose |
|---|---|---|
| Launch Plaza (hub) | r 0–62 | Centre landmark: a giant cracked cosmic egg on a tiered stone dais with orbiting rings; spawn fallback; daily reward chest; leaderboards on the rim |
| Service ring | r 70–115, in the five gaps between farms | One building per gap, each a different silhouette |
| — Training Shop | gap at 63° | Forge-gym with a giant dumbbell sign and anvil; NPC trainer |
| — Egg Shop | gap at 351° | Nest-shaped hatchery with incubator pods; NPC keeper |
| — Upgrade Workshop | gap at 207° | Gear-and-crystal tower; NPC tinkerer |
| — Rebirth Shrine | gap at 279° | Floating ring altar over a crystal pool; no roof |
| — Pond Deck | gap at 135° (existing pond) | Quiet scenic deck, quest board; NPC quest giver |
| Farms ×5 | r 86–168 | Raised plot, fence, gate with owner sign, house, pet platforms, coin collector, training zone in front |
| Portal Rise | north rim, raised terrace reached by stairs | Eight world gates in an arc, each a unique frame; locked gates dormant |
| Rim | r 190–268 | Hills, cliffs, waterfalls into the ocean, crystal outcrops, lookout |

Paths: stone paths from the plaza to every farm gate and every service building, plus one ring path at r≈78. Path edges get low borders, lamps and flower beds so they read from above.

### Depth and relief
- Plaza on a 3-tier dais (each tier +1.5 studs). Portal Rise +12. Farms on plinths +2 (this also fixes BUG-013: nothing sits at terrain level).
- Terrain grass decoration off under plots, paths and plaza.
- At least three height layers visible from any player viewpoint: foreground prop, mid building, far hill/sky object.

### Colour and light
- Ground: fresh green, less saturated than the reference; paths warm cream stone; accents per farm (red, blue, green, yellow, purple — already in use).
- Foliage in three greens plus one pink/teal "cosmic" tree type near portals; trees darker than grass (today they are lighter — REFERENCE_ANALYSIS §2 item 8).
- Day lighting, soft shadows, mild bloom; emissive only on interactables so glow keeps its meaning.

### Readability rules
- Every interactable: glowing ground ring + floating label + guide trail when relevant.
- Own farm: marker visible only to the owner.
- Nothing tall directly in front of a farm gate or between plaza and a shop door.

### Performance budget (5 players, mobile)
- Island total ≤ ~6,000 parts after rebuild; repeated props as shared meshes; no per-frame scripts for decoration; particles ≤ 12 emitters in view; StreamingEnabled stays on.

## 3. Waiting on the owner
- Wide/overview captures or video of the reference map, spawn and any NPC area.
- Approval of this zone plan, or changes to it.
- Decision on mesh source (D-012): Studio generator (publishes assets on the account) vs. unlocking Blender upload.

## 4. Proposed build order (Phase E → F, one step at a time, each verified by captures)
1. Farm plot rebuild on one farm (fixes BUG-013, BUG-014), review, then the other four.
2. Paths and plaza dais with the centre landmark.
3. Service buildings, one per step.
4. Portal Rise with eight unique gates.
5. Rim dressing, foliage variety, lighting pass.
