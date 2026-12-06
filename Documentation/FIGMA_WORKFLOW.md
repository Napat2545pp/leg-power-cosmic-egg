# FIGMA WORKFLOW

## Connection status (checked 2026-12-06)
- Figma MCP connector: **working** (`whoami` succeeded; file creation, variables, components, prototype reactions and screenshots were used earlier in this project).
- Plan: Starter, seat "View". Known limit: **3 pages per file**. Earlier attempt to add a 4th page failed with "The Starter plan only comes with 3 pages".
- File: https://www.figma.com/design/SuQdvosdeBBrRw0V9tQ7E8
  - `01 - Design System` — variables "EJPW Tokens" (34), 6 text styles, components: Icon/Dumbbell, Icon/Coin, Price, CloseButton, BuyButton, Tab, ItemCard.
  - `02 - Main HUD` — empty.
  - `03 - Training Shop` — window component, PC closed/open frames, a scaled mobile frame, open/close prototype.
- That content predates the current brief and the reference study. It is a first draft, not approved design.

## Role of Figma
Design reference and review surface only. The shipped UI is built in Luau from `Theme` tokens; nothing is exported as images except icons that cannot be drawn with UI primitives.

## File structure within the 3-page limit

| Page | Sections (Figma sections replace the pages we cannot have) |
|---|---|
| `01 - Design System` | Tokens · Typography · Icons · Buttons · Cards · Ribbons/Tags · Window shell · Stat rows · Toasts |
| `02 - HUD & Popups` | Main HUD PC · Main HUD Mobile · Training HUD · Reward popups · Notifications · Daily rewards |
| `03 - Windows` | One section per window (Training Shop, Equipment, Egg Shop, Hatch, Pets, Index, Farm, Upgrades, Rebirth, Worlds, NPC shell, Quests, Settings, Robux Shop), each with PC + Mobile frames and an open/close prototype |

If the page limit becomes a problem: a second file "LEG POWER — Windows B", or a plan upgrade (owner decision, costs money — not done without approval).

## Per-window procedure
1. Collect the owner's references for that window in `REFERENCE_STUDY/UI/`; write the analysis rows.
2. Wireframe in grey at 1920×1080: hierarchy and spacing only. Owner check.
3. Apply tokens and components; add every state (Normal, Hover, Pressed, Selected, Disabled, Locked, Owned).
4. Mobile frame designed separately (844×390), not scaled.
5. Prototype: open, close, tab change, one purchase flow.
6. Screenshot to the owner; changes logged in `REFERENCE_ANALYSIS.md` §6.
7. Write the Luau spec block (below) into `UI_DESIGN_PLAN.md`; only then implement.

## Naming
- Variables: `color/<group>/<name>`, `radius/<size>`, `space/<n>`, `stroke/<n>`.
- Components: `Category/Name` with variant properties `State=…`, `Size=…`, `Tier=…`.
- Frames: `<Window> / PC 1920x1080 / <state>`, `<Window> / Mobile 844x390 / <state>`.

## Figma → Luau mapping

| Figma | Roblox |
|---|---|
| Auto layout | `UIListLayout` / `UIGridLayout` + `UIPadding` |
| Corner radius | `UICorner` |
| Stroke | `UIStroke` |
| Linear gradient | `UIGradient` |
| Drop shadow / lip | extra Frame behind, offset |
| Text stroke | `UIStroke` on the label |
| Constraints / scale | `UIScale`, `UIAspectRatioConstraint`, scale-based `UDim2` |
| Variables | `ReplicatedStorage.Modules.UI.Theme` (to be created) |
| Smart-animate transitions | `TweenService` per `UI_ANIMATION_SPEC.md` |

Luau spec block per window: size and anchor, layout tree, tokens used, states, text keys, remotes it reads and the intents it sends.

## Waiting on the owner
- More UI references (announced).
- Approval of the "Cosmic Candy" tokens in `UI_DESIGN_PLAN.md` §2 before the design-system page is rebuilt.
