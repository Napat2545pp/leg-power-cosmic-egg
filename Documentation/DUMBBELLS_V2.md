# DUMBBELLS V2 — build plan and record

Created 2026-12-06. **Read order:** §11.1 (current status, canonical list) and §13 (next phase) → §12 (owner look, capture set, approval) → §11 (current status + backup-name exhaustion test) → §10 (QC hardening, fourth pass) → §9 (final QC gate) → §8 (review fix) → §1–7 (first pass, **historical**: numbers and test statements there are superseded where §8 or §9 differ). Status of the set: **APPROVED by the owner on 2026-12-06 for visual design, all ten tiers** (§12.5, D-022); technical QC items remain open. Older sections say PROTOTYPE / not approved: true when written, HISTORICAL now.

## 1. Why v2
v1 (`ReplicatedStorage.Assets.Equipment.Dumbbells_v1`) is ten generated meshes with inconsistent size and orientation, four failing textures (BUG-005), two off-concept tiers, no grip point, no VFX. v1 is **kept untouched as backup**.

## 2. Build route (decision D-016)
Built from Roblox Parts by a script kept in git: `tools/builders/build_dumbbells_v2.luau`.
- Reproducible and reviewable: the reviewer can read every shape; the place can be rebuilt from the repository.
- Publishes nothing on the owner's account, needs no texture uploads, exact scale and orientation.
- Cost: more instances than a single mesh and a blocky look at close range. So v2 is a **PROTOTYPE**; converting each tier to one MeshPart is a later step that depends on D-012.

## 3. Model contract (all ten)
- Location `ReplicatedStorage.Assets.Equipment.Dumbbells_v2.<Name>` (Model).
- Bar along the model's X axis; model pivot = centre of the grip.
- `Handle` = PrimaryPart, with Attachment `Grip` at the centre. Grip length between the inner collars 1.2 studs, diameter 0.34 — fits an R15 hand.
- Every part: Anchored false, CanCollide false, CanQuery false, CanTouch false, Massless true, welded to `Handle` with WeldConstraint.
- Nothing above or behind the grip closer than the collars, so the forearm does not clip.
- Model attributes: `Tier` (1–10), `TierId`, `DisplayName`, `Version` = 2.
- Animated sub-parts are tagged (CollectionService) and driven on the client by `DisplayAnimator`.

## 4. The ten tiers

| # | Name (model) | Head shape | Hero feature | Materials | VFX / motion |
|---|---|---|---|---|---|
| 1 | Basic Iron (`BasicIron`) | three stacked round plates, smaller outward | cast seams and hex end nut | dark metal, rubber grip | none |
| 2 | Heavy Steel (`HeavySteel`) | hexagonal prism blocks | bevel band with rivets, brass boss | diamond plate, brass | none |
| 3 | Power Core (`PowerCore`) | open square frame of two plates and four corner pistons | glowing core ball seen through the frame | metal, neon, hazard collars | core pulse, sparks, light |
| 4 | Neon Energy (`NeonEnergy`) | hollow double ring with hub and spokes | energy tubes running along the bar | neon, glass | chasing pulse round the rings, light |
| 5 | Crystal (`Crystal`) | cluster of angled shards | layered facets round a bright heart | glass, neon | sparkles, heart pulse |
| 6 | Flame (`Flame`) | magma ball in broken rock shell | flame tongues rising from each head | neon, basalt | fire and embers, flicker |
| 7 | Frost (`Frost`) | six-arm snowflake | branched arms, icicles under the bar | ice, glass | snow drift, cold light |
| 8 | Toxic Core (`ToxicCore`) | caged glass tank | liquid tank with valve wheel and feed pipe under the bar | glass, neon, corroded metal | bubbles, liquid pulse |
| 9 | Galaxy (`Galaxy`) | planet with tilted rings | moons orbiting each planet | neon, glass, foil | orbiting moons, star motes |
| 10 | Divine (`Divine`) | light orb in gold cradle | feathered wings and halo rings | gold metal, neon | rotating halos, aura, light |

## 5. Showcase
`Workspace.Showcase_v2`: one row in colour on pedestals (tagged for spin and float), one row in flat grey for the silhouette check, name plates. The v1 showcase stays where it is.

## 6. Build and test record (2026-12-06)

Built four times in one session (first build, showcase layout + silhouette contrast, Crystal enlarged, Galaxy ring tilt + Divine wings + lights toned down). `Dumbbells_v1` was checked before and after every run: 10 models, untouched.

| # | Model | Parts | Emitters | Lights | Size at scale 1 (studs) |
|---|---|---|---|---|---|
| 1 | BasicIron | 52 | 0 | 0 | 3.7 × 1.7 × 1.7 |
| 2 | HeavySteel | 60 | 0 | 0 | 3.9 × 1.8 × 1.9 |
| 3 | PowerCore | 60 | 2 | 2 | 3.6 × 1.5 × 1.5 |
| 4 | NeonEnergy | 96 | 0 | 2 | 3.9 × 1.7 × 1.7 |
| 5 | Crystal | 86 | 2 | 2 | 4.6 × 1.8 × 1.6 |
| 6 | Flame | 52 | 4 | 2 | 3.9 × 2.0 × 1.4 |
| 7 | Frost | 106 | 2 | 2 | 3.3 × 2.3 × 2.0 |
| 8 | ToxicCore | 62 | 2 | 2 | 4.0 × 1.7 × 1.3 |
| 9 | Galaxy | 86 | 2 | 2 | 4.0 × 2.2 × 1.9 |
| 10 | Divine | 146 | 2 | 2 | 5.8 × 2.0 × 1.8 |

Total 806 parts for the set; all inside the ≤150-part prototype budget.

Tests actually run (Studio playtest, one player, R15):
- All ten: `Handle` is PrimaryPart, `Grip` attachment exists, 0 unwelded parts.
- Hold: Toxic Core at scale 1.0 and Divine at scale 0.8 welded to `RightHand` with `C0 = CFrame.new(0,-0.15,0) * CFrame.Angles(0, 90°, 0)`. Bar sits in the fist front-to-back; handle 0.150 stud from the hand centre; no part drifted; character health 100. Captures 06 and 07.
- Motion: display spin/float 10/10 after a fix (BUG-018); pulse, ring/moon/halo rotation measured (numbers in `ANIMATION_MANIFEST.md`).
- VFX: 16/16 showcase emitters enabled on the client.
- Output: no script errors in either playtest.

Not tested / known gaps: performance (BUG-017), phone, tiers 1–7 and 9 in the hand, lift animation, ViewportFrame thumbnail for the shop UI, final light values in a hold test (BUG-019), Crystal quality (BUG-015), hold scale (BUG-016).

## 7. How to rebuild (historical - current steps are in §9.9; the config module must be synced first)
1. `python tools/sync/build_bundle.py`; copy `tools/builders/build_dumbbells_v2.luau` into `tools/sync/out/`.
2. `python -m http.server 8123 --bind 127.0.0.1 --directory tools/sync/out`
3. In Studio (Edit mode, HTTP requests allowed) run: `loadstring(game:GetService("HttpService"):GetAsync("http://127.0.0.1:8123/build_dumbbells_v2.luau", true))()`
The script replaces only `Dumbbells_v2` and `Showcase_v2` and stops if `Dumbbells_v1` is missing.

## 8. HISTORICAL status wording, test results stand - Review fix, second pass (2026-12-06) - supersedes the numbers in section 6 where they differ

Status after this pass: still **PROTOTYPE**. Not APPROVED.

### 8.1 Builder is transactional
1. Everything is built into containers that are not in the DataModel.
2. Each model is validated as soon as it is built.
3. Only if all ten pass and the showcase check passes are the new containers parented; the previous `Dumbbells_v2` / `Showcase_v2` are renamed, and destroyed only after the new ones are in place.
4. On a failed check or a runtime error the temporary containers are destroyed and the previous ones stay.
5. `Dumbbells_v1` and `Workspace.Showcase` are only counted (before/after) to prove they were not touched.

Tested in Studio: (A) part limit lowered in memory to force a validation failure -> `NOT APPLIED`, previous folder and showcase were the identical instances afterwards, no leftovers; (B) `error()` injected into the Divine function -> `NOT APPLIED`, same result; (C) normal run -> `APPLIED`. v1 descendants 30 -> 30, old showcase 112 -> 112 in every run.

### 8.2 Automated validation (per model)
PrimaryPart is `Handle` - `Grip` attachment - every other part has a Weld/WeldConstraint to a part of the same model - part count 20-150 - length 3.0-6.2, height/depth <= 2.7 - no anchored part - CanCollide/CanQuery/CanTouch off and Massless on - emitters <= 4 and total rate <= 40 /s - lights <= 2, no shadows - nothing except the handle and its sleeve inside |x| < 0.55 (grip zone) - `Tier`, `Version`, `HoldScale` attributes.

Final run:
```
PASS  1 BasicIron   parts= 52 weld=ok grip=ok anchored=0 collide=0 emit=0( 0/s) lights=0 size=3.7x1.7x1.7 hold=1.00/0.00
PASS  2 HeavySteel  parts= 60 weld=ok grip=ok anchored=0 collide=0 emit=0( 0/s) lights=0 size=3.9x1.8x1.9 hold=1.00/0.00
PASS  3 PowerCore   parts= 60 weld=ok grip=ok anchored=0 collide=0 emit=2(10/s) lights=2 size=3.6x1.5x1.5 hold=1.00/0.00
PASS  4 NeonEnergy  parts=148 weld=ok grip=ok anchored=0 collide=0 emit=0( 0/s) lights=2 size=3.9x1.7x1.7 hold=1.00/0.00
PASS  5 Crystal     parts=124 weld=ok grip=ok anchored=0 collide=0 emit=2(12/s) lights=2 size=5.0x1.5x1.7 hold=1.00/0.00
PASS  6 Flame       parts= 84 weld=ok grip=ok anchored=0 collide=0 emit=4(38/s) lights=2 size=4.0x2.3x1.4 hold=1.00/0.00
PASS  7 Frost       parts=106 weld=ok grip=ok anchored=0 collide=0 emit=2(10/s) lights=2 size=3.3x2.3x2.0 hold=1.00/0.00
PASS  8 ToxicCore   parts= 62 weld=ok grip=ok anchored=0 collide=0 emit=2(12/s) lights=2 size=4.0x1.7x1.3 hold=1.00/0.00
PASS  9 Galaxy      parts= 86 weld=ok grip=ok anchored=0 collide=0 emit=2(12/s) lights=2 size=4.0x2.2x1.9 hold=1.00/0.15
PASS 10 Divine      parts=146 weld=ok grip=ok anchored=0 collide=0 emit=2(16/s) lights=2 size=5.8x2.0x1.8 hold=1.00/0.00
PASS showcase: 10 display + 10 silhouette models, anchored roots
RESULT: APPLIED
```
Set total: 928 parts. Neon Energy (148) and Divine (146) are at the edge of the 150 budget.

### 8.3 Models reworked (only these three; the other seven are byte-for-byte the same functions)
- **Crystal**: no longer spikes round a ball. Rock matrix -> hexagonal main point with a three-step tip (translucent) -> glowing core rod inside and a glowing core band at its base -> four satellite points of different length and angle. 86 -> 124 parts.
- **Flame**: stepped square spikes replaced by four tongues of overlapping spheres that shrink and curl, each with a pale inner core; flicker phase differs per sphere; fire 14 /s + embers 5 /s per head. 52 -> 84 parts.
- **Neon Energy**: three hub diameters, a dark hexagonal carrier behind each ring, six spokes alternating between the two ring planes, links with outer nodes, a small front ring; pulse is a travelling bright lobe, opposite on the two rings; light halved. 96 -> 148 parts.

### 8.4 Hold test, all ten tiers
Method: dumbbell welded to `RightHand` with `C0 = CFrame.new(HoldOffset, -0.15, 0) * CFrame.Angles(0, 90 deg, 0)`; every visible dumbbell part tested with `GetPartsInPart` against the body parts. Scales 1.0/0.9/0.8/0.7/0.6 and offsets 0/0.15/0.30 were tried. Two bodies: a default blocky R15 rig (static) and the owner's avatar (idle animation, three samples per combination, worst kept).

| Tier | Chosen scale | Outward offset | Body hits at chosen values (rig / owner avatar) | Length vs rig height | Note |
|---|---|---|---|---|---|
| Basic Iron | 1.0 | 0 | 0 / 0 | 69 % | |
| Heavy Steel | 1.0 | 0 | 0 / 0 | 72 % | at 0.8: touches upper leg on the avatar |
| Power Core | 1.0 | 0 | 0 / 0 | 65 % | at 0.8: touches upper leg |
| Neon Energy | 1.0 | 0 | 0 / 0 | 71 % | |
| Crystal | 1.0 | 0 | 0 / 0 | 92 % | at 0.8: touches leg and lower torso |
| Flame | 1.0 | 0 | 0 / 0 | 73 % | flames rise beside the forearm |
| Frost | 1.0 | 0 | 0 / 0 | 61 % | |
| Toxic Core | 1.0 | 0 | 0 / 0 | 73 % | at 0.8: touches leg and lower torso |
| Galaxy | 1.0 | 0.15 | 0 / 0 | 74 % | at offset 0 the ring and moons cut torso and leg (8 parts) |
| Divine | 1.0 | 0 | 0 / 0 | 107 % | longer than the character is tall |

Why smaller is not safer: with the arm down the bar runs front-to-back, so the heads sit in front of and behind the leg. Shrinking pulls the heads in toward the leg. The earlier guess that 0.8 would be cleaner (section 6, BUG-016) was wrong.
Handle centre to hand centre: 0.150 stud (0.212 for Galaxy with its offset). Rotation: bar front-to-back, model up = world up, so flames, halos and the Toxic pipe keep their intended orientation.
Limits: idle pose only; accessories could not be judged (their collision is a box); only two bodies; the size at 1.0 is a look the owner has to accept or reject.

### 8.5 Lighting and VFX while held
All emitters enabled on every held tier; spin and pulse running (numbers in `ANIMATION_MANIFEST.md`). Brightest light 0.90 (Divine). Captures 02-04 show rigs and the owner's avatar readable. Mobile: NOT TESTED.

### 8.6 Performance - what was really measured
- `DisplayAnimator` script time: avg 3.23 ms, max 3.51 ms per Heartbeat, for 352 instance updates (10 display roots + 16 spin welds + 326 pulses) with 10 showcase and 11 held dumbbells in range. 500 instances registered in total (the copies in ReplicatedStorage are registered but never updated).
- That figure is a worst case of a throttled client: Studio ran at 3.3 Heartbeats per second, so every frame also ran the 20 Hz pulse pass. At a normal frame rate about a third of frames would run it. The normal-rate cost is an estimate, not a measurement.
- Frame rate: NOT MEASURED (Studio throttled to exactly 300 ms per frame under MCP control, as before).
- Phone: NOT TESTED.

## 9. HISTORICAL status wording, test results stand - Final QC gate before Eggs (2026-12-06, third pass) - supersedes 8.1, 8.2 and 8.6 where they differ

Previous reviewed state: commit `a3e2e8c`. Status after this pass: still **PROTOTYPE**; only the owner can set APPROVED. No model geometry changed in this pass (part counts identical to section 8). No egg, pet, gameplay system, remote, data field or UI was created or changed.

Evidence labels used below: **TESTED** = ran in Studio, output pasted; **NOT TESTED / NOT MEASURED** = not done, reason given; **Code reviewed** = read only.

### 9.1 Transaction (builder swap and rollback) - TESTED
Sequence now: build off-tree -> validate every model, the showcase, and the v1 fingerprints -> rename previous containers to `Dumbbells_v2__backup_<8 hex>` / `Showcase_v2__backup_<8 hex>` -> install **both** new containers -> verify (canonical `FindFirstChild` returns the new instance, exactly one container of each name, 10 models each with a PrimaryPart, v1 fingerprints unchanged) -> only then destroy the backups. No yield between the first rename and the verdict. Any error in that block: new containers destroyed, previous names restored, restoration verified.
Stale containers matching `Dumbbells_v2__*` / `Showcase_v2__*` from an interrupted run are reported as a WARNING and never destroyed. Two containers with a canonical name -> the builder refuses to run.
First line of the output is always one of: `BUILD FAILED`, `VALIDATION FAILED`, `SWAP FAILED / ROLLED BACK` (with `(INCOMPLETE - manual check needed)` if restoration could not be verified), `APPLIED`.

| Case (Studio, Edit mode) | First line returned | Previous `Dumbbells_v2` / `Showcase_v2` afterwards | v1 / old showcase fingerprint |
|---|---|---|---|
| Config module not synced | `BUILD FAILED - ...AssetValidationConfig is missing. Run tools/sync first. Nothing was built or changed.` | same instances | not reached |
| `validation` (forced FAIL on tier 3) | `VALIDATION FAILED - see FAIL lines \| nothing was swapped` | same instances | `30:1467965047` / `112:1880082244` before and after |
| `defects` (real defects injected, see 9.3) | `VALIDATION FAILED - ...` | same instances | unchanged |
| `build_error` (`error()` in tier 7) | `BUILD FAILED - ...:754: forced build error (test hook) \| nothing was swapped` | same instances | unchanged |
| `swap_error` (`error()` after the first new container is installed) | `SWAP FAILED / ROLLED BACK`, `swap failed at stage 'install Dumbbells_v2'`, `rollback verified` | same instances, canonical names restored, no leftover | unchanged |
| normal run with a dummy `Dumbbells_v2__backup_QCTEST` present | `APPLIED - Dumbbells_v2 and Showcase_v2 replaced` + `WARNING stale backup container(s) found and left alone` | new instances; dummy still there (removed by the test afterwards) | unchanged |

"Same instances" was checked with `GetDebugId` before and after each run.

### 9.2 Safe test procedure
In the Studio command bar (Edit mode), before running the builder: `shared.LP_BUILDER_TEST = "validation"` (or `"defects"`, `"build_error"`, `"swap_error"`). The flag is read once and cleared, and the output carries a `TEST MODE:` line, so a forgotten flag cannot affect the next run. None of the four modes can end in `APPLIED`.

### 9.3 Validation added in this pass - TESTED
A failed check adds a FAIL reason and blocks the swap; nothing is report-only. Existing checks were kept.
- Weld graph: flood fill from `Handle` over joints that are enabled and have both parts inside the model; every BasePart must be reached (`graph=n/n`).
- Joints: `Part0`/`Part1` missing or outside the model -> fail; `Enabled == false` -> fail.
- `Grip` attachment: at the handle centre, not rotated.
- Grip sleeve: the builder marks the one sleeve with attribute `IsGripSleeve`; it must be a cylinder on the handle axis, diameter <= 0.45, at most one. A part merely *named* `GripSleeve` gets no exemption from the grip-zone check.
- `HoldScale` numeric in 0.5-1.5; `HoldOffset` numeric within +-0.5; `TierId`, `DisplayName` strings.
- Lights: class `PointLight`, `Shadows` off, `Range` <= 12, `Brightness` <= 1.0, count <= 2.
- Emitters: `Enabled` and `Rate` > 0, count <= 4, total rate <= 40 /s.
- Showcase: 10 display + 10 silhouette models, anchored roots, each tier exactly once, `LPDisplay` tag and its four attributes on display models, no emitter/light/tag left on a silhouette.
- `Dumbbells_v1` and `Workspace.Showcase`: fingerprint (descendant count + names + classes + part placement) before vs after; a difference is a validation failure.

Proof the new checks fire (`defects` mode injects one real defect per rule into tier 3):
```
FAIL  3 PowerCore   parts= 61 graph=59/61 joints(bad/off)=1/1 grip=false sleeve=1 ... emit=2(10/s,off 1) lights=3(bad 1) ... hold=9.00/-1.00
       - Grip is not at the handle centre
       - 2 part(s) not connected to the handle through enabled welds
       - 1 joint(s) with a missing or outside part
       - 1 disabled joint(s)
       - 1 emitter(s) disabled or with rate 0
       - 3 lights over 2
       - 1 light(s) of the wrong class, with shadows, or over range/brightness limits
       - 1 part(s) inside the grip zone
       - HoldScale 9 not a number in 0.5-1.5
       - HoldOffset wide not a number within +-0.5
```
Normal run, all ten:
```
PASS  1 BasicIron   parts= 52 graph=52/52 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=0( 0/s,off 0) lights=0(bad 0) size=3.7x1.7x1.7 hold=1.00/0.00
PASS  2 HeavySteel  parts= 60 graph=60/60 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=0( 0/s,off 0) lights=0(bad 0) size=3.9x1.8x1.9 hold=1.00/0.00
PASS  3 PowerCore   parts= 60 graph=60/60 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=2(10/s,off 0) lights=2(bad 0) size=3.6x1.5x1.5 hold=1.00/0.00
PASS  4 NeonEnergy  parts=148 graph=148/148 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=0( 0/s,off 0) lights=2(bad 0) size=3.9x1.7x1.7 hold=1.00/0.00
PASS  5 Crystal     parts=124 graph=124/124 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=2(12/s,off 0) lights=2(bad 0) size=5.0x1.5x1.7 hold=1.00/0.00
PASS  6 Flame       parts= 84 graph=84/84 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=4(38/s,off 0) lights=2(bad 0) size=4.0x2.3x1.4 hold=1.00/0.00
PASS  7 Frost       parts=106 graph=106/106 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=2(10/s,off 0) lights=2(bad 0) size=3.3x2.3x2.0 hold=1.00/0.00
PASS  8 ToxicCore   parts= 62 graph=62/62 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=2(12/s,off 0) lights=2(bad 0) size=4.0x1.7x1.3 hold=1.00/0.00
PASS  9 Galaxy      parts= 86 graph=86/86 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=2(12/s,off 0) lights=2(bad 0) size=4.0x2.2x1.9 hold=1.00/0.15
PASS 10 Divine      parts=146 graph=146/146 joints(bad/off)=0/0 grip=true sleeve=1 anchored=0 collide=0 emit=2(16/s,off 0) lights=2(bad 0) size=5.8x2.0x1.8 hold=1.00/0.00
PASS showcase: 10 display + 10 silhouette models, anchored roots, attributes and tags correct
PASS untouched: Dumbbells_v1 30:1467965047 -> 30:1467965047 | Workspace.Showcase 112:1880082244 -> 112:1880082244
```

### 9.4 Shared validation config - done
`Game/ReplicatedStorage/Config/AssetValidationConfig.luau` (ModuleScript, pushed into Studio by `tools/sync` like every other script; data only, no game code reads it).
- `Shared` - rules for every generated asset family (single weld graph, joints inside the model, no anchored parts, no collision, light class/shadows/range/brightness, emitters enabled, hold value ranges).
- `Families.Dumbbell` - status `IN USE`; the limits that used to be `LIMITS` in the builder, unchanged in value.
- `Families.Egg`, `Families.Pet` - status `PROPOSAL`: numbers written ahead of time, **no asset and no builder exists, nothing measured**. Each family has its own part count and dimensions; nothing is inherited between families.
The builder loads it with `require(module:Clone())` (always the current source) and fails closed with `BUILD FAILED` if the module is missing or broken - tested (first row of 9.1).

### 9.5 DisplayAnimator registry and stream-out / stream-in - TESTED
Registry change: only instances inside Workspace are registered (tagged templates in ReplicatedStorage are no longer referenced: Registered went from 500 to 158 for the same scene). Entries leave on the tag-removed signal (fires on destroy and on stream-out). A 5 s rescan registers an instance moved into Workspace after tagging and drops entries no longer in Workspace. Still one Heartbeat connection, no per-instance task or connection. New stats: `CullMsPerPass`, `PulseMsPerPass`, `PulsePassesPerSecond`, `RunningCopies`.

Test (Play, 1 player, `StreamingEnabled` true, `StreamOutBehavior` Opportunistic, target radius 1024): the character was moved by the server between the showcase and a point 7 900 studs away; the client waited for the real condition (camera distance and `Showcase_v2` descendant count) before sampling. "changing" = instances whose value differed between two reads 1.5 s apart.

| Cycle | State | Showcase_v2 descendants on client | Changing display / spin / pulse | Registered | Active d/s/p | RunningCopies |
|---|---|---|---|---|---|---|
| start | near | 3854 | 10/10, 8/8, 140/140 | 158 | 10/8/140 | 1 |
| 1 | streamed out | 20 (the empty Model shells) | 0/0, 0/0, 0/0 | 10 | 0/0/0 | 1 |
| 1 | back in | 3854 | 10/10, 8/8, 140/140 | 158 | 10/8/140 | 1 |
| 2 | streamed out | 20 | - | 10 | 0/0/0 | 1 |
| 2 | back in | 3854 | 10/10, 8/8, 138/140 | 158 | 10/8/140 | 1 |
| 3 | streamed out | 20 | - | 10 | 0/0/0 | 1 |
| 3 | back in | 3854 | 10/10, 8/8, 140/140 | 158 | 10/8/140 | 1 |
| 4 | streamed out | 20 | - | 10 | 0/0/0 | 1 |
| 4 | back in | 3854 | 10/10, 8/8, 140/140 | 158 | 10/8/140 | 1 |

Reading: parts really left the client (3854 -> 20); the registry shrank to the 10 display Models that stay as shells and returned to exactly 158 = 10 + 8 + 140 every time (no duplicates, nothing left behind); `LPDisplay`, `LPSpin` and `LPPulse` all resumed. 138/140 in one sample = two pulses read the same value twice, not a stopped pulse (140 active). An earlier attempt in the same session that sampled on a fixed timer gave mislabelled rows because the throttled client lagged the server; it was discarded and replaced by the condition-based run above.
Limits: one player, Studio; not tested on a phone or with `StreamOutBehavior` LowMemory.

### 9.6 Performance - script cost MEASURED, frame rate NOT MEASURED
Frame rate: **NOT MEASURED**. `RenderStepped` was a constant 250.0 ms (min 248.4, max 252.7) in every scenario, including the empty one - a throttle, not a load figure. Bringing Studio to the foreground from a script did not lift it; later in the session the Studio window was found minimised with another application in front. No FPS number from this session may be quoted. BUG-017 stays open: needs the owner at the machine with Studio visible and focused.

Script cost of `DisplayAnimator` (its own `os.clock` timing, 8 one-second samples per scenario; Heartbeat ran at about 16 /s while rendering was throttled, so almost every Heartbeat also ran the 20 Hz pulse pass - a worst case per Heartbeat):

| Scenario | Registered | Active d/s/p | Updates per Heartbeat | Avg ms per Heartbeat | Max ms | Cull pass ms | Pulse pass ms | Render dt |
|---|---|---|---|---|---|---|---|---|
| A no showcase, no held items | 0 | 0/0/0 | 0 | 0.004 | 0.14 | 0.02 | 0.001 | 250 ms (throttled) |
| B ten showcase dumbbells | 158 | 10/8/140 | 52-54 | 1.72-1.87 | 3.9 | 0.23 | 0.34 | 250 ms (throttled) |
| C ten showcase + ten held by rigs | 306 | 10/16/280 | 96-99 | 1.75-1.97 | 3.9 | 0.32-0.41 | 0.57-0.60 | 250 ms (throttled) |

Microbenchmark of single property writes on the same client (no render cost included): display root `CFrame` write 18-45 us depending on the part count of the model it carries (Divine 45, Neon Energy 44, Power Core 18); spin `Weld.C0` write 46 us; pulse `Transparency` write 1.1 us; light `Brightness` write 0.6 us.
Where the time goes: the 10 display-root writes and the spin-weld writes (each moves a whole welded assembly), not the pulses. Neon Energy has 66 of the 132 pulsing parts; at about 2.4 us per pulse including the sine, that is roughly 0.16 ms per pulse pass. **Decision: Neon Energy pulse left as it is** - there is no measured reason to change it and its travelling-light identity depends on per-segment values. Total cost per rendered frame at a normal frame rate is not known until BUG-017 is closed.
Correction to 8.6: the "326 pulses" there included a set of held items; per ten-item set the count is 140 (132 parts + 8 lights).

### 9.7 Hold test follow-up - TESTED (overlap query), with limits
`HoldScale` 1.0 for all and Galaxy `HoldOffset` 0.15 were **not changed**. Method: R15 rigs from `Players:CreateHumanoidModelFromDescription`, anchored; dumbbell placed at `RightHand.CFrame * C0`; `GetPartsInPart` of every dumbbell part against the rig's body parts (hand excluded). Poses set through joint `Transform` on throwaway rigs only (temporary harness; no gameplay code, no animation asset).

Bodies: default blocky (1/1/1), small thin (height 0.9, width 0.7, depth 0.85), tall wide (1.05/1/1), Rthro tall (body type 1), Rthro slender (body type 1, proportion 1, width 0.7), owner's avatar. Rig heights 4.79-6.97 studs.

| Pose (shoulder flex / abduct / elbow, degrees) | Tiers with 0 body hits, per body (same order as above) |
|---|---|
| Idle 0/0/0 | 10, 10, 10, 10, 10, 10 |
| Idle, arm out 0/15/0 | 10, 10, 10, 10, 10, 10 |
| Front raise 80/0/0 | 10, 8, 10, 10, 10, 9 (Galaxy, Divine touch the torso/leg on thin bodies) |
| Front raise, arm out 80/15/0 | 10, 10, 10, 10, 10, 10 |
| Side raise 0/80/0 | 10, 10, 10, 10, 10, 10 |
| Overhead 170/15/0 | 10, 10, 10, 10, 10, 10 |
| Half press 140/25/40 | 10, 6, 10, 10, 10, 9 (head) |
| Curl 10/8/90 | 0, 0, 0, 3, 4, 0 |
| Curl top 25/8/135 | 0, 0, 0, 0, 0, 0 |
| Wide curl 10/30/90 and 20/40/120 | 0-2 |
| Curl with the wrist turned 90 degrees (bar horizontal), five variants | 0, 0, 0, 2-6, 2-6, 0 |

Findings:
1. The idle carry is clean at scale 1.0 on every body scale tested; the stored values stand.
2. Any curl that brings the hand in front of the shoulder clips at scale 1.0: with the bar upright the heads meet the upper arm and head, with the wrist turned the inner head meets the chest. This is geometry (a 3.3-5.8 stud bar, hand 1.0-1.6 studs from the body centre), not a per-tier defect.
3. Not every extended-arm pose is clean. Per pose, at scale 1.0, ten tiers on six bodies (static poses):
   - **Clean on all six bodies (60/60):** front raise **with 15 degrees of abduction** (80/15/0), side raise (0/80/0), overhead press (170/15/0).
   - **Not universally clean:** front raise **without** abduction (80/0/0) - 57/60; Galaxy and Divine touch the torso/leg on the small thin body and Divine on the owner avatar.
   - **Some collisions:** half press (140/25/40) - 55/60; four tiers touch the head on the small thin body, one on the owner avatar.
   - **Collision on every body:** all curl variants.
   Only the three poses in the first line were clean everywhere, and only as static poses; the path between poses was not tested.

Trade-off for the owner and the future training animation (not decided here):
- *Collision clearance*: three specific extended-arm poses are clean at 1.0 (see finding 3); other extended-arm poses are not automatically clean; curls would need a much smaller item or accepted clipping.
- *Character readability*: at 1.0 the item is 61-107 % of character height; extended-arm poses hold it away from the face and torso, curls put it in front of them.
- *Equipment size*: stays at 1.0, so tier differences remain readable at simulator camera distance.
- *Progression fantasy*: big, over-sized equipment is the point of the genre; Divine and Crystal were not shrunk.

Limits / NOT TESTED: layered clothing and catalogue accessories (no verified assets were used; the owner's avatar has 2 accessory parts, but accessory collision is a box, so its numbers - 15 to 103 "hits" - are not usable); R6; animation in motion (static poses only); two-handed poses; a phone.
Harness findings worth keeping: (a) rigs from `CreateHumanoidModelFromDescription` now carry `AnimationConstraint` joints - `C0` is read-only, pose through `Transform`; (b) a clone must be `PivotTo`-ed to the hand **before** the hold `Weld` is created - welding a model that still sits at the origin left 51 of 52 parts at the origin with only the handle in the hand (BUG-025). The future equip code must do the same.

### 9.8 Visual review - no model change; new captures NOT TAKEN
No silhouette or part was changed in this pass (no defect was found that justified one, and no screenshot evidence could be produced). The requested capture set (neutral lighting, close-ups, grey silhouettes, front and side, held view) was **not taken**: the Studio window was minimised during the pass and captures came back empty. The four review-fix captures in `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06_review_fix/` are untouched and remain the latest visual evidence. Crystal, Flame and Neon Energy therefore still await the owner's eye (BUG-015).

### 9.9 How to rebuild (replaces section 7)
1. `python tools/sync/build_bundle.py`; copy `tools/builders/build_dumbbells_v2.luau` into `tools/sync/out/`.
2. `python -m http.server 8123 --bind 127.0.0.1 --directory tools/sync/out`
3. Studio, Edit mode: run `studio_sync.luau` first (it installs `AssetValidationConfig`), then `loadstring(game:GetService("HttpService"):GetAsync("http://127.0.0.1:8123/build_dumbbells_v2.luau", true))()`.
4. Read the first line of the result (9.1).

## 10. HISTORICAL status wording, test results stand - QC hardening, fourth pass (2026-12-06) - answers the review of `f84bf73`

Reviewed state: commit `f84bf73`. This pass itself is commit `e43c32c`, pushed to `origin/feature/reference-study` (current git status: §11.1). Status after this pass: still **PROTOTYPE**, not approved. No model geometry changed. No egg, pet, gameplay system, remote, data field or UI was created or changed. Everything marked TESTED below was executed in Studio in this pass.

### 10.1 snapshot() - canonical, compared in full - TESTED
The rolling hash is gone. `snapshot(root)` now writes one text line per instance (root included): path from the root, class, the properties listed for its class, attributes, tags. Lines are sorted; two snapshots are compared as whole strings. The short label in reports (`31 entries/8336 chars/f75179f4`) is for reading only and decides nothing.

| Class (IsA) | Properties in the snapshot |
|---|---|
| every instance | path (hierarchy), Name, ClassName, attributes (sorted), CollectionService tags (sorted) |
| BasePart | CFrame (position and rotation), Size, Color, Material, Transparency, Reflectance, Anchored, CanCollide, CanTouch, CanQuery, Massless |
| Part / MeshPart | Shape / MeshId, TextureID |
| Attachment | CFrame |
| JointInstance (Weld, Motor6D, ...) | Part0, Part1, C0, C1, Enabled |
| WeldConstraint, NoCollisionConstraint | Part0, Part1, Enabled |
| Constraint (RigidConstraint, Rope, Hinge, ...) | Attachment0, Attachment1, Enabled |
| Model | PrimaryPart |
| Light / PointLight / SpotLight | Brightness, Color, Enabled, Shadows / Range / Range, Angle |
| ParticleEmitter | Rate, Enabled, Texture |
| ValueBase, Decal, SpecialMesh, SurfaceGui, TextLabel | Value / Texture, Transparency / MeshId, TextureId, Scale / Face, Enabled / Text |

Instance references are written as paths inside the root, or `EXTERNAL:<full name>` when they point outside. A listed property that cannot be read is written as `!unreadable`, not skipped.
**Limitations (documented, not hidden):** properties not in the table are not compared (for example SurfaceGui layout, Script source, the geometry behind a MeshId, SurfaceAppearance maps, class-specific Constraint settings such as limits); numbers are compared to 4 decimals; Position is covered through CFrame.

Self-test (`shared.LP_BUILDER_TEST = "snapshot_selftest"`; works on off-tree clones of `Dumbbells_v1` and `Workspace.Showcase` plus a synthetic fixture with Attachment, Weld, WeldConstraint, Motor6D and RigidConstraint; builds nothing): `SELFTEST PASSED - snapshot: 78/78 cases`.
- Identical: same instance twice; a fresh clone (3 sources).
- Detected on all three sources: Color, Material, Transparency +0.01, Reflectance +0.01, CFrame moved 0.001 stud, CFrame rotated 0.1 degree, Size, Anchored, CanCollide, CanTouch, CanQuery, Massless, attribute added, tag added, instance added, instance deleted, instance renamed, instance reparented, WeldConstraint added, Motor6D added, RigidConstraint added.
- Detected on the fixture (v1 and the old showcase contain no such instances, so those 16 cases print SKIP there): Attachment moved, WeldConstraint disabled, Weld C0 changed, Weld Part1 retargeted, Motor6D C1 changed, RigidConstraint disabled, Model.PrimaryPart cleared, attribute value changed.
- The originals were compared before and after the self-test: unchanged. Run time 0.2 s.

### 10.2 Joint validation - explicit allowlist - TESTED
`Families.Dumbbell.AllowedJointClasses = { "Weld", "WeldConstraint" }` (exact class, no subclasses).
- Every descendant that is a `JointInstance`, a `Constraint`, a `WeldConstraint` or a `NoCollisionConstraint` is examined.
- Not on the allowlist -> FAIL `unsupported joint/constraint class(es): ...`, and it never counts as a connection in the weld graph.
- On the allowlist: both parts must exist, be BaseParts, differ, and be inside the model (else `joint(s) with a missing or outside part`); `Enabled` must be true (else `disabled joint(s)`).
- Every BasePart must be reached from `Handle` through allowed, enabled, in-model joints.
- Motor6D and RigidConstraint are rigid but unused in a dumbbell; they stay off the list until an asset needs them. Physical constraints (rope, hinge, spring, ...) can never pass.

`defects` mode now also injects 2 Motor6D, 1 RigidConstraint, 1 RopeConstraint, 1 HingeConstraint, a part joined to nothing, and a part joined only by a Motor6D:
```
FAIL  3 PowerCore   parts= 63 graph=59/63 joints(bad/off)=1/1 grip=false sleeve=1 ... emit=2(10/s,off 1) lights=3(bad 1) ... hold=9.00/-1.00
       - Grip is not at the handle centre
       - 4 part(s) not connected to the handle through enabled welds
       - 1 joint(s) with a missing or outside part
       - 1 disabled joint(s)
       - unsupported joint/constraint class(es): HingeConstraint x1, Motor6D x2, RigidConstraint x1, RopeConstraint x1 (allowed: Weld, WeldConstraint)
       - 1 emitter(s) disabled or with rate 0
       - 3 lights over 2
       - 1 light(s) of the wrong class, with shadows, or over range/brightness limits
       - 1 part(s) inside the grip zone
       - HoldScale 9 not a number in 0.5-1.5
       - HoldOffset wide not a number within +-0.5
```
The 4 unreachable parts are: the part whose weld was disabled, the impostor sleeve, the orphan, and the Motor6D-only part. Normal run afterwards: PASS x10, `graph=n/n`, `joints(bad/off)=0/0`.

### 10.3 Builder failure paths - TESTED (each row executed in Studio, Edit mode)
Rollback now runs every step even if an earlier one fails, never destroys a previous container, and prints the exact manual recovery when it cannot verify the restore. Backup names: a suffix whose name already exists is never reused; another suffix is drawn (8 attempts, then `SWAP FAILED - no free backup name`, nothing changed - that last branch was Code reviewed only in this pass and is **TESTED in §11.2**).

| Test mode | First line | Old `Dumbbells_v2` instance survived | Old `Showcase_v2` instance survived | Canonical names restored | Backup objects left | Manual recovery |
|---|---|---|---|---|---|---|
| `swap_error_after_folder` | `SWAP FAILED / ROLLED BACK` (stage `install Dumbbells_v2`) | yes, 10 models | yes | yes (same instances) | none | no |
| `swap_error_after_showcase` | `SWAP FAILED / ROLLED BACK` (stage `install Showcase_v2`) | yes | yes | yes | none | no |
| `verify_fail` (a model removed from the installed folder; real assertion `new folder holds 9 models, want 10`) | `SWAP FAILED / ROLLED BACK` (stage `verify`) | yes | yes | yes | none | no |
| `rollback_fail` (swap error, then both name restores forced to fail) | `SWAP FAILED / ROLLED BACK (INCOMPLETE - manual check needed)` | yes, as `Dumbbells_v2__backup_69be7c59`, 10 models | yes, as `Showcase_v2__backup_69be7c59`, 3854 descendants | **no** | the two previous containers under their backup names | **yes** - the report printed `rename ...Dumbbells_v2__backup_69be7c59 to Dumbbells_v2` and `rename Workspace.Showcase_v2__backup_69be7c59 to Showcase_v2`; done by hand in the test, after which both canonical names pointed at the old instances and no backup was left |
| `backup_collision` (a container `Dumbbells_v2__backup_QCTEST00` created first; first suffix forced to `QCTEST00`) | `APPLIED` + `backup name collision ... existing container left alone, another suffix chosen` + stale-backup WARNING | replaced after verification (normal apply) | replaced after verification | n/a - new containers are canonical | only the pre-existing dummy, untouched (removed by the test that created it) | no |

`Dumbbells_v1` 10 models and `Workspace.Showcase` 112 descendants after all runs; full-snapshot comparison PASS in every run that reached it. The rows of section 9.1 (config missing, validation, defects, build error) still hold; `defects` was re-run in this pass.

### 10.4 DisplayAnimator stress test - MEASURED (script cost), with conditions
Method: Play, 1 player, client side. Simulated "pet" models created in Workspace on the client: 12 parts each, anchored root tagged `LPDisplay`, 2 parts tagged `LPPulse`, 1 hub with `SpinWeld` tagged `LPSpin` carrying 2 parts - 4 registry entries and about 3 updates per Heartbeat per model. Placed 40-60 studs from the camera. Each row: wait 6.5 s (one rescan), then the mean of 6 one-second samples of the animator's own stats. Rendering was throttled (300 ms per frame, Studio minimised); Heartbeat ran at about 13 /s, so nearly every Heartbeat also ran the 20 Hz pulse pass - a worst case per Heartbeat. **Frame rate: NOT MEASURED.** New stat for this test: `RescanMsLast` / `RescanMsMax`.

| Simulated models | Registered (expected) | Active d/s/p | Updates per Heartbeat | Avg ms per Heartbeat | Max ms | Cull pass ms | Pulse pass ms | Rescan ms (last) |
|---|---|---|---|---|---|---|---|---|
| 0 | 10 (the 10 showcase shells) | 0/0/0 | 0 | 0.003 | 0.16 | 0.03 | 0.000 | 0.14 |
| 10 | 50 (50) | 10/10/20 | 25 | 0.38 | 1.2 | 0.08 | 0.04 | 0.13 |
| 50 | 210 (210) | 50/50/100 | 129 | 2.09 | 5.6 | 0.32 | 0.18 | 0.52 |
| 100 | 410 (410) | 100/100/200 | 252 | 5.02 | 14.0 | 0.88 | 0.51 | 0.75 |
| 250 | 1010 (1010) | 250/250/500 | 744 | 16.9 | 27.8 | 2.88 | 2.05 | 0.83 (max seen 4.89) |
| 250, created 600 studs away (beyond the 220-stud cull) | 1010 | 0/0/0 | 0 | 0.27 | 4.75 | 2.17 | 0.001 | 3.23 |
| after removal | 10 | 0/0/0 | 0 | 0.012 | 0.29 | 0.08 | 0.001 | 0.14 |
| after 3 more create-250 / destroy cycles | 10 | 0/0/0 | 0 | 0.009 | 0.24 | 0.05 | 0.001 | 0.16 |

- Duplicate registration: none - Registered equalled baseline + 4 x models at every scale. Entries left after removal: none (back to the baseline 10 each time). `RunningCopies` 1 throughout.
- Memory trend: `Stats:GetMemoryUsageMbForTag` LuaHeap 855.0 -> 851.2 -> 845.8 -> 846.5 -> 847.0 -> 843.4 (after removal) -> 830.8 (after churn) MB; Instances 113.8 -> 114.1 -> 114.3 -> 115.3 MB. No growth attributable to the registry; the tag covers the whole Studio client, so this is a coarse reading, not a leak proof.
- Cost is close to linear: about 0.04-0.07 ms per simulated model per Heartbeat, dominated by the root CFrame write and the spin-weld write (each moves an assembly).
- Rescan: 0.13 ms at 50 entries, about 0.5-0.8 ms at 210-410, up to 4.9 ms at 1010, once per 5 s. **Kept**: inside the proposed budget below it stays under 1 ms once per 5 s and it never produced a wrong registry state. It should be reconsidered (or made incremental) before more than about 100 animated models are ever active on one client.
- A first "beyond cull" attempt moved existing models with `PivotTo`; the animator wrote their rest pose back, so they never left. That attempt was discarded and replaced by the "created 600 studs away" row. It shows a real property of `LPDisplay`: it owns the root CFrame of an anchored display model and is **not suitable as-is for a pet that moves** (BUG-030).
- Not tested: server-replicated models at these counts (earlier stream test used the 10 showcase models), a phone, an unthrottled client.

**Library size is not the active count.** 100 pet species in the asset library says nothing about how many pets are animated at once. Proposed active budget (proposal, recorded in `AssetValidationConfig.ActiveBudgets`, enforced by nothing yet): per player 3 following + 5 farm display = 8 active pets; per server 5 players x 8 = 40; per client a target of 25 tag-animated models inside the cull distance and a ceiling of 50. Reason: 50 simulated models cost 2.1 ms per Heartbeat in the worst-case condition above, 100 cost 5.0 ms. Whether 2 ms is acceptable on a phone is unknown until frame rate is measured.

### 10.5 Egg / Pet proposal budgets (config only)
Revised to the reviewer's starting targets. Status stays `PROPOSAL`; no egg or pet exists; nothing was measured on an asset; no builder reads these blocks.

| Per-asset limit | Egg | Pet |
|---|---|---|
| Parts: target / maximum | 1-15 / 30 | 1-20 / 30 |
| Emitters, maximum | 2 | 1 |
| Particle rate for the whole asset: target / maximum | 10 / 20 per second | 4 / 8 per second |
| Lights | 0-1 | 0-1 |
| Allowed joints | Weld, WeldConstraint | Weld, WeldConstraint (to be revisited if pets get a skeleton) |

Kept apart from the per-asset limits, in `ActiveBudgets` (also `PROPOSAL`): per-player active pets 8 (3 following + 5 farm display); per-server active pets 40; per-client animated models target 25 / max 50; total VFX per player 104 particles per second (one held item 40 + 8 pets x 8) and 4 lights, per server 520 and 20. The VFX totals are arithmetic from the per-asset maxima, not measurements.

### 10.6 Still open after this pass
Frame rate **NOT MEASURED** (BUG-017) and the new capture set **NOT DONE** (BUG-028): the Studio window was minimised for the whole pass. Mobile, layered clothing and catalogue accessories **NOT TESTED**. Owner approval: none - status PROTOTYPE (HISTORICAL, fourth pass; approved later, D-022).

## 11. Status sync and backup-name exhaustion test, fifth pass (2026-12-06) - answers the review of `e43c32c`; committed as `38e798f`, pushed

### 11.1 Current status (kept current; last corrected in the post-D-022 documentation cleanup)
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


### 11.2 BUG-031 "no free backup name after 8 attempts" - TESTED (Studio, Edit mode)
Feasibility: the branch runs before any rename, inside a build that only creates temporary containers, so it can be reached safely if all eight candidates collide. Random suffixes cannot be made to collide, so one hook line was added inside the existing loop; the collision check, the 8-attempt limit and the exit path are the normal code:
```lua
if TEST == "backup_exhaustion" then candidate = "QCEXH0" .. attempt end
```
Harness (command bar, not in git): refuses to run if any `QCEXH` name exists; creates eight dummy folders, each with an attribute and a `Marker` child - `Dumbbells_v2__backup_QCEXH01/03/05/07` in `ReplicatedStorage.Assets.Equipment`, `Showcase_v2__backup_QCEXH02/04/06/08` in `Workspace` (both sides of the check); records instance debug ids; runs the builder with the hook; checks; destroys only its own eight dummies.

Builder output (17 lines; first two, then every line that mentions backup / previous / untouched):
```
RESULT: SWAP FAILED - no free backup name after 8 attempts | nothing was swapped, previous version untouched
TEST MODE: backup_exhaustion
PASS untouched (full canonical snapshot compared): Dumbbells_v1 31 entries/8336 chars/f75179f4 -> 31 entries/8336 chars/f75179f4 | Workspace.Showcase 113 entries/26906 chars/00c26628 -> 113 entries/26906 chars/00c26628
WARNING stale backup container(s) found and left alone - inspect and remove by hand: (the eight QCEXH dummies, listed by full name)
backup name collision with existing container(s) for suffix QCEXH01, QCEXH02, QCEXH03, QCEXH04, QCEXH05, QCEXH06, QCEXH07, QCEXH08 - existing container left alone, another suffix chosen
previous Dumbbells_v2 in place: true | previous Showcase_v2 in place: true
```
Harness checks:
```
PASS result line is SWAP FAILED / no free backup name after 8 attempts
PASS collision line lists all eight forced suffixes
PASS Equipment.Dumbbells_v2 is the same instance, same name, same descendants | 0_4970002|Dumbbells_v2|1914|17226
PASS Workspace.Showcase_v2 is the same instance, same name, same descendants | 0_4971917|Showcase_v2|3854|34686
PASS Dumbbells_v1 and Workspace.Showcase identical (instance + descendant ids)
PASS Equipment children identical (names + ids): no temp or backup container left | 6 children
PASS Workspace children identical (names + ids): no temp or backup container left | 11 children
PASS descendant totals unchanged: ReplicatedStorage / Workspace / ServerStorage | 1971/4714/0 -> 1971/4714/0
PASS all eight pre-existing collision objects untouched (parent, name, id, attribute, child)
PASS harness dummies removed, no QCEXH name left
PASS after cleanup Dumbbells_v2 / Showcase_v2 still the original instances
OVERALL: PASS
```
(Child counts include the four dummies present on each side at that moment.)

Limits: the old v2 containers were compared by instance identity, name, descendant ids and counts - not by a property-level snapshot (the builder leaves before the swap section, the only code that touches them). The collisions are forced by the hook. Cosmetic wording, not changed: on exhaustion the collision line still says "another suffix chosen". Run once.

### 11.3 Unchanged in this pass
HISTORICAL - outstanding as of the fifth pass (before D-022; superseded by the canonical status list): BUG-017 frame rate **NOT MEASURED**; BUG-028 capture set **NOT DONE**; mobile **NOT TESTED**; layered clothing / accessories **NOT TESTED**; D-018 **OPEN** (owner approval); D-021 **OPEN PROPOSAL**, not implemented or enforced; BUG-015 / BUG-016 owner review / decision pending; D-015 (Studio-to-Git workflow) **OPEN**. All Studio tests in this repository were run by Claude Code; the reviewer (ChatGPT) has not run Studio. Dumbbells V2 stayed PROTOTYPE in that pass (HISTORICAL). No geometry, VFX or `HoldScale` change; `Dumbbells_v1` untouched; place not saved or published.

## 12. Owner look, capture set, frame-rate probes and approval (2026-12-06; committed as `4d3ae7f`, pushed)
No code, builder, stored model, `HoldScale` or `HoldOffset` change. Everything here happened inside one Play session started by the owner; the temporary held copy and the watcher disappear when Play stops. Place not saved or published.

### 12.1 Owner visual review
Owner visual review (2026-12-06, in a Play session): Claude Code moved the owner's character to `Workspace.Showcase_v2` and attached a temporary copy of tier 1 to the right hand. The owner then wrote, verbatim: "เค ยืนยันทำต่อได้เลย ผมโอเคละ" ("OK, confirmed, carry on, I'm fine with it"). Recorded as: **owner looked and is satisfied enough to continue QC**. It is NOT recorded as the formal status APPROVED - the owner did not name tiers, BUG-015, BUG-016 or D-018; Claude Code asked for an explicit decision. Status stayed **PROTOTYPE** at that moment. **Asked explicitly "confirm changing Dumbbells V2, all 10 tiers, to APPROVED?", the owner then answered, verbatim: "APPROVED ทั้ง 10" ("APPROVED, all ten"). Status is now APPROVED for visual design (D-022).**

### 12.2 Capture set (BUG-028) - PARTLY DONE
Capture set: 16 JPG files in `REFERENCE_SCREENSHOTS/dumbbells_v2/2026-12-06_qc_capture_set/` taken with the Studio capture tool during that Play session (window visible): overview, silhouette board, angled row, one close-up per tier (tier 4 twice: front and end-on), held tier 1 (front) and held tier 10 (side) on the owner's avatar. Limits: the place's normal lighting, not a neutral rig; the debug HUD is in frame; display models spin, so each close-up is whatever angle the model had - no systematic front/side pair per tier; no lift pose (none exists). One capture with a neighbouring spinning model across the lens was discarded.

### 12.3 Frame rate (BUG-017) - NOT MEASURED
Frame rate: still **NOT MEASURED**. Probes in the same session: `RenderStepped` gave exactly 20.0 fps (50 ms) with the Studio window visible but not focused, and 3.3 fps (302 ms) for an empty-sky view and for the whole showcase alike once the window was covered - both are Studio background throttles, not rendering cost. A client-side watcher was left running in that Play session: when the window becomes focused and unthrottled it runs three 8-second scenes (A farm, B whole showcase + held Divine, C close view) and writes the result to the `QCFpsResult` attribute of the player. No result existed when this was written.

### 12.4 Temporary hold used for the look (not an equip system)
Server-side, Play only: clone of the stored model, `ScaleTo(HoldScale)`, `PivotTo` the right-hand grip position with the bar along the character's facing direction and `HoldOffset` outward, then a `Weld` hand -> Handle (BUG-025 order). Tier 1: handle 0.14 stud from the hand part. A chat listener (type 1-10 / `drop`) was installed for switching tiers; it was NOT TESTED.

### 12.5 Owner approval - APPROVED, all ten tiers (2026-12-06)
Owner, verbatim: "APPROVED ทั้ง 10". What the approval covers: the look of the ten tiers as built - silhouette, materials, effects, identity - which the owner saw in `Workspace.Showcase_v2` in Play, plus tier 1 held on the owner's avatar at `HoldScale` 1.0 (tier 10 was put in the hand afterwards for captures). What it does not close: frame rate NOT MEASURED (BUG-017); capture set PARTLY DONE (BUG-028); mobile NOT TESTED; layered clothing / accessories NOT TESTED; lift-pose family D-018 OPEN (no training animation exists and none was shown); D-021 OPEN PROPOSAL; D-015 OPEN. Approval does not start Eggs / Pets: they are still NOT STARTED and wait for the owner's instruction. The showcase title in Studio still reads "PROTOTYPE" because it is written by the builder, which was not changed. Recorded as D-022. No model, `HoldScale` or `HoldOffset` value changed with the approval.

## 13. After D-022: next phase (documented only, not started)
Canonical status: §11.1. The watcher described in §12.3 ended with that Play session without a result; BUG-017 stays OPEN.

**Recommended work order for the next phase (recommendation of the reviewer and Claude Code; documented only, NOT started, and it starts only on the owner's instruction):**
1. Eggs asset design and Egg builder.
2. Egg asset validation and Studio QC.
3. Egg opening animation and hatch presentation.
4. D-021 decision (pet performance budget) before any Pet Runtime is implemented.
5. Pet models and Pet Runtime.
6. Pet follow animation and performance budget.
7. Integration and gameplay testing.

The remaining Dumbbells technical QC (BUG-017, BUG-028, mobile, layered clothing / accessories, D-018) can continue alongside Egg asset development. It is **not** treated as completed.
