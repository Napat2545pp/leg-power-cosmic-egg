# WORLD DESIGN

Status: **proposal; nothing built.** Covers all eight worlds and how they connect. The detailed layout of world 1 (the island with the farms) is in `MAP_VISUAL_DIRECTION.md`.

## 1. From the reference (see `REFERENCE_ANALYSIS.md` §3.0b, §3.1)
Verified from stills: a compact, enclosed play field; fenced player pens side by side; stalls, egg stands and boards placed along the edges; interactables marked by glowing pads, floating labels and ground arrows; the pet index lists more than one world ("Egg Town", "Skyline"), so the reference has several areas.
Not verifiable: how its worlds connect, their size, spawn, layout, NPCs.
What we take: small dense areas instead of one huge map; every area readable at a glance; worlds as collectible milestones.

## 2. Structure

- **World 1 is home.** The shared island holds the 5 farms, training zones, shops and the portal rise. Farms exist only here (`ARCHITECTURE.md` §5); this is not changed.
- **Worlds 2–8 are separate compact areas** in the same place, far apart in Workspace, streamed in on arrival (StreamingEnabled is already on). No giant continuous map.
- **Travel:** the first arrival in a world is earned by a jump — the player launches from the Launch Plaza and must have enough Jump Power to reach it; the server validates the stat and moves the character. After that the world's portal on the Portal Rise is lit and works as a teleport both ways.
- **Each world area contains:** arrival pad, 1–2 egg areas, a jump-challenge route to the rarer egg, a return portal, one landmark, ambient props. No farms, no shops (shops stay in world 1 so the hub stays the social centre).
- **Server authority:** unlock state lives in the profile (`UnlockedWorlds`); the client only requests "travel to world N".

## 3. The eight worlds

Unlock requirements and prices are economy data and are **not set yet** (they belong in a future `WorldConfig`/`EconomyConfig`).

| # | World | Mood and palette | Landmark | Lighting / sky | Eggs | Signature jump element |
|---|---|---|---|---|---|---|
| 1 | Greenland | Fresh green, cream stone, farm accents | Giant cosmic egg on the plaza dais | Clear day, soft bloom | Starter | Launch pads on the plaza |
| 2 | Sky Kingdom | White cloud, sky blue, gold trim | Cloud castle gate | Bright, high sun, light haze | Sky, Cloud | Bouncy cloud platforms |
| 3 | Stratosphere | Deep blue to violet, thin air, jet streams | Floating weather station ring | Darker sky, visible curvature glow | Atmosphere | Wind lanes that push the jump |
| 4 | Outer Space | Black, star white, neon cyan | Broken satellite station | Star field, hard light, low ambient | Space | Low-gravity long jumps |
| 5 | Moon and Planets | Moon grey, rust red, ring gold | Ringed planet close in the sky | Earthrise light, long shadows | Moon, Planet | Crater hops, orbiting stepping stones |
| 6 | Nebula Galaxy | Magenta, teal, violet clouds | Nebula heart crystal | Coloured fog, emissive clouds | Nebula, Galaxy | Glowing gas updrafts |
| 7 | Milky Way | Indigo, silver, warm star gold | Spiral-arm bridge | Dense star band overhead | Milky Way | Star-rail slides between platforms |
| 8 | Infinite Universe | Prismatic on black, white light | Infinity-loop gate | Shifting gradient sky | Cosmic, Infinite | Platforms that assemble as the player approaches |

Twelve eggs across eight worlds as listed (the brief's egg names). Pets per egg come from the pet list, not written yet.

## 4. Rules for every world
- Own palette, lighting preset, landmark, platform kit, egg stand design and ambient VFX; no kit is a recolour of another.
- Lighting and Atmosphere are switched **per client** when that player arrives; other players are unaffected.
- A player can always return home with one action.
- Budget per world area: ≤ 2,500 parts/meshes, ≤ 10 emitters in view.

## 5. Unverified / open
- Jump-arc travel between areas in one place vs. separate places with TeleportService — to be proven by a spike; affects data session handling.
- Per-client lighting switch with StreamingEnabled — untested.
- All unlock numbers.

## 6. Waiting on the owner
Approval of the structure in §2 and the table in §3; reference images for any world mood the owner has in mind.
