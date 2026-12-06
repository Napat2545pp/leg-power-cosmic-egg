# REFERENCE_SCREENSHOTS

Images used to review and direct the look of the game. Analysis and reviewer feedback go in `/REFERENCE_ANALYSIS.md`.

## Folders

| Folder | What goes in | Who adds |
|---|---|---|
| `current_map/<YYYY-MM-DD>/` | Captures of our own map as it is on that date. Never overwritten; a new date gets a new folder. | Claude Code |
| `owner_references/map/` | Example maps the owner likes (world layout, farms, hubs, lighting). | Owner |
| `owner_references/ui/` | Example UI screens. | Owner |
| `owner_references/assets/` | Example models, pets, eggs, equipment, VFX. | Owner |

## File names

`current_map`: `NN_<view>_<subject>.png` — views: `top`, `oblique`, `player` (eye level), `close`.
`owner_references`: `<source>_<subject>_NN.png`, e.g. `stealanegg_farm_01.png`. Add one line per image to the table in `REFERENCE_ANALYSIS.md` §3 saying what you like about it.

## Rules for owner references

- They are **style references only**. Nothing in them is copied: no models, textures, icons, layouts traced 1:1, names or characters.
- Screenshots of other games are other people's work. If this repository is or becomes public, keep them out of git (ask Claude Code to add `REFERENCE_SCREENSHOTS/owner_references/` to `.gitignore`).

## How current-map captures are made

Roblox Studio MCP `screen_capture` with an explicit `camera_position` and `look_at_position`, in Edit mode. The tool returns a JPEG (1244×753 at the current Studio window size); it is converted to PNG and copied here.

Limits found on 2026-12-06:
- The Studio window must be visible on screen with the 3D viewport tab in front. When it was not, captures came back black (GUI drawn, world not).
- One capture per request. Several requests sent together time out.
- Resolution follows the Studio viewport size; there is no size option.
- Edit-mode captures do not show the player character or the in-game HUD. In Play mode the tool captures the game view but cannot place the camera.
- The source is JPEG, so the PNG is not lossless.

Fallback if the tool fails: the owner takes captures in Studio (View → Screen Shot, or Windows `Win+Shift+S`) and drops them into the dated folder.
