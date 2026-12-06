# REFERENCE ANALYSIS

Working document between the owner, ChatGPT (reviewer) and Claude Code (developer).
ChatGPT: look at the images listed here, fill in §4, and keep to the response format in §5 so the feedback can be turned into tasks without guessing.

Images live in `REFERENCE_SCREENSHOTS/` (see its README for folders, naming and capture limits).

## 1. Context a reviewer needs

- Game: LEG POWER: COSMIC EGG PET WORLD — Roblox simulator, max 5 players, one shared island with 5 personal farms on a ring (radius 140 studs) around a central hub. Each farm: house, pet display platforms, training zone in front (toward the hub).
- Target look: bright, chunky, stylised Roblox simulator; premium quality; every asset original.
- Scale: a Roblox character is about 5 studs tall. Island radius ≈ 268 studs, hub plaza radius ≈ 62, farm pad 64 × 56.
- Constraints on any recommendation: no Toolbox free models, no copied or copyrighted assets, must run on mobile, StreamingEnabled is on. Meshes currently come from Studio's mesh generator or from plain Parts (Blender upload is blocked — see `DECISIONS.md` D-012).
- The current map is a grey-box. It is shown to be criticised, not defended.

## 2. Current map captures — 2026-12-06

Folder: `REFERENCE_SCREENSHOTS/current_map/2026-12-06/` (all 1244×753 PNG, Edit mode)

| File | View | Camera → target (studs) | Shows |
|---|---|---|---|
| `01_top_island.png` | top | (0, 520, 2) → (0, 14, 0) | Whole island: hub in the centre, 5 farm houses (red, blue, green, yellow, purple), pond, rim hills |
| `02_oblique_island.png` | oblique | (260, 170, 260) → (0, 14, 0) | Island silhouette, hills, ocean, farms in relation to the hub |
| `03_oblique_hub.png` | oblique | (−75, 62, −75) → (0, 16, 0) | Hub plaza, lamps, boards, part of the portal row, trees, two farms behind |
| `04_player_farm1_front.png` | player | (66, 21, 34) → (135, 20, 69) | Farm 1 from the hub side at eye level |
| `05_close_farm1.png` | close | (92, 38, 22) → (128, 16, 64) | Farm 1 from above-front |
| `06_player_hub.png` | player | (52, 22, −48) → (0, 22, 0) | Hub from its edge at eye level (back of an info board fills the centre) |

### Developer's own reading of these captures (Claude Code)

Facts visible in the images, not opinions about style:
1. **Farm pads, pet platforms, spawn pads and training mats are not visible** in 04 and 05. Terrain grass covers them; only the house, corner posts and sign stick out. A player cannot see where the farm or the training zone is. (BUG-013)
2. Trees from the old hub layout stand inside or directly in front of farm plots (04, 05) and block the house. (BUG-014)
3. Rim hills come right up behind some farms (02, 05); farms look squeezed against them.
4. Farms are small relative to the island and hard to pick out from above (01); nothing leads the eye or the player from the hub to a farm — no paths.
5. The hub plaza is a flat empty disc (03); the centre has no landmark.
6. From eye level at the plaza edge the first thing seen is the blank back of a board (06).
7. Portals are bunched on one side and share one arch shape (03).
8. All trees are one mesh in one pale green; they read lighter than the grass.
9. Not captured: training zones up close, the dumbbell showcase, night lighting, mobile aspect ratio, Play-mode view with character and HUD.

## 3. Owner references (to be filled by the owner)

Put files in `REFERENCE_SCREENSHOTS/owner_references/{map,ui,assets}/` and add a row each.

| File | Source game / origin | What I like about it | Applies to (map / farm / hub / UI / asset) |
|---|---|---|---|
| _none yet_ | | | |

## 4. Reviewer analysis (ChatGPT fills this in)

For each owner reference:

| File | Composition & layout | Colour & lighting | Shape language | What makes it read as "premium" | What must NOT be copied |
|---|---|---|---|---|---|
| | | | | | |

Gap between our current map and the references:

| Area (island / hub / farm / training zone / paths / foliage / lighting) | Current state (cite capture file) | Target (cite reference file) | Gap |
|---|---|---|---|
| | | | |

## 5. Response format for recommendations

One row per recommendation. Keep each one concrete enough to build and to check in a screenshot.

| ID | Priority (P1–P3) | Area | Recommendation | Evidence (file names) | Measurable acceptance check | Risk / cost note |
|---|---|---|---|---|---|---|
| R-001 | | | | | | |

Guidance:
- Give sizes in studs and colours as RGB or hex where it matters.
- Say which capture angle should be used to verify the change.
- Mark anything that needs a new mesh (those cost more than Part-built pieces today).
- If a recommendation conflicts with a rule in `CLAUDE.md` or a decision in `DECISIONS.md`, say so; Claude Code will not apply it silently and will bring the conflict to the owner.

## 6. Developer response log (Claude Code fills this in)

| Rec. ID | Decision (accept / change / decline) | Reason | Done in (branch / commit) | Verified by (capture file) |
|---|---|---|---|---|
| | | | | |
