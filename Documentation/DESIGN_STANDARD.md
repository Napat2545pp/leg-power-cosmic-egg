# DESIGN STANDARD — one bar for every asset and system

Created 2026-12-06. This file is the short, binding summary. Detail stays in `ART_DIRECTION.md`, `MODEL_ART_DIRECTION.md`, `WORLD_DESIGN.md`, `UI_DESIGN_SYSTEM.md`, `ANIMATION_DIRECTION.md`, `VFX_MANIFEST.md`.
Where the reference study had no evidence (motion, NPCs, map overview, mobile layout) the rule below is a **Design Proposal** of ours, not an observed fact; those lines are marked *(proposal)*.

## 1. Status vocabulary (used in every manifest from now on)

| Status | Meaning |
|---|---|
| NOT STARTED | nothing exists |
| IN PROGRESS | being made, not viewable as a whole |
| PROTOTYPE | exists and can be opened in Studio; made with a provisional method (Parts, procedural motion, engine textures); not final art |
| IMPLEMENTED | final method, wired into the game system it belongs to |
| TESTED | exercised in Studio and the actual result is recorded next to the claim |
| APPROVED | accepted by the owner |

Four different things are kept apart in every record: **Code reviewed** (read, not run), **TESTED** (ran in Studio, output recorded), **NOT TESTED / NOT MEASURED** (with the reason), **APPROVED** (owner only). TESTED is never written without a recorded result. APPROVED is only ever set by the owner and carries its scope: "APPROVED - Visual Design" means the owner accepted the look; it does not mean the technical QC of that asset is complete, and it does not change how the asset is built (a Parts-built asset stays Parts-built). First use: Dumbbells V2, all ten tiers, 2026-12-06 (D-022). The older words (grey-box, first pass, tested/untested/planned) remain in historical entries.

## 2. Rules that apply to everything

1. **Silhouette first.** Every tier / species / building must be recognisable as a flat grey shape. A recolour is not a new asset. Each model is checked in a grey silhouette row before it is accepted.
2. **One hero feature per asset** — the thing a player would name it by (the core, the rings, the wings).
3. **Rarity / tier identity is shape + material + motion + VFX together**, never colour alone:

| Band | Tiers (dumbbells) | Shape language | Material | Motion *(proposal)* | VFX *(proposal)* |
|---|---|---|---|---|---|
| Common | 1–2 | plain, heavy, mechanical | metal, rubber | none | none |
| Rare | 3–4 | engineered, one glowing element | metal + neon | slow pulse | light, a few sparks |
| Epic | 5–7 | organic / elemental silhouette | glass, neon, ice, rock | pulse + drift | element particles |
| Legendary | 8–9 | compound: containers, orbits | glass, liquid, cosmic | moving sub-parts | particles + moving parts |
| Mythic | 10 | adds forms outside the base outline (wings, halos) | gold + light | rotating rings, aura | aura + beams of light |

4. **World identity**: each of the 8 worlds has its own ground, skyline shape, prop family and lighting (`WORLD_DESIGN.md`); no world is a tint of another.
5. **UI**: one design system (`UI_DESIGN_SYSTEM.md`), different layout per function; every interactive control has Normal / Hover / Pressed / Disabled; every window has open and close motion and sound feedback. UI is **not final** until the owner's further references arrive.
6. **Every system ships with animation and VFX entries** in `ANIMATION_MANIFEST.md` / `VFX_MANIFEST.md`, each with a trigger. Procedural or tween motion is PROTOTYPE, never called a finished animation asset.
7. **Platforms**: PC and mobile. Touch targets ≥ 56 px; nothing in thumbstick / jump zones.
8. **Performance budget *(proposal, to be measured on a real low-end device)***:

| Item | Budget |
|---|---|
| Hand-held equipment | ≤ 150 parts as Parts prototype; ≤ 4 000 triangles as final mesh |
| Emitters on one held item | ≤ 4, total rate ≤ 40 /s |
| PointLights on one held item | ≤ 2, no shadows |
| Per-frame scripted motion | client only, only for instances streamed in, one shared loop |

9. **Origin**: no Toolbox models, nothing copied from another game. Source route is recorded per asset in `ASSET_MANIFEST.md`.

## 2b. Rules added after the Dumbbells V2 review (2026-12-06)

10. **Builders are transactional.** A generator script builds off-tree, validates every model, and swaps only when all checks pass; on failure the previous version stays. It never references the previous generation's backup except to check it is untouched.
11. **Every generated asset has automated validation** (root part, attachment points, welds, part count, dimensions, anchoring, collision flags, emitter and light counts). The validation output is pasted into the asset's record.
12. **Held items are tested per tier, on a character, by overlap query** - never one scale for all tiers by assumption. Scale and offset are stored on the asset (`HoldScale`, `HoldOffset`).
13. **Cosmetic motion is client-only, tag-driven, one shared loop, lazily resolved** (StreamingEnabled delivers a Model before its parts), culled by distance, with its measured cost published.
14. **Light on a held item must not wash out the holder**: checked in a capture with a character, not only on a pedestal.

## 2c. Rules added after the final QC gate (2026-12-06)

15. **Validation limits live in one synced config**, `Game/ReplicatedStorage/Config/AssetValidationConfig.luau`: `Shared` rules for all families, and one block per family (`Dumbbell` in use; `Egg` and `Pet` are proposals with no asset behind them). A family never inherits another family's part count or dimensions. A builder that cannot load the config fails without touching anything.
16. **A builder swap is all-or-nothing**: previous containers are moved aside under a unique name, both new containers are installed, the canonical references are verified, and only then are the previous ones destroyed. No yield inside that block. Unknown backup containers are reported, never destroyed. The first output line is one of BUILD FAILED / VALIDATION FAILED / SWAP FAILED / ROLLED BACK / APPLIED.
17. **A validation mismatch is a failure, never a remark** - including a change to the previous generation's backup.
18. **Every builder ships its failure tests**: forced validation failure, injected real defects, forced build error, forced swap error; results are pasted into the asset record.
19. **Weld graph, not weld presence**: every part must be reachable from the root part through enabled joints whose two parts are inside the model.
20. **Equip order**: place a held model with `PivotTo` at the hand before creating the hold weld (BUG-025).
21. **Cosmetic registries hold only what is in Workspace on this client**; templates in ReplicatedStorage are never referenced. Verified by a real stream-out / stream-in cycle before a family is accepted.
22. **Frame-rate claims need an unthrottled, visible Studio window (or a device)**. Script cost measured on a throttled client is labelled as such and never presented as frame time.

## 3. QC checklist (every asset, results go to `ASSET_MANIFEST.md`)

- [ ] Shape and proportion seen in Studio, near and far
- [ ] Reads in the grey silhouette row next to its siblings
- [ ] Material correct; no missing textures
- [ ] Part / triangle count and emitter rate inside the budget
- [ ] No unintended overlapping or z-fighting parts
- [ ] Animation and VFX actually run in a playtest
- [ ] No errors in Output
- [ ] Mobile view checked (or recorded as not checked)
