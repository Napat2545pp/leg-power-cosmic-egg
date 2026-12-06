# DUMBBELLS V2 — build plan and record

Created 2026-12-06. Results of the build and tests are in §6 and in `ASSET_MANIFEST.md`.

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

## 7. How to rebuild
1. `python tools/sync/build_bundle.py`; copy `tools/builders/build_dumbbells_v2.luau` into `tools/sync/out/`.
2. `python -m http.server 8123 --bind 127.0.0.1 --directory tools/sync/out`
3. In Studio (Edit mode, HTTP requests allowed) run: `loadstring(game:GetService("HttpService"):GetAsync("http://127.0.0.1:8123/build_dumbbells_v2.luau", true))()`
The script replaces only `Dumbbells_v2` and `Showcase_v2` and stops if `Dumbbells_v1` is missing.

## 8. Review fix, second pass (2026-12-06) - supersedes the numbers in section 6 where they differ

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