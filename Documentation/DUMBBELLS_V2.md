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
