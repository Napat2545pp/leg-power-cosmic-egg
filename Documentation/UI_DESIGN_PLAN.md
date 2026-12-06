# UI DESIGN PLAN

Status: **plan only. UI design is not finished** — the owner has said more UI references are coming, and nothing here is final until they are analysed. Evidence: `REFERENCE_ANALYSIS.md` §3.3.

## 1. Found in the reference
See §3.3 of the analysis. The parts that matter most:
1. One display font with heavy outline; numbers colour-coded by currency.
2. Window = dark body + oversized coloured header + icon breaking the frame + red X.
3. Each window differs in header colour, icon **and** body structure.
4. Button colour encodes meaning (buy / owned / sell / best / neutral).
5. Value ladders use different illustrations and ribbon tags.
6. HUD keeps the centre clear: menus left, stats bottom-left, one big context button bottom-centre.

## 2. Our design system (own identity: "Cosmic Candy")

| Token group | Direction |
|---|---|
| Motif | Star-dot / constellation pattern at 6–8 % opacity on headers and primary buttons (not studs) |
| Shape | Rounded 16–24 px; headers are curved "orbit bands" wider than the body; window emblem sits in a round badge overlapping the header's left end |
| Outline | 3–4 px deep-navy (#12142B) instead of pure black |
| Body | Deep space navy (#1B1F3B → #262B52) with a subtle vertical gradient |
| Type | Display: heavy rounded face with navy stroke (Latin: Fredoka One / Luckiest Guy class; Thai: Kanit ExtraBold or Mitr Bold — must be checked in Roblox's font list). Body: Kanit / Gotham |
| Currency colours | Coins gold #FFC83D, Gems cyan #45D9FF, Leg Power coral #FF6B5E, XP violet #A47BFF, Jump Power lime #8CF25A |
| Buttons | Primary/buy green, Robux buy green with Robux glyph, Equip blue, Equipped/owned grey-violet, Sell/close red, Best/claim gold, Locked dark with padlock. States: Normal, Hover (+4 % scale, brighter), Pressed (−6 % scale, lip collapses), Selected (gold ring), Disabled (40 % saturation, no lip) |
| Rarity | Common grey, Uncommon green, Rare blue, Epic purple, Legendary gold, Mythical red-magenta, Cosmic animated nebula gradient, Secret black with prismatic edge |
| Tags | Ribbons: Value (blue), Great value (orange), Best value (prismatic), New, Limited (with timer) |

The existing Figma tokens ("EJPW Tokens", 34 variables) predate this and will be migrated, not thrown away.

## 3. Windows — each with its own identity

| # | Window | Header colour / emblem | Body structure (what makes it different) | Reference seen? |
|---|---|---|---|---|
| 1 | Main HUD | — | Left menu stack, bottom-left stats, bottom-centre context button, right quick buttons, top-centre next-goal banner | yes |
| 2 | Leg Power display | coral / leg-flex | Stat row + training XP bar with level gem | partly (strength row, XP bar) |
| 3 | Jump Power display | lime / spring boot | Stat row + charge meter while charging | no |
| 4 | Coins / Gems display | gold, cyan | Stat rows with "+/s" and a "+" shortcut to the shop | yes (cash row) |
| 5 | Training Shop | coral / dumbbell | Horizontal tier carousel with large 3D preview and stat compare | partly (trail-shop cards) |
| 6 | Equipment Inventory | steel blue / rack | Grid + equipped slot panel on the left | no |
| 7 | Egg Shop | teal / egg | One hero egg centre, odds list right, 1× / 3× / auto buttons | partly (world egg stands) |
| 8 | Egg Hatch | full screen | Stage with rays, result card, skip hint | no |
| 9 | Pet Inventory | magenta / paw | Grid with filters, multi-select bar, detail drawer | partly (my pets list, backpack) |
| 10 | Pet Index | blue / book | World tabs, silhouette grid, per-world progress and reward | yes |
| 11 | Pet Farm | green / house | Top-down slot map of the player's platforms, income total, collect | no |
| 12 | Upgrade Shop | orange / gear | Vertical upgrade tracks with pip levels | no |
| 13 | Rebirth | prismatic / ring | Single centred altar card: cost, what resets, what is kept, multiplier preview, confirm | no |
| 14 | World Selection | navy / planet | Vertical "ascent" map from ground to space with 8 nodes | no |
| 15 | NPC shop windows | per NPC | Shared shell with NPC portrait bubble and speech line on the left | no |
| 16 | Daily Rewards | gold / calendar | 7-day strip, today enlarged, streak meter | no |
| 17 | Quests | purple / scroll | List with progress bars and claim buttons, daily/weekly tabs | no |
| 18 | Settings | grey-green / gear | Form: sliders, toggles, code entry | yes |
| 19 | Robux Shop | gold-orange / gem bag | Side category rail, featured banner, pack rows with value ribbons | yes (4 tabs) |
| 20 | Notification / Reward popup | by rarity | Toast stack (top) and centred reward card with rays | partly (welcome-back popup) |

Rule: all 20 use the same tokens and components; no two share the same body structure.

## 4. Layout and responsiveness
- Reference canvas 1920×1080; windows ≤ 62 % width, ≤ 78 % height; `UIScale` from viewport height; `UIAspectRatioConstraint` on windows.
- Mobile (landscape ≥ 667×375): HUD buttons ≥ 56 px touch size, stats collapse to icons + numbers, windows go near full-screen with the category rail moved to a top tab strip; safe-area insets respected; nothing under the jump button or thumbstick.
- Hover states exist only on devices with a pointer.

## 5. Implementation rules (Luau)
Built in code from reusable components (`Button`, `Window`, `Card`, `Tab`, `StatRow`, `Ribbon`, `Toast`) driven by a `Theme` module that mirrors the Figma tokens. UI only displays replicated state and sends intents; prices and results always come from the server. Robux purchases only through MarketplaceService prompts.

## 6. Waiting on the owner
- The additional UI references announced by the owner.
- References (or a free hand) for the 11 windows marked "no".
- Font choice confirmation; decision on which Robux products exist (D-013) before the Robux Shop is laid out.

## 7. Proposed order (after approval)
Design system → Main HUD → Training Shop → Egg Shop + Hatch → Pet Inventory + Index → Pet Farm → Upgrade/Rebirth → World Selection → Daily/Quests → Robux Shop → Settings/Popups. One window per step: Figma → owner review → Luau → Studio test on PC and phone emulation.
