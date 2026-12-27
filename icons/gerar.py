#!/usr/bin/env python3
"""Gera as camadas SVG e o icon.json (Icon Composer) do Pulso. Rodar: python3 icons/gerar.py"""
import json, pathlib

ROOT = pathlib.Path(__file__).parent

def svg(body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">{body}</svg>\n'

def rect(x, y, w, h, r, fill, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"{extra}/>'

def rgb(hexa):
    return "srgb:" + ",".join(f"{int(hexa[i:i+2], 16) / 255:.5f}" for i in (0, 2, 4)) + ",1.00000"

# Pulso: as duas barras que o app desenha na barra de menu (CPU verde, RAM amarela).
pulso = {
    "trilhos": rect(268, 192, 204, 640, 68, "#3a3f47") + rect(552, 192, 204, 640, 68, "#3a3f47"),
    "niveis": rect(268, 372, 204, 460, 68, "#32d74b") + rect(552, 528, 204, 304, 68, "#ffd60a"),
}

ICONS = {"Pulso": ("1b1e24", pulso)}

for name, (background, layers) in ICONS.items():
    folder = ROOT / f"{name}.icon"
    (folder / "Assets").mkdir(parents=True, exist_ok=True)
    groups = []
    for layer, body in reversed(list(layers.items())):  # no icon.json o primeiro grupo fica na frente
        (folder / "Assets" / f"{layer}.svg").write_text(svg(body))
        groups.append({
            "layers": [{"image-name": f"{layer}.svg", "name": layer, "glass": False}],
            "shadow": {"kind": "neutral", "opacity": 0.35},
            "translucency": {"enabled": False, "value": 0.5},
        })
    manifest = {"fill": {"solid": rgb(background)}, "groups": groups, "supported-platforms": {"squares": ["macOS"]}}
    (folder / "icon.json").write_text(json.dumps(manifest, indent=2) + "\n")
