"""Exporta los personajes de Benja para las cinemáticas (art/sprites/*_sprite.aseprite, que no se tocan).

Cada personaje sale en tiras de cuadros, con el CLI de Aseprite:
- el cuerpo (body): todas las capas menos las que van aparte. En Matías tampoco las alas (Wings, que nunca se ven:
  decisión de Benja) ni su cara asustada (Scared, que solo se usa en los créditos); León conserva sus alas: crecen en
  su animación Levitate;
- la cara asustada de León (face): solo su capa Scared (oculta en su archivo), para encenderla encima del cuerpo
  cuando la escena lo pide (su Levitate después de los tirones quietos);
- la mochila de Gonzalo (gear): solo su capa backpack, que se pone cuando la recoge al salir de la cabaña.

Una capa que el archivo no tiene se salta, y lo que se había exportado de ella se borra. Las capas se buscan con un
script de Lua, porque --list-layers no nombra las ocultas (la Scared de León lo está: hasta el 10-dic, el script creía
que no existía y León levitaba sin su cara asustada). El cuerpo lleva las capas visibles; una capa aparte se exporta
aunque esté oculta (--all-layers).

Por cada tira escribe un SpriteFrames (.tres) con una animación por tag, con la duración de cada cuadro de Aseprite.
Los tags wD de Gonzalo y Agustín se llaman WD, como en León y Matías (se arregla aquí, sin cambiar sus archivos).
Levitate y disappear se ven una sola vez y se quedan en su último cuadro (las alas abiertas; lo último que queda de
León al desaparecer), y LevitateStart es el primer cuadro de Levitate, quieto: la primera parte de la levitación de
León (decisión de Benja, 9-dic).

Además exporta:
- las cabezas que hablan (art/sprites/*_talk_sprite.aseprite), para el cuadro del diálogo: su tag talk_neutral y un
  tag Idle con la boca cerrada (su primer cuadro);
- la cabeza de Matías en su Levitate (matias_head), recortada en el mentón y con su cara asustada (los ojos que
  sangran), para los créditos. La cara asustada sale de su capa Scared; si el archivo de Benja ya no la tiene (así está
  desde el 9-dic), de la copia de esa capa en characters/source/matias_scared_levitate.png: los 16 cuadros de su
  Levitate, sacados de matias_sprite.aseprite tal como estaba en el commit 6144ddd (la cabeza calza píxel a píxel).

Y los brujos (art/sprites/sorcerer_sprite.aseprite, de Benja, 10-dic): su capa neutral sola y con cada accesorio (hat,
skull, horns o mask, uno a la vez), cada combinación en su tira (sorcerer_<variante>), con sus tags idle y eyes, y sus
ojos rojos aparte (sorcerer_eyes.png: lo que cambia en la capa neutral de idle a eyes), para que brillen sin que la
luz de la escena los apague.

Uso, desde la carpeta del proyecto, cada vez que Benja cambie a uno:
    /usr/bin/python3 tools/cinematics/export_characters.py
y después importar en Godot (~/tools/godot-wsl.sh --headless --path "$PWD" --import, con el editor cerrado).
"""
import json
import subprocess
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art" / "sprites"
OUT = ROOT / "art" / "cinematics" / "characters"
ASEPRITE = "/mnt/c/Program Files (x86)/Steam/steamapps/common/Aseprite/Aseprite.exe"
# Las capas que no van en el cuerpo de cada uno.
BODY_IGNORE = {
    "leon": ["Scared"],
    "matias": ["Wings", "Scared"],
    "gonzalo": ["backpack"],
    "agustin": [],
}
# Las capas que van aparte: la cara asustada de León y la mochila de Gonzalo.
PARTS = {
    "leon": {"face": "Scared"},
    "gonzalo": {"gear": "backpack"},
}
# Las cabezas que hablan.
TALKERS = ["matias", "gonzalo", "agustin"]
TAG_NAMES = {"wD": "WD"}
# Los tags que se ven una vez y se quedan en su último cuadro.
ONCE = ["Levitate", "disappear"]
# Tags hechos de un cuadro de otro tag: (tag, cuadro).
STILLS = {"LevitateStart": ("Levitate", 0)}
# La cabeza de Matías en los créditos: las filas de su cuadro, del pelo al mentón.
# Las filas de la cabeza de Matías en su Levitate (del pelo al mentón, la fila 43) y la fila del contorno que se le
# agrega bajo el mentón: en el sprite, la cara se une a la polera sin contorno.
HEAD_ROWS = (24, 45)
CHIN_ROW = 44
# Los brujos: la capa de la figura, los accesorios (uno por brujo, o ninguno) y los tags de Benja.
SORCERER = "sorcerer"
SORCERER_BASE = "neutral"
SORCERER_ACCESSORIES = ["hat", "skull", "horns", "mask"]
SORCERER_TAGS = ("idle", "eyes")
# La cara asustada de Matías cuando su archivo no tiene la capa Scared (ver arriba).
SCARED_LAYER = "Scared"
SCARED_COPY = OUT / "source" / "matias_scared_levitate.png"
FPS = 10.0


def win(path):
    return subprocess.run(["wslpath", "-w", str(path)], capture_output=True, text=True, check=True).stdout.strip()


def export(source, out_name, args):
    png = OUT / f"{out_name}.png"
    data = OUT / f"{out_name}.json"
    command = [ASEPRITE, "-b"] + args + [win(source), "--sheet-type", "horizontal", "--sheet", win(png),
                                         "--data", win(data), "--format", "json-array", "--list-tags"]
    subprocess.run(command, check=True, capture_output=True)
    info = json.loads(data.read_text(encoding="utf-8"))
    data.unlink()
    return png, info


def write_frames(out_name, png, info, extra=None):
    """El SpriteFrames de una tira: una animación por tag, y `extra` (nombre → lista de índices de cuadro)."""
    frames = info["frames"]
    subresources = []
    for index, frame in enumerate(frames):
        rect = frame["frame"]
        subresources.append(
            f'[sub_resource type="AtlasTexture" id="frame_{index}"]\natlas = ExtResource("1_sheet")\n'
            f'region = Rect2({rect["x"]}, {rect["y"]}, {rect["w"]}, {rect["h"]})\n')
    animations = []

    def animation(name, indices, loop):
        entries = []
        for index in indices:
            duration = frames[index]["duration"] / 1000.0 * FPS
            entries.append('{"duration": %s, "texture": SubResource("frame_%d")}' % (_number(duration), index))
        animations.append('{"frames": [%s], "loop": %s, "name": &"%s", "speed": %s}'
                          % (", ".join(entries), "true" if loop else "false", name, _number(FPS)))

    tags = {}
    for tag in info["meta"]["frameTags"]:
        tag_name = TAG_NAMES.get(tag["name"], tag["name"])
        tags[tag_name] = list(range(tag["from"], tag["to"] + 1))
        animation(tag_name, tags[tag_name], tag_name not in ONCE)
    for still, (tag_name, index) in STILLS.items():
        if tag_name in tags:
            animation(still, [tags[tag_name][index]], False)
    for name, indices in (extra or {}).items():
        animation(name, indices, False)
    lines = [f'[gd_resource type="SpriteFrames" load_steps={len(frames) + 2} format=3]\n',
             f'[ext_resource type="Texture2D" path="res://art/cinematics/characters/{png.name}" id="1_sheet"]\n']
    lines.extend(subresources)
    lines.append("[resource]\nanimations = [" + ", ".join(animations) + "]\n")
    (OUT / f"{out_name}_frames.tres").write_text("\n".join(lines), encoding="utf-8")
    return frames[0]["sourceSize"]["w"], frames[0]["sourceSize"]["h"]


def _number(value):
    return ("%.4f" % value).rstrip("0").rstrip(".") if value != int(value) else "%.1f" % value


def chin_outline(cell, row):
    """Cierra la cara en la fila `row` del recorte: el contorno entre los 2 bordes de la cara de la fila de arriba (sin
    las esquinas, para que quede redondeada) y nada más en esa fila."""
    pixels = cell.load()
    above = [x for x in range(cell.width) if pixels[x, row - 1][3] > 0]
    for x in range(cell.width):
        pixels[x, row] = (0, 0, 0, 0)
    if above:
        for x in range(min(above) + 1, max(above)):
            pixels[x, row] = (0, 0, 0, 255)


def layers(source):
    """Las capas del archivo, también las ocultas (--list-layers solo da las visibles)."""
    script = OUT / "list_layers.lua"
    script.write_text('for _, layer in ipairs(app.activeSprite.layers) do print(layer.name) end\n', encoding="utf-8")
    command = [ASEPRITE, "-b", win(source), "--script", win(script)]
    result = subprocess.run(command, check=True, capture_output=True, text=True)
    script.unlink()
    return [line.strip() for line in result.stdout.splitlines() if line.strip()]


def scared_levitate(source):
    """Los cuadros del Levitate de la cara asustada de Matías, uno al lado del otro: de su capa Scared si la tiene, y
    si no, de la copia guardada."""
    if SCARED_LAYER not in layers(source):
        print("matias: sin capa Scared, se usa", SCARED_COPY.relative_to(ROOT))
        return Image.open(SCARED_COPY).convert("RGBA")
    png, info = export(source, "matias_scared", ["--all-layers", "--layer", SCARED_LAYER])
    tag = next(t for t in info["meta"]["frameTags"] if t["name"] == "Levitate")
    sheet = Image.open(png).convert("RGBA")
    png.unlink()
    width = info["frames"][0]["sourceSize"]["w"]
    height = info["frames"][0]["sourceSize"]["h"]
    indices = list(range(tag["from"], tag["to"] + 1))
    strip = Image.new("RGBA", (width * len(indices), height))
    for slot, index in enumerate(indices):
        rect = info["frames"][index]["frame"]
        strip.paste(sheet.crop((rect["x"], rect["y"], rect["x"] + width, rect["y"] + height)), (slot * width, 0))
    return strip


def head_strip(png, info, scared):
    """La cabeza de Matías en su Levitate, con la cara asustada (`scared`, los cuadros de su Levitate) encima: cada
    cuadro recortado del pelo al mentón, con el contorno bajo el mentón, en una tira aparte (los créditos)."""
    tag = next(t for t in info["meta"]["frameTags"] if t["name"] == "Levitate")
    sheet = Image.open(png).convert("RGBA")
    width = info["frames"][0]["sourceSize"]["w"]
    indices = list(range(tag["from"], tag["to"] + 1))
    top, bottom = HEAD_ROWS
    if scared.width != width * len(indices):
        raise SystemExit("La cara asustada de Matías no tiene los %d cuadros de su Levitate" % len(indices))
    strip = Image.new("RGBA", (width * len(indices), bottom - top))
    for slot, index in enumerate(indices):
        rect = info["frames"][index]["frame"]
        cell = sheet.crop((rect["x"], rect["y"] + top, rect["x"] + width, rect["y"] + bottom))
        cell.alpha_composite(scared.crop((slot * width, top, (slot + 1) * width, bottom)))
        chin_outline(cell, CHIN_ROW - top)
        strip.paste(cell, (slot * width, 0))
    out = OUT / "matias_head.png"
    strip.save(out)
    head_info = {"frames": [], "meta": {"frameTags": [{"name": "Levitate", "from": 0, "to": len(indices) - 1}]}}
    for slot, index in enumerate(indices):
        head_info["frames"].append({
            "frame": {"x": slot * width, "y": 0, "w": width, "h": bottom - top},
            "sourceSize": {"w": width, "h": bottom - top},
            "duration": info["frames"][index]["duration"],
        })
    write_frames("matias_head", out, head_info)


def sorcerers():
    """Una tira por brujo posible (la capa neutral, sola o con un accesorio) y sus ojos aparte."""
    source = SOURCE / f"{SORCERER}_sprite.aseprite"
    present = layers(source)
    for accessory in [None] + SORCERER_ACCESSORIES:
        if accessory is not None and accessory not in present:
            remove_export(f"{SORCERER}_{accessory}")
            print(SORCERER, accessory, "(sin esa capa: no se exporta)")
            continue
        args = ["--all-layers", "--layer", SORCERER_BASE]
        if accessory is not None:
            args += ["--layer", accessory]
        variant = accessory or SORCERER_BASE
        png, info = export(source, f"{SORCERER}_{variant}", args)
        size = write_frames(f"{SORCERER}_{variant}", png, info)
        print(SORCERER, variant, size, [t["name"] for t in info["meta"]["frameTags"]])
    # Los ojos: lo que la capa neutral cambia de idle a eyes.
    png, info = export(source, f"{SORCERER}_base", ["--all-layers", "--layer", SORCERER_BASE])
    sheet = Image.open(png).convert("RGBA")
    png.unlink()
    cells = {}
    for tag in info["meta"]["frameTags"]:
        rect = info["frames"][tag["from"]]["frame"]
        cells[tag["name"]] = sheet.crop((rect["x"], rect["y"], rect["x"] + rect["w"], rect["y"] + rect["h"]))
    idle, eyes = (cells[name] for name in SORCERER_TAGS)
    glow = Image.new("RGBA", eyes.size)
    for y in range(eyes.height):
        for x in range(eyes.width):
            if eyes.getpixel((x, y)) != idle.getpixel((x, y)) and eyes.getpixel((x, y))[3] > 0:
                glow.putpixel((x, y), eyes.getpixel((x, y)))
    glow.save(OUT / f"{SORCERER}_eyes.png")
    print(SORCERER, "eyes", glow.getbbox())


def remove_export(out_name):
    for suffix in (".png", ".png.import", "_frames.tres"):
        path = OUT / f"{out_name}{suffix}"
        if path.exists():
            path.unlink()


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, ignore in BODY_IGNORE.items():
        source = SOURCE / f"{name}_sprite.aseprite"
        present = layers(source)
        args = []
        for layer in ignore:
            if layer in present:
                args += ["--ignore-layer", layer]
        png, info = export(source, f"{name}_body", args)
        size = write_frames(f"{name}_body", png, info)
        print(name, "body", size, [t["name"] for t in info["meta"]["frameTags"]])
        for part, layer in PARTS.get(name, {}).items():
            if layer not in present:
                remove_export(f"{name}_{part}")
                print(name, part, "(sin la capa %s: no se exporta)" % layer)
                continue
            png_part, info_part = export(source, f"{name}_{part}", ["--all-layers", "--layer", layer])
            write_frames(f"{name}_{part}", png_part, info_part)
            print(name, part)
        if name == "matias":
            head_strip(png, info, scared_levitate(source))
            print(name, "head")
    sorcerers()
    for name in TALKERS:
        png, info = export(SOURCE / f"{name}_talk_sprite.aseprite", f"{name}_talk", [])
        size = write_frames(f"{name}_talk", png, info, {"Idle": [0]})
        print(name, "talk", size)
    # Lo que ya no se exporta (Matías y Agustín ya no tienen cara asustada).
    for stale in ("matias_face", "agustin_face"):
        remove_export(stale)


if __name__ == "__main__":
    sys.exit(main())
