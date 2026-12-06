# ANIMATION DIRECTION

Status: **proposal.** No animation exists in the project.

## 1. Found in the reference
Stills only. What two frames show: the character holds an oversized barbell overhead while training; floating "+XP" numbers rise near the character; a tap indicator pulses at screen edge; a guide trail of chevrons lies on the ground.
**No motion was observed.** Walk/run/jump feel, NPC idles, hatch sequence, pet motion, purchase effects and window transitions cannot be described from the material. Video from the owner is required before anything here is called "reference-based".

## 2. Our direction (own design)

Principles: snappy anticipation → overshoot → settle; nothing blocks movement input; every loop ≤ 2 s; important moments ≤ 1.2 s and skippable; heavier equipment = slower wind-up, bigger impact.

### Character

| Action | Length | Notes | Blocks control? |
|---|---|---|---|
| Idle | loop 2.0 s | light bounce, look around | no |
| Walk / Run | loop | Roblox default first; custom later | no |
| Train rep (per dumbbell class: light / heavy / cosmic) | 0.45–0.8 s | squat-press; speed scales with stats, clamped | no (upper body + legs in place while in zone) |
| Jump charge | hold | crouch, leg glow grows with charge | no |
| Jump launch | 0.25 s | stretch, dust ring, camera kick by tier | no |
| Air | loop | arms back, trail by tier | no |
| Land | 0.3 s | squash, shockwave scaled by height | no |
| Equip / Unequip | 0.3 s | spin-in from back, pop scale 0→1.1→1 | no |
| Reward cheer | 0.8 s | optional, only when standing | no |

### Equipment
Appears on the character when equipped (grip attachment); idle hover/rotation when on display; per-tier ambient VFX (max 2 emitters).

### NPC
Idle loop unique per NPC (trainer flexes, keeper pets an egg…); turns head to the nearest player within 15 studs; wave + bubble when the shop prompt opens. All client-side.

### Eggs and hatching
Shake ×3 with rising pitch → crack lines → burst with rarity-coloured rays → pet scales in → name/rarity card. 1.2 s Common … 3 s top rarities, any input skips to the result. Auto-hatch uses a 0.4 s short version.

### Pets
Procedural, client-side: bob, breathe, blink, tail/ear sway; follow with spring lag; hop on stops; "play" emote on the farm platform every 6–10 s. No animation assets needed.

### World
Portal: dormant → ignite (0.6 s spiral) → loop. Pads: slow pulse. Reward chests: lid bounce when claimable.

### Feedback layers (every important action gets at least two)
Tween, scale pop, glow, particles, sound, UI number fly-to-counter, camera nudge. Sound has no licensed source yet — see `ARCHITECTURE.md`; nothing is inserted without rights.

### Technical route
- Character animations need `Animation` assets on the R15 rig, uploaded to the owner's account. Candidate routes: Studio MCP `generate_animation` (untested), or KeyframeSequences authored by script and published by the owner. A spike decides (not done).
- Server validates every action; animation and VFX are played on clients from replicated state. No gameplay result depends on an animation finishing.
- Budget: ≤ 20 animated pets fully simulated near the camera; others at reduced rate.

## 3. Waiting on the owner
- 30–60 s videos of the reference: movement, training, hatching, a purchase, opening/closing a window.
- Approval to run the animation-route spike (it may publish assets).
