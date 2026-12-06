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

## 3. Reference study — owner screenshots, 2026-12-06

Images: `REFERENCE_STUDY/` (20 files, index in its README) plus 2 images seen in chat only. The owner names the source as the Roblox experience "Steal An Egg" (place 107778070777162). New owner references go into `REFERENCE_STUDY/<category>/`; the older `REFERENCE_SCREENSHOTS/owner_references/` folders stay empty.

### 3.0 Access and evidence limits

- **Claude Code did not enter the experience.** It cannot drive the Roblox client, and another developer's place cannot be opened in Studio (public metadata says copying is not allowed). Everything below is read from the owner's still images.
- Public metadata read on 2026-12-06: name "Steal An Egg", group-owned, max 7 players, genre Simulation/Tycoon. Its public description talks about stealing eggs, a treadmill and Speed. **The screenshots show something else**: tossing eggs, a Strength stat, lifting barbells, pets in a pen. Either the experience changed and its description is stale, or the screenshots are from a different experience. This does not change the visual analysis but the owner should confirm.
- **Not visible in any image, therefore not analysed:** whole-map layout, spawn point, NPCs, character/NPC/pet animation, hatch sequence, VFX in motion, sound, window open/close transitions, hover states, mobile layout. These need video or more captures.

### 3.0b Coverage of the eight requested topics

Evidence is unchanged since the first pass: 20 stored stills + 2 stills seen in chat. "Not verifiable" means no image shows it; nothing is filled in from memory or guesswork.

| # | Topic | Evidence | Status | Where analysed / what is missing |
|---|---|---|---|---|
| 1 | Map layout and areas | 1 wide still of pens, partial views behind UI | **Partial** | §3.1. Missing: overview, spawn, distances between areas, how many plots, paths |
| 2 | 3D models: eggs, pets, NPC, shops, buildings, decoration | Eggs on stands (2), pets in pens (several, partly cropped), 2 stalls, leaderboards, fences, gift pile, 2 barbells | **Partial** | §3.1. **No NPC appears in any image.** No building interiors, no decoration close-ups, no egg-hatch model states |
| 3 | Character animation: walk, run, carry, interact, play | 2 stills of the overhead barbell hold | **Not verifiable** | Only a pose is known. Needs video |
| 4 | VFX on models | Static glow discs under eggs/stalls, sparkles on a gold pet, spikes/aura shapes on barbells, a blood-like splash decal under one player's avatar | **Partial (static only)** | Motion, timing, particle behaviour unknown. Needs video |
| 5 | UI windows, buttons, HUD, shop, inventory | 14 UI stills + 3 gameplay stills | **Good for layout and styling** | §3.3. Missing: egg hatch screen, pet detail, upgrade/rebirth, world select, quests, daily rewards, mobile layout |
| 6 | UI animation: open, close, hover, press | none | **Not verifiable** | Needs video. Our spec in `Documentation/UI_ANIMATION_SPEC.md` is our own proposal |
| 7 | Shops and NPC sellers | 2 world stalls, egg stands with Robux prices, 5 shop-window stills | **Partial** | Stalls are unmanned in the stills; whether NPC sellers exist is unknown |
| 8 | Power buttons and in-play display | Full HUD still, stat rows, context button, XP bar, floating gains, boost card, tap indicator | **Good** | §3.3 rows "HUD" and "Training HUD" |

### 3.1 World and environment (from 6 images)

| Observed | Where |
|---|---|
| Ground is a saturated lime-green checkerboard with a raised-stud brick texture on every surface | all world shots |
| Area is enclosed by brown stud-brick walls with a jagged pixel-grass top edge; behind it a backdrop of blue glass towers | gameplay_01, buildings_01, chat image (egg stands) |
| Player plots are rectangular fenced "pens" side by side, each fence a different colour (light blue, wood); gate with tall posts and a hanging wooden sign showing owner name and income per second | chat image (wide view), gameplay_02 |
| A wooden sign at the pen shows capacity upgrade "15 > 16" and its price | models_01, gameplay_01 |
| Pets stand inside the pen; high-tier pets are very large (several times character height), faceted low-poly, with floating labels: rarity, name, income/s | gameplay_01–03 |
| Purchasable equipment floats above the ground, slowly presented with name and stat above it; a round yellow pad in front carries the price and gain per action; white chevrons on the ground and a dashed arc lead the player to it; a large white arrow points down at it | models_01 |
| Shops are small market stalls: wooden counter, striped awning, glowing cyan pad in front, large floating title | shops_01, chat image |
| Eggs for sale stand on glowing discs with a big floating multicolour name, Robux price, countdown, and pet odds cards with percentages above | chat image (egg stands) |
| A "free gift" is a pile of oversized present boxes on a glowing ring with a "ready to claim" label; a likes-goal board sits on the wall | chat image |
| Leaderboards: three tall boards in wooden frames, coloured header with icon, 10 rows with avatar headshots, gold/silver/bronze medals for the top 3 | buildings_01 |

Takeaways: one strong, consistent surface language (studs + checkerboard); everything interactive announces itself with a glowing pad, floating text and ground arrows; plots are readable at a glance because of fences, gates and signs; pet size is the status display.

### 3.2 Gameplay loop as far as the images show

Lift a barbell for XP and Strength (level bar, "+5 strength", stop button, tap indicator, optional rewarded-ad speed boost) → toss an egg with the big bottom-centre button (keyboard hint "E") → pets go to the pen and earn cash per second → buy better barbells, pen capacity and trails → index rewards per world → trading unlocks at a Strength threshold. Offline earnings are paid on return, with a paid x10 option.

### 3.3 UI system (from 14 UI images + 3 gameplay images)

| Element | Observed |
|---|---|
| Typography | One very heavy rounded display face, white with a thick black outline, used everywhere; numbers get category colours (cash green, strength orange). Text is localised (Thai) with some English left over |
| Window anatomy | Dark charcoal body with thick black outline and rounded corners; a header bar **wider than the body** overlapping its top; a large glossy icon overlapping the header's left edge and breaking the frame; red square X at the right |
| Window identity | Header colour and icon change per window: shop orange/basket, index blue/book, settings green/gear, my-pets magenta/paw, trail shop purple/star, trade tan/arrows. Body structure also differs: list (my pets), grid + detail pane (index), form (settings), banner + card rows (shop), horizontal cards (trail shop) |
| Texture | Same stud pattern as the world, faint, on headers, buttons and cards — world and UI share one motif |
| Buttons | Lime-green gradient with black outline and a darker bottom lip = primary/buy. Grey = owned/disabled/locked. Red = sell/close. Yellow = "equip best". Blue = neutral "open". Robux prices carry the Robux glyph |
| Cards | Category colour fills the card (orange strength, green cash, purple luck); sunburst behind the item; stat pill; price button at the bottom |
| Value ladder | Four tiers shown by **different illustrations** (single item → pile → sack/barrel → truck), plus ribbon tags "value / great value / best value" in blue / orange / rainbow. Not recolours |
| Tags | Tilted red "best value" ribbon, rainbow "new", "for you", red notification badges with counts or "!" |
| Shop navigation | Category icons with labels in a column **outside** the window's right edge; dark pill section headers with rules either side; a green "free ↓" pill at the bottom centre |
| HUD | Left: 3 stacked square buttons (icon + label + badge). Bottom-left: stat rows, icon + number, cash with smaller "+/s". Right: one round pets button. Top centre: next-upgrade offer banner. Bottom centre: one oversized action button with an icon overlapping its left end and a key hint. Top right: small event/settings icons |
| Index | World tabs; tiles tinted by rarity; undiscovered pets are black silhouettes with "???"; per-world progress bar ending in a gift; detail pane; "claim all (15)" bar |
| My pets | Row = portrait tile, optional variant tag (GOLD), name, income/s, two stacked buttons; capacity "15/15" with an inline upgrade button |
| Settings | Code entry + redeem; sliders whose handle shows the number; toggle switches; option pairs with a lock on unowned choices |
| Popups | Title sits above the panel; big amount; the paid option is the largest, rainbow, with a tilted tag; the free option is smaller below |
| Training HUD | XP bar with a gem icon overlapping the left end, level, current/needed, gain per rep at the right; floating "+1.5B XP" numbers; side card for a timed boost |
| Trade | Rows with avatar, title icon, display name and @username, income/s, button greyed until a requirement is met; requirement stated in a banner |

### 3.4 What we take, what we do not

| Principle observed | How we apply it to LEG POWER: COSMIC EGG PET WORLD | We do not copy |
|---|---|---|
| One surface motif shared by world and UI | Our own motif: soft glossy "star-candy" surfaces with a constellation/star-dot pattern | Stud/brick texture, checkerboard ground |
| Header wider than body + icon breaking the frame | Keep the idea of a signature header per window; our headers are curved "orbit" bands with a planet/egg emblem | Their header shapes, icons, colours per window |
| Colour = meaning for buttons | Same rule, our palette (see `Documentation/UI_DESIGN_PLAN.md`) | Their exact greens and gradients |
| Value ladder through different illustrations | Mandatory for every tier list (packs, dumbbells, eggs) | Cash stacks, clover, truck, their item art |
| Interactables announce themselves (pad, floating label, ground arrows) | Launch pads, shop pads and farm gates get a glowing ring, floating label and guide trail | Their pad and arrow models |
| Plots readable at a glance | Fixes BUG-013: raised farm plots with fence, gate and owner sign | Pen layout, fence design |
| Pets as visible status | Display platforms scale pets by rarity within a cap | Their pet designs |
| One oversized context action button | Bottom-centre "TRAIN / JUMP" button changing by zone | "Toss" button art |

### 3.5 Policy flags raised by the reference (not adopted, need an owner decision)

The reference sells luck multipliers and "lucky tosses" for Robux, shows odds, offers rewarded video ads and player trading. For us these stay open under DECISIONS D-013: paid random items and paid luck need a Roblox-policy and regional check; rewarded ads and trading have their own eligibility and safety rules. Nothing of this is planned until checked.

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
