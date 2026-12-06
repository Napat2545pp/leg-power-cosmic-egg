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
| BUG-015 | Medium | Reworked - owner review pending | Crystal (tier 5) was the weakest v2 silhouette. Rebuilt in the review fix as a quartz cluster: hexagonal main point with stepped tip, four uneven satellite points, rock matrix, glowing core rod and core band. Seen in Studio (capture 01 of the review-fix set). Not APPROVED; still part-built and faceted. |
| BUG-016 | Medium | Measured - owner decision pending | Held size. Measured with `GetPartsInPart` on a blocky R15 rig and on the owner's avatar: at scale 1.0 every tier is clear of torso and legs (Galaxy needs a 0.15 stud outward offset); at 0.8 Heavy Steel, Power Core, Crystal and Toxic Core touch the upper leg because the heads move in toward it. Values stored as `HoldScale` / `HoldOffset` attributes. Open: scale 1.0 is 61-107 % of character height - whether that look is wanted is the owner's call. Accessory overlap could not be judged (box collision). Idle pose only; no lift animation. |
| BUG-017 | Medium | Open | Frame rate with v2 on screen is still NOT measured: Studio again ran at exactly 300 ms per frame under MCP control. What was measured: `DisplayAnimator` script time 3.23 ms per Heartbeat (max 3.51) for 352 instance updates (10 showcase + 11 held dumbbells), on the throttled client where every frame also runs the 20 Hz pulse pass. Needs a manual playtest with the Studio window focused, and a real phone. |
| BUG-018 | Medium | Fixed, TESTED | `DisplayAnimator` did not spin/float showcase models: with StreamingEnabled the Model replicates before its parts, so the PrimaryPart lookup at tag time timed out. Fixed by resolving the anchored root lazily each frame. Retest: 10/10 display models moving. |
| BUG-019 | Low | Fixed, TESTED | PointLights washed out the character. Range x0.75, brightness x0.5 (max now 0.90). Retested in Play with ten rigs and the owner's avatar holding a dumbbell: characters stay readable (captures 02-04 of the review-fix set). |
| BUG-020 | Low | Note | Tooling: the Studio MCP resets `Camera.CameraType` from Scriptable to Custom after `execute_luau`. Play-mode captures need a RenderStep binding that re-applies the camera. Also: removing `Workspace.Showcase_v2` on the client for a measurement dropped the test character through the floor (test artefact, not a game bug). |
| BUG-021 | High | Fixed, TESTED | Builder destroyed `Dumbbells_v2` before building, so an error mid-build would have lost the prototype. Now transactional: build off-tree, validate, swap. Tested with a forced validation failure and a forced runtime error - both reported NOT APPLIED and the previous folder and showcase were the same instances afterwards. |
| BUG-022 | Medium | Fixed, TESTED (first arrival); stream-out/in NOT TESTED | `LPSpin` used `WaitForChild("SpinWeld", 5)` and could time out before the part streamed in. Replaced by lazy resolution in the cull pass (no waiting, no per-instance task). Retest: 16 spin welds active, Galaxy 6/6 and Divine 2/2 while held. |
| BUG-023 | Medium | Open | `DisplayAnimator` cost is not yet acceptable to sign off: 352 updates took 3.2 ms on the throttled client. Ideas not done: update neon pulses by group instead of per part, lower the cull distance for held items. Needs a real measurement first (BUG-017). |
| BUG-024 | Low | Open | Hold test covers two bodies only (blocky R15, owner's avatar). Other body scales, layered clothing and accessories are NOT TESTED. |

Status of BUG-015..024 above is the single source; other documents refer to this table.