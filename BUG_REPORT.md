# BUG REPORT

Severity: **High** (blocks release or risks data), **Medium**, **Low**. Status: open / fixed / cannot reproduce.
"Not a bug, not built yet" items are in `PROGRESS.md`, not here.

## Open

| ID | Sev | Area | Description | Evidence | Next step |
|---|---|---|---|---|---|
| BUG-001 | High | Data | Live DataStore path (session lock, retries, autosave, BindToClose) has never run. | Place is unpublished (`PlaceId 0`); only Mock mode was exercised. | Owner saves the place and enables API access; then run load/save/rejoin/lock tests. |
| BUG-002 | High | Project | The Studio place is unsaved. All terrain, models and farm blockouts exist only in the open Studio session. | `PlaceId 0`, `GameId 0`. | Owner: File → Save to Roblox (and/or save a local `.rbxl`). |
| BUG-003 | Medium | Settings | `Players.MaxPlayers` is 30; design is 5. | Read in Studio 2026-12-06. Script write fails: "Property is read only". | Owner sets Max Players = 5 in Game Settings. Server already kicks a 6th player. |
| BUG-004 | Medium | Assets | Output warning on every playtest: `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type`. | Console, 2026-12-06. Not referenced by any Texture/Image/Mesh/Sound/Sky property in the scanned services, and not by the nine scripts. | Find the source (default character/CoreScripts vs. a property not scanned). |
| BUG-005 | Medium | Assets | Four dumbbell textures fail to load: `Asset content representation is being generated` for 122203886732846 (Neon), 137513545765141 (Crystal), 103499427187380 (Galaxy), 74530027560575 (Divine). | Console during the owner's playtest 2026-12-06; `TextureID` of `body.body_geom` in `Dumbbells_v1` and `Workspace.Showcase`. | Re-check later (may still be processing or moderated). These models are due for a redo anyway. |
| BUG-013 | High | Map | Farm pads, pet platforms, spawn pads and training mats are hidden under terrain grass; only houses, corner posts and signs are visible. Players cannot see their farm area or training zone. | `REFERENCE_SCREENSHOTS/current_map/2026-12-06/04_player_farm1_front.png`, `05_close_farm1.png`. Pad top is y=14.6; terrain surface plus grass decoration sits above it. | Raise the plots or lower/flatten terrain under them and turn grass decoration off there. Phase 2. |
| BUG-014 | Medium | Map | Trees from the old hub layout stand inside or in front of farm plots and block the houses. | Same captures. | Remove or move during the Phase 2 rebuild. |
| BUG-007 | Medium | Art | All six portals in `Workspace.World.MainSpawn.Portals` share one arch mesh; title sign reads the old name "LEG POWER / EGG PET WORLD". | Built before the current brief. | Phase 2 hub rebuild. |
| BUG-008 | Medium | Art | Dumbbells `NeonDumbbell` and `FlameDumbbell` do not match their concept; sizes and orientations differ across the ten. Toxic, Galaxy, Divine were never checked by eye. | Showcase screenshot from the earlier session. | Second pass as `Dumbbells_v2`; keep `Dumbbells_v1` as backup. |
| BUG-009 | Low | Data | `PlayerDataService.Set` replicates only top-level fields; a nested change would resend the whole sub-table. | Code. | Add path-based deltas before the pet system. |
| BUG-010 | Low | Data | Currency precision is lost above ~9.0e15 (double). | Code; see DECISIONS D-008. | Decide representation before EconomyService. |
| BUG-011 | Low | Figma | Training Shop: scroll indicator is misaligned; mobile frame is a scaled copy of PC; prototype never click-tested. | Figma file. | Fix when the UI phase starts. |
| BUG-012 | Low | Tooling | `tools/sync` never deletes Studio scripts that were removed from disk. | Code. | Add deletion with a managed-folder marker, or move to Rojo. |

## Not yet tested (risk, not confirmed bugs)
- Two or more real clients in one server (farm assignment, visibility of other farms).
- Leaving and rejoining the same server (Mock restore, farm reuse with real players).
- Mobile layout of the debug HUD.

## Fixed / explained
| ID | Description | Resolution |
|---|---|---|
| BUG-006 | Studio 3D screenshots came back black on 2026-12-06 (GUI drawn, world not). | Not a game bug. Captures work when the Studio window is visible with the 3D viewport in front, and when requests are sent one at a time. Six captures taken later the same day. Limits are listed in `REFERENCE_SCREENSHOTS/README.md`. |
