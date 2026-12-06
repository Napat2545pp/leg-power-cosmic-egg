# CLAUDE.md — working rules for this repository

Project: **LEG POWER: COSMIC EGG PET WORLD** (Roblox simulator). Owner communicates in Thai; reply to the owner in Thai. Documentation is written in English so any reviewer can read it.

Claude Code is the primary developer. ChatGPT is an independent architect and code reviewer who sees only what is in this repository and what the owner pastes.

## Read first
1. `CHATGPT_HANDOFF.md` — full current state in one file.
2. `CURRENT_TASK.md` — what is being worked on now.
3. `ARCHITECTURE.md` — how the code is organised and why.
4. `BUG_REPORT.md`, `DECISIONS.md`, `PROGRESS.md`.

## Where things live
- `Game/` — Luau source of truth. Mirrors the Roblox DataModel: `Game/<Service>/<folders>/<Name>.luau` (ModuleScript), `.server.luau` (Script), `.client.luau` (LocalScript).
- `tools/sync/` — one-way disk → Studio sync (see ARCHITECTURE.md §Sync). `tools/sync/out/` is generated; do not edit or commit it.
- `Documentation/` — design and system docs.
- `Blender/` — reserved for Blender generators; empty today.
- Models, terrain, lighting and GUIs made in Studio exist **only in the Studio place**, not on disk.

## Hard rules
- Server owns all gameplay state. Clients send intents only; never prices, rewards, rarities or stats.
- All persistent data goes through `PlayerDataService`. A profile that failed to load is never saved.
- Purchases only through MarketplaceService with server-side `ProcessReceipt`. Never simulate a purchase.
- No Toolbox free models, no copied or copyrighted assets, no unverified audio.
- No publishing, no production-setting changes, no paid services without the owner's explicit approval.
- Before paid random items (e.g. paid Luck): review Roblox policy and regional rules first.
- Every asset tier must have its own silhouette; recolours do not count.

## Honesty rules
- Status words: **tested** (ran in a Studio playtest, result recorded), **untested** (written, not exercised), **planned**.
- Never mark something done that was not tested. Record the actual test output.
- If a tool or integration failed, say so.

## Git workflow
- `main` = stable, `develop` = integration, `feature/<name>` = one feature each. Merge feature → develop → main.
- Check `git status` before any change. Never overwrite someone else's uncommitted work.
- Never commit secrets, API keys, cookies or private user data.
- **Never push without the owner's permission.**
- Git is at `C:\Program Files\Git\cmd\git.exe`. Current repository state: see `CURRENT_TASK.md`.
- Never type GitHub credentials or tokens; sign-in is the owner's step.

## After every completed task
1. Update `CURRENT_TASK.md`.
2. Update `PROGRESS.md`.
3. Update `CHATGPT_HANDOFF.md` (latest changes, tests, next task).
4. Record architectural decisions in `DECISIONS.md`.
5. Record new or fixed bugs in `BUG_REPORT.md`.
6. In the reply to the owner: changed files, tests with real results, unresolved issues, short handoff summary for ChatGPT.

## Handling reviewer recommendations
Do not implement a recommendation that conflicts with the rules above, with existing tested behaviour, or with another recommendation. Explain the conflict, propose a safe option, and let the owner decide. Record the outcome in `DECISIONS.md`.

## Studio specifics (learned in this project)
- A `require` from the command bar / MCP gets its own module copy. To call live services in a playtest use `ServerStorage.TestBridge:Invoke(serviceName, method, ...)` (Studio only).
- `Players.MaxPlayers` is read-only from scripts; it is a Game Settings value.
- The Studio mesh generator publishes every result as an asset on the owner's account — tell the owner before using it.
