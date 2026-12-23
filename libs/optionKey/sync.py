"""Update only the Hammerspoon rule in the selected Karabiner profile."""
import json
import os
from pathlib import Path
import sys
import tempfile

RULE = "Hammerspoon: Option shortcuts"
LEGACY = "Hammerspoon: route Option app shortcuts through existing Hyper bindings"
NAMES = {
    "`": "grave_accent_and_tilde", "-": "hyphen", "=": "equal",
    "[": "open_bracket", "]": "close_bracket", "\\": "backslash",
    ";": "semicolon", "'": "quote", ",": "comma", ".": "period", "/": "slash",
    "return": "return_or_enter", "space": "spacebar", "delete": "delete_or_backspace",
    "forwarddelete": "delete_forward", "escape": "escape", "tab": "tab",
    "left": "left_arrow", "right": "right_arrow", "up": "up_arrow", "down": "down_arrow",
    "pageup": "page_up", "pagedown": "page_down", "home": "home", "end": "end",
}
for key in "abcdefghijklmnopqrstuvwxyz0123456789":
    NAMES[key] = key
for number in range(1, 21):
    NAMES[f"f{number}"] = f"f{number}"


def manipulators(routes):
    for key, route in sorted(routes.items()):
        code = NAMES[key]
        for option in ("left_option", "right_option"):
            mods = [option, "left_control"]
            if route == "hyper":
                mods.append("left_command")
            yield {
                "type": "basic",
                "from": {"key_code": code, "modifiers": {"mandatory": [option]}},
                "to": [{"key_code": code, "modifiers": mods}],
            }


def sync(path, routes):
    original = path.read_bytes()
    config = json.loads(original)
    profile, = [p for p in config["profiles"] if p.get("selected")]
    rules = profile.setdefault("complex_modifications", {}).setdefault("rules", [])
    entries = list(manipulators(routes))
    for i, rule in enumerate(rules):
        if rule.get("description") in (RULE, LEGACY):
            if not entries:
                rules.pop(i)
            elif rule.get("manipulators") == entries:
                return
            else:
                rule.update(description=RULE, manipulators=entries)
            break
    else:
        if not entries:
            return
        rules.append({"description": RULE, "manipulators": entries})

    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as out:
        tmp = Path(out.name)
        out.write(json.dumps(config, ensure_ascii=False, indent=4).encode())
    try:
        if path.read_bytes() != original:
            raise RuntimeError("Karabiner configuration changed during sync")
        os.replace(tmp, path)
    finally:
        tmp.unlink(missing_ok=True)


if __name__ == "__main__":
    path = Path.home() / ".config/karabiner/karabiner.json"
    if path.exists():
        sync(path.resolve(), json.loads(sys.argv[1]) or {})
