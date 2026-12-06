# UI DESIGN SYSTEM

Status: **draft — not final.** The owner will send more UI references; tokens and components will be revised then. No real UI is being built now.
Related: window list and identities in `UI_DESIGN_PLAN.md`; motion in `UI_ANIMATION_SPEC.md`; Figma procedure in `FIGMA_WORKFLOW.md`; evidence in `REFERENCE_ANALYSIS.md` §3.3.

## 1. From the reference (verified from 17 stills)
One display typeface with heavy outline · dark body + oversized coloured header + emblem breaking the frame · button colour encodes meaning · category colour fills cards · value ladders through different illustrations and ribbon tags · world motif repeated faintly in UI · HUD keeps the screen centre free.
Not verifiable: hover/pressed looks, transitions, mobile layout, exact pixel sizes (stills were taken at different scales).

## 2. Principle
**One system, many layouts.** Every window is assembled from the same tokens and components below; what differs per window is the header colour, the emblem and the body layout, chosen by what the window is for.

## 3. Tokens

### Colour
| Token | Value | Use |
|---|---|---|
| `outline` | #12142B | all strokes |
| `surface/0` | #1B1F3B | window body |
| `surface/1` | #262B52 | cards, rows |
| `surface/2` | #343A6B | inputs, tracks |
| `text/primary` | #FFFFFF | titles, numbers |
| `text/secondary` | #C9CCF2 | labels |
| `text/muted` | #8E93C7 | hints |
| `action/buy` | #43D15A → #2BAE4A | buy, confirm |
| `action/equip` | #3FA8FF → #2B7FE0 | equip, open |
| `action/owned` | #7A7FA8 | equipped, owned |
| `action/sell` | #FF5364 → #D83A4B | sell, close, destructive |
| `action/best` | #FFC83D → #F2A41E | claim, equip best |
| `action/locked` | #2A2D4A | locked, with padlock |
| `currency/coins` #FFC83D · `gems` #45D9FF · `legpower` #FF6B5E · `xp` #A47BFF · `jump` #8CF25A | | numbers and icons |
| `rarity/*` | see `ART_DIRECTION.md` §4 | tiles, glows, labels |
| `state/success` #5BE37A · `warning` #FFB02E · `error` #FF5364 | | feedback |

Contrast rule: text on any surface ≥ 4.5:1; never colour alone for state — add icon or label.

### Shape, stroke, space
| Token | Value |
|---|---|
| `radius/s, m, l, xl` | 8, 14, 20, 28 px |
| `stroke/s, m, l` | 2, 3, 4 px (outline colour) |
| `lip` | 5 px darker band under buttons and cards |
| `space/1…8` | 4, 8, 12, 16, 20, 24, 32, 40 px |
| Motif | star-dot pattern, 6–8 % opacity, on headers and primary buttons only |

### Type
| Style | Size at 1080p | Use |
|---|---|---|
| Display/Title | 44 | window titles |
| Display/Number | 36 | HUD numbers, prices |
| Heading | 26 | card names, section pills |
| Button | 24 | button labels |
| Body | 18 | descriptions, stats |
| Caption | 15 | hints, timers |

Display styles carry a 3 px outline stroke. Typeface candidates: a heavy rounded Latin face plus Kanit/Mitr for Thai — **to be confirmed against the fonts Roblox offers**; no font is chosen yet. Every string goes through localisation keys (Thai and English).

## 4. Components

| Component | Variants | States |
|---|---|---|
| Button | Buy, RobuxBuy, Equip, Owned, Sell, Best, Neutral, Locked · sizes S/M/L · optional left icon | Normal, Hover, Pressed, Selected, Disabled |
| IconButton | square (HUD menu), round (quick action) · badge: none / count / "!" | same |
| CloseButton | — | Normal, Hover, Pressed |
| Window shell | header colour, emblem, width S/M/L, optional side rail, optional footer bar | Opening, Open, Closing |
| Section pill | title with rules either side | — |
| Tab | top tab, rail tab | Normal, Hover, Selected, Locked |
| Item card | vertical (shop), horizontal row (list), tile (grid) · rarity frame | Normal, Hover, Selected, Owned, Locked, Disabled |
| Stat row | icon + number + optional "+/s" + optional "+" shortcut | Normal, Gain, Spend |
| Progress bar | XP (with level gem), goal, timer | Normal, Full |
| Ribbon / tag | Value, Great value, Best value, New, Limited (timer), For you | — |
| Price | currency icon + amount; Robux variant | Affordable, Not affordable |
| Slider, Toggle, Text input | — | Normal, Focus, Disabled |
| Toast | info, reward, error | In, Hold, Out |
| Reward card | by rarity tier | see animation spec |
| Tooltip / compare panel | stat before → after | — |
| Context action button | TRAIN, JUMP, HATCH, COLLECT … with key hint | Normal, Pressed, Cooldown, Disabled |

State look (static): Hover brighter +8 %; Pressed lip collapses; Selected gold ring; Disabled 40 % saturation, no lip, label muted; Locked dark with padlock and requirement text.

## 5. Layout by function (same parts, different arrangement)

| Function | Layout pattern | Windows |
|---|---|---|
| Browse and buy tiers | horizontal carousel + big preview + compare | Training Shop |
| Gamble/hatch | single hero object centre, odds list, action row | Egg Shop, Egg Hatch |
| Manage a collection | filterable grid + detail drawer + multi-select bar | Pet Inventory, Equipment |
| Track completion | tabs + silhouette grid + progress and reward | Pet Index |
| Place things in space | top-down slot map | Pet Farm |
| Improve stats | vertical tracks with level pips | Upgrade Shop |
| One big decision | single centred card with consequences listed | Rebirth |
| Travel | vertical ascent map with nodes | World Selection |
| Routine rewards | strip / list with claim buttons | Daily Rewards, Quests |
| Real-money store | side rail + banner + pack rows with ribbons | Robux Shop |
| Preferences | form | Settings |
| Talk to a seller | shared shell + NPC portrait and line | NPC shops |
| Always on screen | edge-anchored groups, centre free | Main HUD, stat displays |
| Transient | stack or centred card | Notifications, reward popups |

## 6. HUD placement (power buttons and in-play display)
- Left centre: menu stack (Shop, Pets, Index …), icon + label + badge.
- Bottom left: stat rows — Coins, Gems, Leg Power, Jump Power (colour-coded, "+/s" where relevant).
- Bottom centre: one context action button that changes with the zone; above it the training XP bar while training, or the jump charge meter while charging.
- Right centre: quick round buttons (Home farm, Auto-train toggle).
- Top centre: next-goal banner (next dumbbell / next world requirement).
- Top right: settings, daily reward.
- Floating: gain numbers near the character, fly-to-counter chips.
- Mobile: nothing inside the thumbstick zone (bottom left) or jump-button zone (bottom right); stat rows move to top left.

## 7. Responsive rules
Reference canvas 1920×1080; `UIScale` from viewport height with min/max clamps; windows keep aspect ratio; ≥ 56 px touch targets; safe-area insets; hover only on pointer devices; mobile windows near full-screen with the side rail turned into a top tab strip. Mobile frames are designed, not scaled.

## 8. Implementation contract (Luau, later)
`Theme` module holds every token above with the same names; components are functions returning instances; windows only read replicated state and send intents; no price or reward value originates on the client; Robux purchases only via MarketplaceService prompts.

## 9. Open / waiting
- More UI references from the owner; references for windows not seen (hatch, farm, upgrade, rebirth, world select, quests, daily).
- Video for hover/press/open/close.
- Typeface confirmation.
- Which Robux products exist (D-013) before the Robux Shop layout is fixed.
- The existing Figma draft uses older token names ("EJPW Tokens") and must be migrated to §3.
