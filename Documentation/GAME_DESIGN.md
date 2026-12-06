# GAME DESIGN — EGG JUMP: PET WORLD

Version 0.1 (Phase 0 draft). Numbers here are starting points; the tunable values live in config modules.

## 1. Pillars

1. **Visible growth** — every training rep makes the next jump measurably higher.
2. **Collection** — 105 original creatures, each with its own silhouette.
3. **A reason to come back** — the base earns while you are away (capped).
4. **The hatch is the show** — the cinematic scales with rarity.

## 2. Core loop

```
TRAIN ──► POWER ──► JUMP higher/farther ──► reach EGG platforms ──► HATCH
  ▲                                                                   │
  │                                                                   ▼
UPGRADE gear / unlock WORLD ◄── COINS ◄── BASE passive income ◄── place PETS
```

- **Short loop (seconds):** tap to train → stat ticks up → number pops.
- **Mid loop (minutes):** enough JumpPower to reach the next platform tier → new egg → hatch.
- **Long loop (days):** fill the Pet Index, upgrade the base, unlock the next world.

## 3. Player stats

| Stat | Gained from | Used for |
|---|---|---|
| Strength | Dumbbell, barbell | Gates equipment tiers; feeds TotalPower |
| Stamina | Treadmill | Training speed (shorter cooldown), sprint duration |
| JumpPower | Jump training | Jump height and distance |
| TrainingLevel | XP from all training | Unlocks equipment and zones |
| TotalPower | Derived: weighted sum of the three stats | World unlock requirement, leaderboard |

Equipped pets add a multiplier to training gains (sum of equipped pet multipliers).

## 4. Training

Five categories: Dumbbell, Barbell, Treadmill, Jump, Special. Each station in the world is a proximity-activated zone; the player holds/taps to perform reps.

Dumbbell tiers: Basic → Iron → Steel → Gold → Diamond → Cosmic. Each has price, required level, multiplier, and upgrade levels (all in `EquipmentConfig`).

Server rule: one reward per validated rep; rep rate is capped by a per-player cooldown derived from Stamina; the player must own the equipment and be inside the station's range.

## 5. Jumping

- **Normal jump** — standard, height scales with JumpPower (soft-capped curve so late-game values stay controllable).
- **Powered jump** — hold to charge, release for more height; costs stamina.
- **Long jump** — sprint + jump, trades height for distance.
- States: Idle → Takeoff → Airborne → Landing, each with its own animation and VFX.
- Checkpoints on platforms; falling returns the player to the last checkpoint.
- Eggs found on platforms are *collectible eggs* (free, one-time-per-cooldown pickups) distinct from *shop eggs* (bought with coins).

Jump height is applied by the server (it sets the humanoid's jump properties from saved stats); the client only plays presentation.

## 6. Eggs and hatching

Nine egg types, mapped to worlds:

| Egg | World | Currency | Notes |
|---|---|---|---|
| Forest | 1 Green Forest | Coins | Starter |
| Sky | 2 Sky Island | Coins | |
| Volcano | 3 Volcano Land | Coins | |
| Dragon | 3 Volcano Land | Coins (high) | Dragon-themed pool |
| Ocean | 4 Ocean World | Coins | |
| Crystal | 5 Crystal World | Coins | |
| Shadow | 5 Crystal World | Gems | |
| Celestial | 6 Celestial World | Coins | |
| Mythical | 6 Celestial World | Gems | Highest rarities |

Modes: Single, Multi (x3, upgradeable), Auto, Hatch All (hatches collected platform eggs). Odds are shown in the shop exactly as configured. The server rolls, the client only animates the result it is told. Inventory cap blocks a hatch before currency is spent.

Gems are earned in-game only (index milestones, world unlocks, rare platform pickups). **No Robux-purchased randomness is planned.** If that ever changes, Roblox's paid random item policy and regional rules get reviewed first.

## 7. Pets

105 creatures: Common 20, Uncommon 20, Rare 20, Epic 15, Legendary 15, Mythical 10, Secret 5.

Each pet has: ID, name, rarity, model, income/sec, training multiplier, hatch source, animation set, VFX config, index number, description (`PetConfig`).

Initial income anchors (to be tuned by the balance sheet in `EconomyConfig`):

| Rarity | Income/sec | Training mult. |
|---|---|---|
| Common | 5 | x1.0 |
| Uncommon | 15 | x1.2 |
| Rare | 50 | x1.5 |
| Epic | 250 | x2.0 |
| Legendary | 1,000 | x3.0 |
| Mythical | 10,000 | x5.0 |
| Secret | 50,000 | x8.0 |

Uses of a pet: **equip** (follows you, boosts training) or **place** (sits in the base, earns coins). A single pet instance cannot do both at once.

Themes: cute animals, fantasy animals, magical foxes, dragons, phoenixes, elementals, crystal, celestial, mythical beasts, secrets.

## 8. Base

- One plot per player, assigned on join, released on leave.
- Display pedestals = pet slots. Start with 4, upgradeable.
- Income accrues server-side into a pending pool; the player collects by touching the collector or pressing a button.
- Offline earnings: computed on join from last-save timestamp, capped (initial cap 2 hours, upgradeable).

## 9. Worlds

| # | World | Unlock (initial) | Signature |
|---|---|---|---|
| 1 | Green Forest | Free | Beginner gym, easy platforms |
| 2 | Sky Island | TotalPower + coins | Floating islands, wind |
| 3 | Volcano Land | higher | Lava, fire creatures |
| 4 | Ocean World | higher | Underwater, bubbles, caustics |
| 5 | Crystal World | higher | Glowing crystal structures |
| 6 | Celestial World | highest | Floating temples, cosmic sky |

Each world: own palette, lighting preset, eggs, pets, decorations, music slot.

## 10. Currencies

- **Coins** — main soft currency (pets, training rewards).
- **Gems** — scarce soft currency (milestones). Buys Shadow/Mythical eggs and premium upgrades.
- **Event currency** — reserved; no event content in the initial scope.

## 11. Screens

Main HUD, Training, Egg Shop, Hatch, Pet Inventory, Pet Index, Base Management, Upgrade Shop, Settings, World Selection. Mobile-first; see the UI spec produced in Phase 7.

## 12. Out of scope for the first release

Trading, Robux monetisation, events, leaderboards beyond a simple TotalPower board, pet fusion/evolution. These can be added later without schema breaks (the save schema is versioned).
