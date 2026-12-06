# LEG POWER: COSMIC EGG PET WORLD

An original Roblox simulator: **train → Leg Power → jump higher → reach eggs → hatch pets → place them on your farm → earn → upgrade → unlock worlds → rebirth.**
One shared world per server, up to 5 players, each with a personal farm and a training zone in front of it.

**Status (2026-12-06): Phase 1 foundation only.** A player can join, is given one of five farms by the server, spawns there and has a data profile. No training, jumping, eggs, pets, economy or designed UI exist yet. See [PROGRESS.md](PROGRESS.md).

## Documents

| File | Purpose |
|---|---|
| [CHATGPT_HANDOFF.md](CHATGPT_HANDOFF.md) | Whole project state in one file, for an external reviewer |
| [CURRENT_TASK.md](CURRENT_TASK.md) | What is being worked on now |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Code structure, remotes, data, farm system |
| [DECISIONS.md](DECISIONS.md) | Architectural decisions and open questions |
| [BUG_REPORT.md](BUG_REPORT.md) | Known bugs and untested areas |
| [PROGRESS.md](PROGRESS.md) | Phase status and owner actions |
| [CLAUDE.md](CLAUDE.md) | Working rules for Claude Code |

`TASKS.md`, `Documentation/GAME_DESIGN.md` and `Documentation/SYSTEM_ARCHITECTURE.md` describe an earlier brief and are obsolete.

## Layout

| Path | Content |
|---|---|
| `Game/` | Luau source of truth, mirroring the Roblox DataModel (9 scripts) |
| `tools/sync/` | One-way disk → Studio script sync |
| `Documentation/` | Design and system documents; `_archive/` holds replaced versions |
| `Blender/` | Reserved for Blender generators (empty) |

Models, terrain and lighting exist only inside the Roblox Studio place and are **not** in this repository.

## Running it

1. Open the place in Roblox Studio.
2. `python tools/sync/build_bundle.py`
3. `python -m http.server 8123 --bind 127.0.0.1 --directory tools/sync/out`
4. Run `tools/sync/studio_sync.luau` in Studio (Edit mode), then press Play.

## Ground rules

- All gameplay state is decided on the server; clients send intents only.
- No Toolbox free models, no copied or copyrighted assets.
- A feature is "done" only after it was tested in Studio; otherwise it is marked untested.
- Nothing is published or pushed without the owner's approval.

## Toolchain on the development machine (2026-12-06)

Roblox Studio (via Studio MCP) · Python 3.12.10 · Blender 5.3.0 (not on PATH) · Figma (design reference only) · git 2.56.1 · Rojo CLI **not installed**.
