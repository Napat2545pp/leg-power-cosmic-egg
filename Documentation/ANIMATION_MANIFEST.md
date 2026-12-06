# ANIMATION MANIFEST

Itemised list of every animation the game needs. Principles and feel: `ANIMATION_DIRECTION.md`.
**No animation asset exists yet.** The only motion that exists is the procedural display prototype AN-D01..AN-D03 at the end of this file (PROTOTYPE). Every other row is NOT STARTED. Note after D-022 (2026-12-06): the owner approved the visual design of the ten Dumbbells V2 tiers as seen with this display motion running; AN-D01..AN-D03 remain PROTOTYPE (code-driven, not animation assets). No lift animation exists - D-018 (lift pose) is OPEN. Egg and pet animations: NOT STARTED. Older rows use the earlier status values: none · spike · made · tested.

## Reference evidence
The only character animation evidence is two stills of an overhead barbell hold (`REFERENCE_STUDY/Gameplay/gameplay_02…`, `gameplay_03…`). Walking, running, carrying, interacting, NPC and pet motion in the reference are **not verifiable** from stills. All timings below are our own design.

Type: **Asset** = `Animation` on the R15 rig (must be uploaded to the owner's account; route not yet proven) · **Proc** = procedural on the client (CFrame/Motor6D) · **Tween** = TweenService on instances.

## Character

| ID | Name | Type | Loop | Length | Trigger | Priority | Status |
|---|---|---|---|---|---|---|---|
| AN-C01 | Idle | default Roblox | yes | — | standing | P3 | none (default used) |
| AN-C02 | Walk / Run | default Roblox | yes | — | moving | P3 | none (default used) |
| AN-C03 | Train rep — light (tiers 1–3) | Asset | no | 0.45 s | rep validated | P1 | none |
| AN-C04 | Train rep — heavy (tiers 4–7) | Asset | no | 0.60 s | rep validated | P1 | none |
| AN-C05 | Train rep — cosmic (tiers 8–10) | Asset | no | 0.80 s | rep validated | P2 | none |
| AN-C06 | Hold equipment idle | Asset | yes | 2.0 s | equipped, not training | P2 | none |
| AN-C07 | Jump charge | Asset | hold | — | holding jump on a pad | P1 | none |
| AN-C08 | Jump launch | Asset | no | 0.25 s | release | P1 | none |
| AN-C09 | Air loop | Asset | yes | 1.0 s | airborne after launch | P1 | none |
| AN-C10 | Land | Asset | no | 0.30 s | touchdown | P1 | none |
| AN-C11 | Equip / Unequip | Tween + Proc | no | 0.30 s | equipment change | P2 | none |
| AN-C12 | Reward cheer | Asset | no | 0.80 s | big reward while idle | P3 | none |
| AN-C13 | Interact (shop / NPC) | Asset | no | 0.50 s | prompt used | P3 | none |

## NPC (5)

| ID | Name | Type | Status |
|---|---|---|---|
| AN-N01 | Trainer idle (flex cycle) | Proc/Asset | none |
| AN-N02 | Egg keeper idle (pets an egg) | Proc/Asset | none |
| AN-N03 | Tinkerer idle (hammer taps) | Proc/Asset | none |
| AN-N04 | Shrine spirit idle (float, rings rotate) | Proc | none |
| AN-N05 | Quest giver idle (croak, blink) | Proc/Asset | none |
| AN-N06 | Look at nearest player (shared) | Proc | none |
| AN-N07 | Greet when prompt opens (shared) | Proc | none |

## Pets (system, applies to all 100+)

| ID | Name | Type | Status |
|---|---|---|---|
| AN-P01 | Idle bob + breathe + blink | Proc | none |
| AN-P02 | Follow with spring lag | Proc | none |
| AN-P03 | Hop on stop | Proc | none |
| AN-P04 | Signature part sway (ears, tail, wings, orbit) | Proc | none |
| AN-P05 | Play emote on farm platform | Proc | none |
| AN-P06 | Spawn pop (hatch result, place on farm) | Tween | none |

## Eggs

| ID | Name | Type | Length | Status |
|---|---|---|---|---|
| AN-E01 | Display idle (slow turn, bob) | Proc | loop | none |
| AN-E02 | Shake ×3 | Tween | 0.6–1.2 s | none |
| AN-E03 | Crack and burst | Tween | 0.3 s | none |
| AN-E04 | Short hatch for auto mode | Tween | 0.4 s | none |

## Equipment and world

| ID | Name | Type | Status |
|---|---|---|---|
| AN-W01 | Dumbbell display hover/rotate | Proc | none |
| AN-W02 | Portal dormant → ignite → loop | Tween | none |
| AN-W03 | Launch pad pulse | Tween | none |
| AN-W04 | Chest / gift claimable bounce | Tween | none |
| AN-W05 | Pet platform ring pulse on income tick | Tween | none |
| AN-W06 | Farm gate sign swap on owner change | Tween | none |

## Camera

| ID | Name | Tier | Status |
|---|---|---|---|
| AN-K01 | Launch kick + FOV widen | Starter → Cosmic, scaled | none |
| AN-K02 | Landing nudge | scaled by height | none |
| AN-K03 | Hatch focus (skippable) | by rarity | none |

## UI
UI motion is specified in `UI_ANIMATION_SPEC.md` and is not listed again here.

## Rules
No animation blocks movement input; every loop ≤ 2 s; gameplay results never wait for an animation; anything longer than 1.2 s is skippable.

## Open items
- Route for `Asset` animations (Studio MCP `generate_animation` vs. scripted KeyframeSequences published by the owner) — spike not run.
- Video of the reference to compare feel.

## Added 2026-12-06 - procedural prototypes (not animation assets)

Status vocabulary from `DESIGN_STANDARD.md` section 1. Everything below is code-driven motion in `Game/StarterPlayer/StarterPlayerScripts/Client/DisplayAnimator.client.luau`; no Animation asset exists and none is claimed.

| ID | What | Trigger | Method | Status | Test result (Studio playtest 2026-12-06, 1 player) |
|---|---|---|---|---|---|
| AN-D01 | Display idle: slow spin + float | model tagged `LPDisplay` with anchored PrimaryPart, streamed in | Heartbeat sets root CFrame | PROTOTYPE, TESTED | 10/10 showcase models moving; Galaxy sample dY 0.028 stud, yaw 0.135 rad in 0.25 s |
| AN-D02 | Energy pulse / flicker (neon parts, lights) | instance tagged `LPPulse` | Heartbeat sine on Transparency or Brightness | PROTOTYPE, TESTED | Neon Energy ring segment 0.28 -> 0.41 in 0.35 s; held Divine orb 0.00 -> 0.08 in 0.5 s; 134 tagged instances in Workspace |
| AN-D03 | Rotating sub-assembly (Galaxy rings and moons, Divine halos) | hub part tagged `LPSpin` holding `SpinWeld` | Heartbeat rotates Weld.C0 about hub Y | PROTOTYPE, TESTED | Moon moved 0.704 stud relative to the handle in 0.4 s; halo weld changing while held by a character; 8 hubs |
| AN-C (all character animations: hold, lift, train, jump) | - | to be defined per `ANIMATION_DIRECTION.md` | - | NOT STARTED | - |

Triggers needed later for the real training animation: equip (dumbbell welded to hand), train input accepted by the server, rep peak (VFX burst), unequip.
### Review fix 2026-12-06 (second pass)
- IDs renamed AN-P01..03 -> **AN-D01..03** (D = display/equipment). AN-P is reserved for pets, as listed above.
- `DisplayAnimator` rewritten: one Heartbeat connection; nothing is waited for (`WaitForChild` removed for both `LPDisplay` and `LPSpin`); entries are resolved lazily in a cull pass every 0.5 s and re-resolved when their part is gone; only entries in Workspace and within 220 studs of the camera are updated; pulses update at 20 Hz, spin and float every frame; `LPPulse` gained `Sharp` and `Invert` (travelling light on Neon Energy).
- Retest (Studio playtest, 1 player, ten R15 rigs each holding one tier + the ten showcase models):

| ID | Result |
|---|---|
| AN-D01 | PROTOTYPE, TESTED: showcase 10/10 moving |
| AN-D02 | PROTOTYPE, TESTED while held: Power Core 4/4, Neon Energy 66/66, Crystal 12/12, Flame 45/46 in a 0.4 s sample (one part at a sine peak), Frost 2/2, Toxic Core 6/6, Divine 4/4 |
| AN-D03 | PROTOTYPE, TESTED while held: Galaxy 6/6 spin welds, Divine 2/2 |

- NOT TESTED at the time of this pass: an explicit stream-out / stream-in cycle (since tested - see the QC gate section below); mobile; any real Animation asset.

### Final QC gate 2026-12-06 (third pass)
IDs unchanged: AN-D01..AN-D03 (display/equipment); AN-P01..06 stay reserved for pets.
- `DisplayAnimator` registry now holds only instances inside Workspace; a 5 s rescan is the safety net; still one Heartbeat connection (`RunningCopies` = 1 throughout).
- Stream-out / stream-in **TESTED**, 4 cycles (table in `DUMBBELLS_V2.md` 9.5):

| ID | After each stream-in | While streamed out |
|---|---|---|
| AN-D01 | 10/10 display models moving | 0 active, 10 Model shells registered |
| AN-D02 | 140/140 pulses active (138-140 changing per 1.5 s sample) | 0 registered |
| AN-D03 | 8/8 spin welds turning | 0 registered |

- While held by ten rigs (performance scenario C): 140/140 held pulses changing, 8/8 held spin welds turning.
- AN-C (character hold / lift / train): still NOT STARTED. Input for it from static pose tests: curl-type poses clip at scale 1.0; extended-arm lifts (front raise with abduction, side raise, overhead press) do not (BUG-027). No animation asset was made.
- NOT TESTED: mobile; frame rate (BUG-017).