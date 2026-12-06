"""Packs Game/ into tools/sync/out/bundle.json for the Studio-side sync script.

Game/<Service>/<folders...>/<Name>.luau         -> ModuleScript
Game/<Service>/<folders...>/<Name>.server.luau  -> Script
Game/<Service>/<folders...>/<Name>.client.luau  -> LocalScript
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
GAME = ROOT / "Game"
OUT = pathlib.Path(__file__).resolve().parent / "out"

entries = []
for path in sorted(GAME.rglob("*.luau")):
    parts = list(path.relative_to(GAME).parts)
    filename = parts.pop()
    if filename.endswith(".server.luau"):
        class_name, name = "Script", filename[: -len(".server.luau")]
    elif filename.endswith(".client.luau"):
        class_name, name = "LocalScript", filename[: -len(".client.luau")]
    else:
        class_name, name = "ModuleScript", filename[: -len(".luau")]
    entries.append(
        {"path": parts + [name], "className": class_name, "source": path.read_text(encoding="utf-8")}
    )

OUT.mkdir(exist_ok=True)
(OUT / "bundle.json").write_text(json.dumps(entries), encoding="utf-8")
print(f"{len(entries)} scripts -> {OUT / 'bundle.json'}")
