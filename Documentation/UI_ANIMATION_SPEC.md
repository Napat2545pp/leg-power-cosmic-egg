# UI ANIMATION SPEC

Status: **our own proposal.** The reference was seen in stills only, so no timing or easing below is taken from it. To be revised when the owner sends video.

All values are for `TweenService`. Scale changes go through a `UIScale` child so layout is not disturbed. Animations never delay input: the action fires on release, the animation plays alongside.

## Buttons

| State / event | Change | Time | Easing |
|---|---|---|---|
| Hover in (pointer devices) | scale 1 → 1.04, brightness +8 %, lip unchanged | 0.10 s | Quad Out |
| Hover out | back to 1 | 0.12 s | Quad Out |
| Press down | scale → 0.94, face moves down 3 px (lip collapses) | 0.06 s | Quad Out |
| Release | 0.94 → 1.06 → 1 | 0.18 s | Back Out |
| Selected | gold ring fades in, slow pulse 1.6 s loop at 6 % | 0.15 s | Sine InOut |
| Disabled tap | horizontal shake ±4 px ×2, short low "thud", no scale | 0.20 s | Sine |
| Buy success | button flashes white 40 % → 0, check-mark pops, 8–12 star particles from the button, price label swaps to "Owned" / "Equip" | 0.35 s | Back Out |
| Buy fail (not enough) | price text turns red and shakes; currency counter in the HUD pulses | 0.25 s | Sine |

## Windows

| Event | Change | Time | Easing |
|---|---|---|---|
| Open | dim background 0 → 45 %; window scale 0.80 → 1.03 → 1, opacity 0 → 1; emblem pops 0.15 s later with a small rotation settle | 0.28 s | Back Out |
| Close | scale 1 → 0.90, opacity → 0, dim → 0 | 0.16 s | Quad In |
| Switch window | old closes (0.12 s) then new opens; never two modal windows at once | — | — |
| Tab change | selected tab lifts 4 px and takes the header colour; content cross-slides 24 px with fade | 0.18 s | Quad Out |
| List items on open | stagger scale-in 0.9 → 1, 25 ms apart, max 12 items animated | 0.15 s each | Back Out |
| Item hover | card lifts 4 px, outline brightens, rarity glow 20 % | 0.10 s | Quad Out |
| Scroll | native; scroll bar fades after 1 s idle | — | — |

## HUD

| Event | Change |
|---|---|
| Currency gain | number rolls up over 0.4 s; icon bumps 1.15 → 1; "+N" chip flies from the source to the counter |
| Currency spend | counter flashes, rolls down 0.3 s |
| Level up | XP bar fills, flashes, resets with a sweep; level gem spins once; toast |
| Notification badge appears | pop 0 → 1.2 → 1, then a 2 s idle wiggle every 6 s |
| Context button change (TRAIN ↔ JUMP …) | old label slides down, new slides in, 0.15 s |

## Reward popups by tier

| Tier | Entrance | VFX | Hold |
|---|---|---|---|
| Common–Uncommon | toast slide-in from top | none | 1.8 s |
| Rare–Epic | centred card pop | rotating rays, 12 sparkles | until tap or 3 s |
| Legendary–Mythical | card pop + screen-edge glow in rarity colour | rays, star burst, slow confetti of stars | until tap |
| Cosmic–Secret | 0.4 s darken, nebula swirl behind the card, card lands with a ring shockwave | nebula, orbiting stars | until tap |

No screen shake above 0.2 s, no full-white flashes, and a Settings toggle "Reduce effects" halves durations and removes particles.

## Limits
- Max 3 simultaneous tweens per element; max 40 UI particles on screen.
- Idle loops only on: selected ring, claimable badge, primary context button (subtle).
- Mobile: hover rows skipped; press and release identical.

## Waiting on the owner
Video of the reference's window opening, a purchase and a reward, to compare feel and adjust timings.
