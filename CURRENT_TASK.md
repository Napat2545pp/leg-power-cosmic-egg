# CURRENT TASK

Last updated: 2026-12-06

## Now: World 1 GREENLAND — Milestone A (structure) built as PROTOTYPE, waiting for the owner's look. Not committed.

Direction change by the owner on 2026-12-06 (D-023): build the playable world, environment and UI now; the "Eggs first" order written below during the post-D-022 cleanup is superseded.

- Builder `tools/builders/build_world1_greenland.luau` (Part-based, deterministic, no asset IDs, no mesh generator, nothing published) creates `Workspace.World.Greenland` (attributes `GeneratedBy`, `BuildVersion` 1): 1007 parts, 1256 descendants - `LaunchPlaza` (three tiers), `CosmicEggLandmark`, `PlazaRim` (two display-only leaderboards, daily chest), `Paths` (ring path, radial paths), `Lamps` (26), `Services` (`TrainingShop` 63 deg, `EggShop` 351 deg, `UpgradeWorkshop` 207 deg, `RebirthShrine` 288 deg, `PondDeck` 135 deg; each has attribute `ServiceId`, a pad and an `InteractRing` with attribute `Interact`), `PortalRise` (round terrace radius 41 at z = -224, 12 stairs, `Gates/Gate1..8` with attributes `WorldId`, `WorldName`, `Locked`; eight different frame shapes; gate 1 lit, 2-8 dormant; `PortalPad` attribute `Interact`). It builds off-tree and installs only on success; a rerun replaces only its own previous copy and refuses to touch a `Greenland` it did not generate.
- Other changes the builder made to the Studio place (moved, not deleted): the nine child folders of the old hub `Workspace.World.MainSpawn` went to `ServerStorage.Archive_OldHub` (27 old trees stay in place, 7 that stood inside new footprints are in `Archive_OldHub.Trees_moved`); the fallback `Workspace.SpawnLocation` moved to (0, 17.95, 22) with its old CFrame kept in attribute `OriginalCFrame`; terrain material Grass -> LeafyGrass under 132 footprints including 15 farm pads / mats (removes the grass blades of BUG-013; terrain shape unchanged). Farm models, `SpawnPoint`s, training zones, remotes, services, data template, `StreamingEnabled`, MaxPlayers and Dumbbells V2: not edited. Place NOT saved, NOT published - the result lives only in the owner's open Studio session until the owner saves.
- TESTED (one Studio Play session, one player, Mock data, 2026-12-06): server log `[Main] ... server ready`, `[Farm] lNaPaTl -> Farm1 (4 free)`; player stood at Farm1 `SpawnPoint`; character placed on the terrace, then `TestBridge:Invoke("FarmService", "TeleportHome", player)` returned true and the character was back at Farm1; rays down hit plaza tier 3 (y 17.6), a stair (y 21.0), the terrace (y 26.0), the portal path (y 14.4). No new Output error (the known avatar `ContentId` line appeared). NOT TESTED: walking the routes by hand, collisions of every building, mobile, frame rate, more than one player, streaming-in behaviour of the new parts.
- Seen in the captures and left open: Egg Shop door mostly hidden by the nest (BUG-033); a wing of gate 3 pokes through gate 4 (BUG-033); farm paths stop at r 86 before the training zones; farms are still the grey-box houses (Milestone B); interact rings and gates are visual only - no ProximityPrompt, no teleport, no shop logic; leaderboards show "No data yet".
- Captures (9, Studio Edit, place lighting): `REFERENCE_SCREENSHOTS/world1_greenland/2026-12-06_milestone_a/`.
- UI inventory: `StarterGui` is empty; none of the 12 planned modules (Theme, UIComponents, WindowController, Button, WindowShell, ItemCard, Tabs, StatRow, Ribbon, Toast, ResponsiveController, UIAnimationController) and none of the 20 windows exist - all NOT STARTED. Only the temporary debug HUD in `Main.client.luau` exists.
- Milestones (D-023): A World 1 structure - **PROTOTYPE**, built, captured, sanity-tested as above, waiting for the owner's look; B World 1 environment art (farm houses, fences, NPCs, trees / rocks / crystals / flowers, props, rim, waterfalls) - NOT STARTED; C UI foundation - NOT STARTED; D 20 windows - NOT STARTED; E Worlds 2-8 - NOT STARTED (only their gates exist); F integration - NOT STARTED.
- Working tree when written: ten documents of the post-D-022 cleanup + this update, the new builder, the capture folder - all uncommitted; HEAD = origin = `4d3ae7f`.
- Next: Milestone B first pass (farm plot art within the farm contract, nature kit), then Milestone C (Theme, WindowShell, Button, WindowController, Toast, ResponsiveController).

## Previous: Dumbbells V2 — APPROVED by the owner (visual design, all ten tiers, 2026-12-06, D-022). Remaining technical QC in progress. Eggs / Pets NOT STARTED.

**Approval record.** Owner, verbatim: "APPROVED ทั้ง 10". What the approval covers: the look of the ten tiers as built - silhouette, materials, effects, identity - which the owner saw in `Workspace.Showcase_v2` in Play, plus tier 1 held on the owner's avatar at `HoldScale` 1.0 (tier 10 was put in the hand afterwards for captures). What it does not close: frame rate NOT MEASURED (BUG-017); capture set PARTLY DONE (BUG-028); mobile NOT TESTED; layered clothing / accessories NOT TESTED; lift-pose family D-018 OPEN (no training animation exists and none was shown); D-021 OPEN PROPOSAL; D-015 OPEN. Approval does not start Eggs / Pets: they are still NOT STARTED and wait for the owner's instruction. The showcase title in Studio still reads "PROTOTYPE" because it is written by the builder, which was not changed.

### Post-D-022 documentation cleanup (2026-12-06, after `4d3ae7f`) - documentation only
Ten documents audited against D-022 (`CURRENT_TASK`, `PROGRESS`, `CHATGPT_HANDOFF`, `BUG_REPORT`, `DECISIONS`, `DUMBBELLS_V2`, `DESIGN_STANDARD`, `ASSET_MANIFEST`, `ANIMATION_MANIFEST`, `VFX_MANIFEST`). Current-status sections use the canonical list below; older pass records are labelled HISTORICAL and their test results are kept. The next-phase work order is documented below and not started. No Luau, builder, stored model, Workspace, ReplicatedStorage or place change.

### Owner look, capture set, approval (2026-12-06; committed as `4d3ae7f`, pushed; record: `Documentation/DUMBBELLS_V2.md` §12)
- Owner visual review (2026-12-06, in a Play session): Claude Code moved the owner's character to `Workspace.Showcase_v2` and attached a temporary copy of tier 1 to the right hand. The owner then wrote, verbatim: "เค ยืนยันทำต่อได้เลย ผมโอเคละ" ("OK, confirmed, carry on, I'm fine with it"). Recorded as: **owner looked and is satisfied enough to continue QC**. It is NOT recorded as the formal status APPROVED - the owner did not name tiers, BUG-015, BUG-016 or D-018; Claude Code asked for an explicit decision. Status stayed **PROTOTYPE** at that moment. **Asked explicitly "confirm changing Dumbbells V2, all 10 tiers, to APPROVED?", the owner then answered, verbatim: "APPROVED ทั้ง 10" ("APPROVED, all ten"). Status is now APPROVED for visual design (D-022).**
- Capture set: 16 JPG files in `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06_qc_capture_set/` taken with the Studio capture tool during that Play session (window visible): overview, silhouette board, angled row, one close-up per tier (tier 4 twice: front and end-on), held tier 1 (front) and held tier 10 (side) on the owner's avatar. Limits: the place's normal lighting, not a neutral rig; the debug HUD is in frame; display models spin, so each close-up is whatever angle the model had - no systematic front/side pair per tier; no lift pose (none exists). One capture with a neighbouring spinning model across the lens was discarded.
- Frame rate: still **NOT MEASURED**. Probes in the same session: `RenderStepped` gave exactly 20.0 fps (50 ms) with the Studio window visible but not focused, and 3.3 fps (302 ms) for an empty-sky view and for the whole showcase alike once the window was covered - both are Studio background throttles, not rendering cost. A client-side watcher was left running in that Play session: when the window becomes focused and unthrottled it runs three 8-second scenes (A farm, B whole showcase + held Divine, C close view) and writes the result to the `QCFpsResult` attribute of the player. No result existed when this was written.
- Changed in this step: `BUG_REPORT.md`, `Documentation/DUMBBELLS_V2.md`, `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `PROGRESS.md`, new folder `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06_qc_capture_set/`. No code change. (Written before the commit; since committed as `4d3ae7f` and pushed.)
- Needed from the owner: (1) D-018 lift pose decision; (2) the instruction to start Eggs (work order below); (3) one Play session with the Studio window focused for about a minute so frame rate can be measured (BUG-017) - the watcher of the earlier session ended with that session, without a result; (4) D-015; (5) approval before any commit or push.

### Current status (kept current; last corrected in the post-D-022 documentation cleanup)
| Item | Current value (verified 2026-12-06 with `git status`, `git rev-parse`, `git ls-remote origin`) |
|---|---|
| Current branch | `feature/reference-study` |
| Current remote commit | `4d3ae7f617e162dab0240be1d726bd8c8430d0e2` (short `4d3ae7f`) - owner approval record (D-022) + QC capture set |
| Push status | **PUSHED** to `origin/feature/reference-study` (local HEAD and `git ls-remote` checked separately; both `4d3ae7f`) |
| Parent commit | `5e390c6fba70aaa1b7593871148c335fa0ec8df5` (short `5e390c6`) - pass 6: documentation status sync |
| Merge status | **NOT MERGED** into `main` or `develop` (both at `fcb5f4e90868c8031e063194f04cdaabde036999`) |
| Dumbbells V2 | **APPROVED - Visual Design, all ten tiers** (owner, 2026-12-06, D-022). This does NOT mean technical QC is complete - see the canonical status list |
| Eggs / Pets | **NOT STARTED** |

Recent history of this branch: `f84bf73` third pass (final QC gate) → `e43c32c` fourth pass (QC hardening) → `38e798f` fifth pass (status sync + BUG-031 exhaustion test) → `5e390c6` pass 6 (documentation status sync) → `4d3ae7f` owner approval record (D-022) + QC capture set. This table was last corrected in the post-D-022 documentation cleanup, written after `4d3ae7f`. A commit cannot name its own hash, so if `git log` shows a commit after `4d3ae7f`, it contains only that cleanup; compare with `git ls-remote origin` to see whether it is pushed. Nothing is committed or pushed without the owner's approval.

**Canonical status after D-022 (use these words everywhere; anything older that differs is HISTORICAL):**

| Item | Status |
|---|---|
| Dumbbells V2 | **APPROVED - Visual Design, all ten tiers.** Owner, verbatim: "APPROVED ทั้ง 10". Build method is still Parts (D-016); the approval is of the look, not a statement that technical QC is complete |
| BUG-015 | **CLOSED** - owner approved all ten tiers |
| BUG-016 | Idle carry at `HoldScale` 1.0 **accepted**. This is Claude Code's interpretation of the owner's approval (the owner saw tier 1 held), not a separate explicit owner decision |
| BUG-017 | **OPEN** - frame rate NOT MEASURED |
| BUG-028 | **PARTLY DONE** - 16 captures exist; neutral lighting, a front/side pair per tier, HUD-free frames and lift poses are outstanding |
| Mobile | **NOT TESTED** |
| Layered clothing / accessories | **NOT TESTED** |
| D-018 | **OPEN** - lift pose decision |
| D-021 | **OPEN PROPOSAL** - pet performance budget not yet approved or implemented |
| D-015 | **OPEN** - Studio-to-Git workflow |
| Eggs / Pets | **NOT STARTED** |

**Recommended work order for the next phase (recommendation of the reviewer and Claude Code; documented only, NOT started, and it starts only on the owner's instruction):**
1. Eggs asset design and Egg builder.
2. Egg asset validation and Studio QC.
3. Egg opening animation and hatch presentation.
4. D-021 decision (pet performance budget) before any Pet Runtime is implemented.
5. Pet models and Pet Runtime.
6. Pet follow animation and performance budget.
7. Integration and gameplay testing.

The remaining Dumbbells technical QC (BUG-017, BUG-028, mobile, layered clothing / accessories, D-018) can continue alongside Egg asset development. It is **not** treated as completed.


---
## HISTORICAL: current remote status sync (pass 6, documentation only) — committed as `5e390c6`, pushed
Current-status sections of `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `PROGRESS.md` and `Documentation/DUMBBELLS_V2.md` corrected from `e43c32c` to `38e798f` (current remote commit; parent `e43c32c`). `BUG_REPORT.md` and `DECISIONS.md` inspected: no statement about the current commit, not changed. No code, builder, model, Studio or place change; no test run. BUG-031 stays **CLOSED - TESTED** (Studio Edit mode, 11/11 checks PASS) with its limits: eight collisions forced by the isolated test hook; old V2 containers checked by instance identity, names, descendant ids and counts, not a complete property snapshot; executed once; ChatGPT has not independently executed the Studio test.

## HISTORICAL: fifth pass (2026-12-06) - committed as `38e798f`, pushed
| # | Task | State |
|---|---|---|
| 1 | Synchronise status documents to `e43c32c` (the remote commit at that time) | Done - `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `PROGRESS.md`, `Documentation/DUMBBELLS_V2.md` |
| 2 | Keep outstanding statuses honest | Done - nothing upgraded without a test (list below) |
| 3 | BUG-031 backup-name exhaustion | **TESTED** in Studio (Edit mode) with the new hook `backup_exhaustion`: 11/11 checks PASS. Output: `Documentation/DUMBBELLS_V2.md` §11 |

Changed files in the fifth pass: `tools/builders/build_dumbbells_v2.luau` (one test-hook line + two comment lines; normal naming logic unchanged), `Documentation/DUMBBELLS_V2.md`, `BUG_REPORT.md`, `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `PROGRESS.md`.
Studio: the test built temporary containers, the builder discarded them, the harness removed its eight dummy folders. `Dumbbells_v2`, `Showcase_v2`, `Dumbbells_v1`, `Workspace.Showcase` are the same instances as before. Nothing saved or published. `Roblox Map Trian.rbxl` untracked, not included.

HISTORICAL - outstanding as of the fifth pass (before D-022; superseded by the canonical status list): BUG-017 frame rate **NOT MEASURED**; BUG-028 capture set **NOT DONE**; mobile **NOT TESTED**; layered clothing / accessories **NOT TESTED**; D-018 **OPEN** (owner approval); D-021 **OPEN PROPOSAL**, not implemented or enforced; BUG-015 / BUG-016 owner review / decision pending; D-015 (Studio-to-Git workflow) **OPEN**. All Studio tests in this repository were run by Claude Code; the reviewer (ChatGPT) has not run Studio.

(HISTORICAL "waiting on the owner" list of the fifth pass removed from the current view: the tiers were approved in D-022 and pass 6 was pushed as `5e390c6`. The current list is at the top of this file.)

---
## History: Dumbbells V2 — QC hardening, fourth pass (answers the review of `f84bf73`) — committed as `e43c32c`, pushed

Reviewed state at the time: `f84bf73`. Record with real outputs: `Documentation/DUMBBELLS_V2.md` §10.

| # | Task | State |
|---|---|---|
| 1 | `snapshot()` canonical comparison | **TESTED** - self-test 78/78 (identical when unchanged; property change, add, delete, rename, reparent detected) |
| 2 | Joint allowlist | **TESTED** - Weld / WeldConstraint only; unsupported classes and disconnected parts reported by name |
| 3 | Builder failure paths | **TESTED** - after-folder, after-showcase, verification failure, rollback failure (manual recovery verified), backup-name collision. "No free name after 8 attempts" branch: Code reviewed only at the time (TESTED in the fifth pass, above) |
| 4 | DisplayAnimator stress test | **MEASURED** (script cost, render-throttled client) at 10 / 50 / 100 / 250 models; registry exact; rescan kept |
| 5 | Egg / Pet proposal budgets | Config only, `PROPOSAL`; per-asset limits separated from active budgets |
| 6 | BUG-027 / D-018 wording | Done; D-018 open |
| 7 | Docs and git status | Done; `f84bf73` shown as pushed |

Changed files in the fourth pass (committed as `e43c32c` and **pushed** with the owner's approval):
- Code: `tools/builders/build_dumbbells_v2.luau`, `Game/ReplicatedStorage/Config/AssetValidationConfig.luau`, `Game/StarterPlayer/StarterPlayerScripts/Client/DisplayAnimator.client.luau` (two rescan stats only)
- Docs: `Documentation/DUMBBELLS_V2.md`, `BUG_REPORT.md`, `DECISIONS.md`, `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `PROGRESS.md`
- Studio (unsaved place): `Dumbbells_v2` / `Showcase_v2` rebuilt by the hardened builder (same geometry), config and animator re-synced. Test models existed only inside a Play session.
Not touched: DataService, remotes, farm, economy, training, jump, UI, `Dumbbells_v1`, `Workspace.Showcase`. Nothing saved or published. No merge. No egg or pet.

Observed, not done by Claude Code: a local place file `Roblox Map Trian.rbxl` (563 KB, written 2026-12-06 12:20) now sits in the repository folder and the Studio title shows it - the owner saved the place to a file. It is **untracked and was not committed**; whether a place file goes into git is decision D-015 (open). Studio changes made after 12:20 are in the open session only unless the owner saves again.

Still open: frame rate NOT MEASURED (BUG-017), capture set NOT DONE (BUG-028) - both need the Studio window visible; mobile, layered clothing, accessories NOT TESTED; owner decisions BUG-015, BUG-016, D-018.

(The fourth pass's "waiting on the owner" list is replaced by the current one above; its push was approved and done.)

---
## History: Dumbbells V2 — final QC gate before Eggs (third pass) — committed as `f84bf73`, pushed

Previous reviewed state: `a3e2e8c`. Record with real outputs: `Documentation/DUMBBELLS_V2.md` §9.

| # | Task | State |
|---|---|---|
| 1 | Harden builder swap / rollback | **TESTED** - 5 failure paths + normal apply; previous v2, `Dumbbells_v1`, `Workspace.Showcase` intact after every failure |
| 2 | Validation | **TESTED** - weld graph, joints, grip, exact sleeve, hold ranges, lights, emitters, showcase, v1 fingerprints; injected defects produce 10 FAIL reasons |
| 3 | Shared validation config | **Done** - `Game/ReplicatedStorage/Config/AssetValidationConfig.luau` (Dumbbell in use; Egg / Pet are config-only proposals) |
| 4 | DisplayAnimator stream-out / in | **TESTED** - 4 real cycles; registry bounded (158 ↔ 10), no duplicates, one Heartbeat |
| 5 | Performance | Script cost **MEASURED** (A/B/C); **frame rate NOT MEASURED** - client rendering throttled at 250 ms, Studio window not visible (BUG-017 open) |
| 6 | Hold follow-up | **TESTED** static: idle clean on 5 body scales + owner avatar; curls clip, extended-arm lifts clean (BUG-027). Layered clothing / accessories NOT TESTED. Hold values unchanged |
| 7 | Visual review | **NOT DONE** - no model changed; capture set not taken, Studio window minimised (BUG-028) |
| 8 | Documentation | Done |

Changed files in that pass (committed as `f84bf73` and pushed with the owner's approval):
- New: `Game/ReplicatedStorage/Config/AssetValidationConfig.luau`
- Edited code: `tools/builders/build_dumbbells_v2.luau`, `Game/StarterPlayer/StarterPlayerScripts/Client/DisplayAnimator.client.luau`
- Edited docs: `Documentation/DUMBBELLS_V2.md`, `DESIGN_STANDARD.md`, `ASSET_MANIFEST.md`, `ANIMATION_MANIFEST.md`, `VFX_MANIFEST.md`, `BUG_REPORT.md`, `DECISIONS.md`, `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `PROGRESS.md`
- Studio (unsaved place): `Dumbbells_v2` and `Showcase_v2` rebuilt by the hardened builder (same geometry); `ReplicatedStorage.Config.AssetValidationConfig` added; `DisplayAnimator` updated. All test rigs lived only inside Play sessions.
Not touched: DataService, remotes, farm, economy, training, jump, UI, `Dumbbells_v1`, `Workspace.Showcase`. Nothing saved or published. No merge.

Waiting on the owner:
1. Keep the Studio window visible and focused for one short session so frame rate (BUG-017) and the capture set (BUG-028) can be done.
2. Review the ten tiers; approve / reject. Decide held size (BUG-016) and the lift family (BUG-027).
3. (done) Push approved and made: `f84bf73`. Saving the place is still open.

Open bugs for this set: BUG-015 (owner's eye), BUG-016, BUG-017, BUG-023, BUG-024 (partly), BUG-027, BUG-028. Single source: `BUG_REPORT.md`.

---
## History: Dumbbells V2 review fix (second pass) — committed as `a3e2e8c`

Reviewer's list after commit `f8b0884`, and what was done (details and real outputs: `Documentation/DUMBBELLS_V2.md` §8):

| # | Item | State |
|---|---|---|
| 1 | Builder safety | Transactional build + automated validation. TESTED: forced validation failure and forced runtime error both left the previous v2 untouched; normal run applied. |
| 2 | Model polish | Crystal, Flame, Neon Energy reworked; the other seven untouched. Seen in Studio. Owner review pending. |
| 3 | Hold test | All ten on an R15 rig and on the owner's avatar. Result: scale 1.0 for all, Galaxy +0.15 outward; 0 body intersections. Smaller scales were worse. Size at 1.0 needs the owner's eye. |
| 4 | DisplayAnimator | No `WaitForChild`; lazy resolution; one Heartbeat; distance cull; pulses at 20 Hz; published stats. TESTED for first arrival; stream-out/in cycle NOT TESTED. |
| 5 | Lighting & VFX | Lights toned down, checked with characters holding every tier. Mobile NOT TESTED. |
| 6 | Docs | AN-D01..03 namespace; "nothing exists" line corrected; BUG-015..024 statuses live in `BUG_REPORT.md` only. |

Changed files in this pass (committed in the same commit as this note and pushed to `origin/feature/reference-study` with the owner's approval; see `git log`):
`tools/builders/build_dumbbells_v2.luau`, `Game/StarterPlayer/StarterPlayerScripts/Client/DisplayAnimator.client.luau`, `Documentation/DUMBBELLS_V2.md`, `DESIGN_STANDARD.md`, `ASSET_MANIFEST.md`, `ANIMATION_MANIFEST.md`, `VFX_MANIFEST.md`, `BUG_REPORT.md`, `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `PROGRESS.md`, and 4 new PNG in `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06_review_fix/`.
Not touched: DataService, remotes, farm, gameplay, UI, `Dumbbells_v1`, `Workspace.Showcase`. No egg or pet was made.

Open after this pass: BUG-017 frame rate unmeasured, BUG-023 animator cost, BUG-016 size decision, BUG-024 other bodies, mobile.

---
## History: Finalize design & start real development — Dumbbells V2 built as PROTOTYPE (first pass)

Status words now follow `Documentation/DESIGN_STANDARD.md` §1 (NOT STARTED / IN PROGRESS / PROTOTYPE / IMPLEMENTED / TESTED / APPROVED).

| Phase of the owner's request | State |
|---|---|
| 0 Check git, docs, Studio; fix conflicting status docs | Done. All 19 listed documents exist; stale "not pushed / uncommitted" lines corrected in place, history kept. |
| 1 Design standard | `Documentation/DESIGN_STANDARD.md` written (rules, rarity identity, budgets, QC list). Items without reference evidence are marked as proposals. |
| 2 Real assets — Dumbbells V2 | **PROTOTYPE**: 10 models in `ReplicatedStorage.Assets.Equipment.Dumbbells_v2`, showcase in `Workspace.Showcase_v2`. `Dumbbells_v1` untouched. |
| 3 Animation / VFX prototypes | **PROTOTYPE, TESTED** for display spin/float, pulse, rotating sub-parts; 9 emitter types. No animation asset exists. |
| 4 UI architecture | **NOT STARTED** this round (deliberately: one thing at a time; owner's further UI references still expected). |
| 5 QC | Done for what could be checked; results in `ASSET_MANIFEST.md`. Performance and mobile **not** tested. |
| 6 Docs | This file, PROGRESS, CHATGPT_HANDOFF, ASSET/ANIMATION/VFX manifests, BUG_REPORT (015–020), DECISIONS (D-016). |

Changed files (committed as `f8b0884`; pushed to `origin/feature/reference-study` together with the follow-up status commit (verify with `git log origin/feature/reference-study`); the owner approved both the commit and the push of this branch only - no merge into `main` or `develop`):
- New: `Documentation/DESIGN_STANDARD.md`, `Documentation/DUMBBELLS_V2.md`, `tools/builders/build_dumbbells_v2.luau`, `Game/StarterPlayer/StarterPlayerScripts/Client/DisplayAnimator.client.luau`, `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06/` (8 PNG).
- Edited: `CURRENT_TASK.md`, `PROGRESS.md`, `CHATGPT_HANDOFF.md`, `DECISIONS.md`, `BUG_REPORT.md`, `Documentation/ASSET_MANIFEST.md`, `ANIMATION_MANIFEST.md`, `VFX_MANIFEST.md`.
- Studio (unsaved place): added `Dumbbells_v2`, `Showcase_v2`, client script `DisplayAnimator`. No existing instance, remote, data field or game system was changed.

Waiting on the owner: look at `Workspace.Showcase_v2` in Studio and approve / reject per tier; decide hold scale (BUG-016); save the place (still PlaceId 0 — the new models exist only in the open Studio session).

Next, in order: fix what the owner rejects → remaining QC (performance with a focused window, phone, all tiers in hand, shop thumbnail) → Eggs → Phase 4 UI architecture.

---
## Repository state (verified 2026-12-06 with `git status` and `git ls-remote origin`)

| Branch | Commit | On GitHub |
|---|---|---|
| `main`, `develop` | `fcb5f4e` | yes |
| `feature/reference-study` (current) | `4d3ae7f617e162dab0240be1d726bd8c8430d0e2` (`4d3ae7f`), parent `5e390c6fba70aaa1b7593871148c335fa0ec8df5` (history: `f8b0884` prototype → `feb5f84` status docs → `a3e2e8c` review fix → `f84bf73` final QC gate → `e43c32c` fourth-pass QC hardening → `38e798f` fifth-pass status sync + BUG-031 exhaustion test → `5e390c6` pass-6 documentation sync → `4d3ae7f` owner approval record D-022 + QC capture set) | yes - **PUSHED** 2026-12-06 with the owner's approval; `git ls-remote origin` returns `4d3ae7f` for this branch (local HEAD checked separately: same). **NOT MERGED** into `main` or `develop` |
| `feature/farm-world` | `a06ebf0` | local branch name only; the commit itself is contained in `feature/reference-study` |

Older entries below that say "not pushed" or "uncommitted" describe the moment they were written and are kept as history.

---
## History: Reference study & visual direction — Phases A–C done, waiting at Phase D

Owner's phases: A study + collect images · B analyse · C direction documents · **D owner review + more UI references (we are here)** · E build plan in parts · F build after approval.

Done (documents only; no map, model, code or Figma change):
- Access: Claude Code **could not enter** the reference experience. All evidence is the owner's stills: 20 files stored unmodified in `REFERENCE_STUDY/` + 2 seen in chat without files.
- Public metadata of the linked experience does not match the screenshots' mechanics (see `REFERENCE_ANALYSIS.md` §3.0) — owner to confirm the source.
- `REFERENCE_ANALYSIS.md` §3 rewritten: evidence limits, world, gameplay loop, UI system, what we take / do not copy, policy flags.
- New in `Documentation/`: `MAP_VISUAL_DIRECTION.md`, `MODEL_ART_DIRECTION.md`, `ANIMATION_DIRECTION.md`, `UI_DESIGN_PLAN.md`, `UI_ANIMATION_SPEC.md`, `FIGMA_WORKFLOW.md`, `ASSET_REQUIREMENTS.md`. Each separates: found in reference / our direction / waiting on owner.
- Figma connector checked: working (Starter plan, 3-page limit).

Not possible from stills (needs owner video or captures): map overview, spawn, NPCs, all animation, VFX in motion, window transitions, mobile layout.

Git: branch `feature/reference-study` (cut from `feature/farm-world` at `a06ebf0`). The above was committed as `7f49189` (reference images git-ignored). ~~Nothing pushed since `fcb5f4e`.~~ **Corrected 2026-12-06:** pushed later the same day — see the status block at the top of this file.

### Second pass, same day — manifest set (written as "uncommitted"; since committed as `b400b82` and pushed)
Owner asked for the reference analysis under eight topics and for six more documents. **No new evidence arrived** (still 20 stored stills + 2 seen in chat); this pass reorganises and itemises, it does not add observations.
- `REFERENCE_ANALYSIS.md` §3.0b: coverage table for the eight topics — map partial, 3D models partial (no NPC in any image), character animation not verifiable, VFX static only, UI good for layout/styling, UI animation not verifiable, shops/NPC sellers partial, HUD/power display good.
- New in `Documentation/`: `WORLD_DESIGN.md` (8 worlds, travel, per-world identity), `ART_DIRECTION.md` (identity, palette, rules), `ANIMATION_MANIFEST.md` (itemised, IDs, all "none"), `VFX_MANIFEST.md` (itemised; 7 emitters exist), `UI_DESIGN_SYSTEM.md` (tokens, components, layout-by-function, HUD placement), `ASSET_MANIFEST.md` (what exists, with asset IDs and issues).
- Document roles, to avoid overlap: `MAP_VISUAL_DIRECTION` = island layout · `WORLD_DESIGN` = all worlds · `ART_DIRECTION` = global rules · `MODEL_ART_DIRECTION` = per-family model rules · `ANIMATION_DIRECTION` = feel · `ANIMATION_MANIFEST` = list · `UI_DESIGN_PLAN` = the 20 windows · `UI_DESIGN_SYSTEM` = tokens/components · `ASSET_REQUIREMENTS` = to make · `ASSET_MANIFEST` = exists.
- No code, map, model or Figma change. No UI built. ~~Not committed, not pushed.~~ **Corrected:** committed as `b400b82` and pushed to `origin/feature/reference-study` with the owner's approval.

Waiting on the owner: more UI references; video of motion; confirm the reference source; review the direction documents; decisions D-012 (mesh source) and D-013 (paid luck/ads/trading); approval to commit.

---
Earlier entries below are history.

## History: Reference Map system — done (written as "uncommitted"; later committed as `a06ebf0`); Phase 2 paused

Owner instruction: prepare a reference-screenshot system; do not edit the map or create models; no push without permission.

Done:
- Studio MCP `screen_capture` works again (needs a visible Studio window, one request at a time; limits in `REFERENCE_SCREENSHOTS/README.md`).
- Six captures of the current map saved as PNG in `REFERENCE_SCREENSHOTS/current_map/2026-12-06/` (top, 2 oblique, 2 player-level, 1 close). Each file was reopened and decoded: 1244×753, valid PNG signature, non-black.
- Folders for future owner references: `REFERENCE_SCREENSHOTS/owner_references/{map,ui,assets}/`.
- `REFERENCE_ANALYSIS.md` created: context, capture table, developer's reading, tables for the reviewer and a fixed response format.
- New bugs from the captures: BUG-013 (farm pads and training mats hidden under grass), BUG-014 (trees inside farm plots). BUG-006 (black screenshots) explained.

Not done / limits: no Play-mode capture with character and HUD, no training-zone close-up, no dumbbell showcase capture, no mobile aspect ratio.

Map and models: **not changed**. Code: not changed.

Git: on branch `feature/farm-world` (cut from `develop`). Uncommitted: `REFERENCE_SCREENSHOTS/`, `REFERENCE_ANALYSIS.md`, and edits to `BUG_REPORT.md`, `CURRENT_TASK.md`, `PROGRESS.md`, `CHATGPT_HANDOFF.md`. Nothing committed or pushed since `fcb5f4e`.

Waiting on the owner: reference images, approval to commit, and the go-ahead to resume Phase 2 (which should start with BUG-013).

---
Earlier entries below are history.

## Task
Collaboration setup: inspect the project, write the collaboration documents, prepare git and the GitHub remote
(`https://github.com/Napat2545pp/leg-power-cosmic-egg`). No commit and no push until the owner has reviewed and approved.

## Update 2026-12-06 (final): pushed — collaboration setup complete

- Owner approved the push. `main` and `develop` are on `origin` at `fcb5f4e`, both tracking their remote branches.
- Verified with `git ls-remote origin`: `HEAD`, `refs/heads/main`, `refs/heads/develop` all at `fcb5f4e`.
- This note and the matching lines in `PROGRESS.md` / `CHATGPT_HANDOFF.md` were written after the push and are uncommitted; they go in with the next commit on a `feature/*` branch.
- Next task: Phase 2 — Farm World, on `feature/farm-world` cut from `develop`. Each new commit and push still needs the owner's approval.

## Update 2026-12-06: first commit made, not pushed

- Owner signed in to GitHub; `git ls-remote origin` succeeded and returned nothing: the remote repository is empty.
- Owner set `user.name` / `user.email` and approved the first commit.
- First commit on `main` (26 files: documents, `Game/`, `tools/sync/`, `.gitignore`); `develop` created from the same commit.
- **Not pushed.** Push needs separate approval. Planned push: `main` and `develop` to `origin`.
- Next work goes on `feature/<name>` branches cut from `develop`.

## Update 2026-12-06 (earlier): git installed, repo initialised, remote not yet reachable

- Git 2.56.1 installed with winget (owner approved). Path: `C:\Program Files\Git\cmd\git.exe` (a new terminal is needed for `git` on PATH).
- `git init -b main` in `D:\Roblox`; `origin` = `https://github.com/Napat2545pp/leg-power-cosmic-egg.git`.
- `git status`: no commits; everything untracked (`.gitignore`, 7 root documents, `TASKS.md`, `Documentation/`, `Game/`, `tools/`); `tools/sync/out/` ignored as intended.
- `git ls-remote origin` failed: GitHub asks for a username, i.e. the repository is private or does not exist. Sign-in is the owner's step; remote history is still unknown.
- `user.name` / `user.email` are not configured; required before the first commit.
- **No commit, no branch other than `main`, no push.**

Waiting on the owner: (1) sign in to GitHub for git, (2) set commit name/email, (3) review, then approve the first commit, (4) approve the push separately.

---
The section below is the earlier state of this task, kept for history.

## Status: documents done, git blocked

| Step | State |
|---|---|
| Inspect disk project | Done — 9 Luau files, 2 sync tools, 6 documents (before this task) |
| Inspect Studio place | Done — see `ARCHITECTURE.md` §2 |
| Write CLAUDE.md, CHATGPT_HANDOFF.md, CURRENT_TASK.md, ARCHITECTURE.md, DECISIONS.md, BUG_REPORT.md | Done |
| Update README.md, PROGRESS.md | Done; previous versions copied to `Documentation/_archive/` |
| `.gitignore` | Done |
| `git status` | **Not possible** — git is not installed (not on PATH, not in the usual install folders). No `.git` folder exists. |
| Connect remote | **Blocked** by the above |
| Remote repository check | GitHub's public API returned 404 for the repository: it is private, or the name differs, or it does not exist yet |

## Changed files in this task
New: `CLAUDE.md`, `CHATGPT_HANDOFF.md`, `CURRENT_TASK.md`, `ARCHITECTURE.md`, `DECISIONS.md`, `BUG_REPORT.md`, `.gitignore`, `Documentation/_archive/README_2026-12-05.md`, `Documentation/_archive/PROGRESS_2026-12-06_phase1.md`.
Rewritten: `README.md`, `PROGRESS.md`.
Untouched: everything under `Game/`, `tools/`, and the three obsolete documents (`TASKS.md`, `Documentation/GAME_DESIGN.md`, `Documentation/SYSTEM_ARCHITECTURE.md`).
Studio: nothing changed (read-only inspection).

## Tests in this task
None needed (no code change). Inspection results are recorded in `ARCHITECTURE.md` and `BUG_REPORT.md`.

## Waiting on the owner
1. Approve installing git (`winget install --id Git.Git -e`) or install it yourself.
2. Confirm the repository exists, whether it is private, and whether it already has commits.
3. Review the documents; then approve the first commit, and separately the first push.

## Planned git steps once unblocked (nothing here runs without approval)
1. `git init -b main`, `git remote add origin <url>`, `git fetch` to see whether the remote already has history.
2. If the remote has commits: stop and report; do not overwrite.
3. After approval: first commit on `main`, create `develop`, later work on `feature/*`.
4. Push only after separate approval.

## After this task
Phase 2 — Farm World (see `PROGRESS.md`).
