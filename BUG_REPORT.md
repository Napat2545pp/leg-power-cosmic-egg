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

## Added 2026-12-06 (Dumbbells V2 prototype)

| ID | Severity | Status | Description |
|---|---|---|---|
| BUG-015 | Medium | Open | Crystal (tier 5) is the weakest v2 silhouette: head is small next to its neighbours and reads as a spiky ball more than layered facets. Shards were enlarged once; still below the others. Candidate for a real mesh. |
| BUG-016 | Medium | Open | Held size is undecided. At scale 1.0 (Toxic Core hold test) the inner head overlaps the leg by about 0.15 stud; Divine wings come close to the torso even at 0.8. Needs an owner decision on hold scale and/or a hold offset. Only an idle arm-down pose was checked; no lift animation exists. |
| BUG-017 | Medium | Open | Performance of v2 is NOT measured. Under MCP control the Studio client reported exactly 300.0 ms per frame with the showcase present and with it removed, i.e. Studio was throttled, so the number says nothing about the assets. Needs a manual playtest with the Studio window focused, and a real phone. |
| BUG-018 | Medium | Fixed, TESTED | `DisplayAnimator` did not spin/float showcase models: with StreamingEnabled the Model replicates before its parts, so the PrimaryPart lookup at tag time timed out. Fixed by resolving the anchored root lazily each frame. Retest: 10/10 display models moving. |
| BUG-019 | Low | Open | PointLights on tiers 3-10 washed out the character in the hold test. Range x0.75 and brightness x0.5 applied in the builder and the models rebuilt; the toned-down values were seen in Edit mode only, not re-checked in a hold test. |
| BUG-020 | Low | Note | Tooling: the Studio MCP resets `Camera.CameraType` from Scriptable to Custom after `execute_luau`. Play-mode captures need a RenderStep binding that re-applies the camera. Also: removing `Workspace.Showcase_v2` on the client for a measurement dropped the test character through the floor (test artefact, not a game bug). |