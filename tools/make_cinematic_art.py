"""El arte nuevo de la cinemática final (docs/46): lo que Benja todavía no dibujó, con calidad de entrega final.

Cada pieza sale como un .aseprite de verdad en art/cinematics/sprites/ (nombre_sprite.aseprite), con sus capas, sus
cuadros y sus tags en inglés, para que Benja lo abra y lo redibuje como sus propios sprites: Godot lo importa con
Aseprite Wizard y la escena lo usa por su nombre, así que basta reemplazar el archivo. Los tiles de los escenarios son
PNG (art/cinematics/tiles/).

Los píxeles se dibujan aquí (tools/cinematics/pixel.py y los módulos art_*.py); el .aseprite lo arma el CLI de
Aseprite con tools/cinematics/build_aseprite.lua. Las poses de los chicos se arman con los píxeles de los sprites de
Benja (art/cinematics/characters/, que exporta tools/cinematics/export_characters.py), sin tocar sus archivos.

Uso, desde la carpeta del proyecto (Pillow y numpy, en /usr/bin/python3):
    /usr/bin/python3 tools/make_cinematic_art.py              # todo
    /usr/bin/python3 tools/make_cinematic_art.py candle piuchen  # solo los que se nombran (sin "_sprite")
    /usr/bin/python3 tools/make_cinematic_art.py --preview    # además, la hoja de contacto a ×3
    /usr/bin/python3 tools/make_cinematic_art.py --sheet      # solo la hoja de contacto (sin tocar los .aseprite)
Después, importar en Godot (~/tools/godot-wsl.sh --headless --path "$PWD" --import, con el editor cerrado).
"""
import json
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / "cinematics"))

from PIL import Image, ImageDraw  # noqa: E402

import art_cabin  # noqa: E402
import art_cave  # noqa: E402
import art_poses  # noqa: E402
import art_creatures  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SPRITES = ROOT / "art" / "cinematics" / "sprites"
TILES = ROOT / "art" / "cinematics" / "tiles"
WORK = Path("/mnt/c/dev/cine_work/assets")
PREVIEW = Path("/mnt/c/dev/capturas/cinematicas")
ASEPRITE = "/mnt/c/Program Files (x86)/Steam/steamapps/common/Aseprite/Aseprite.exe"
LUA = ROOT / "tools" / "cinematics" / "build_aseprite.lua"
MODULES = [art_cabin, art_cave, art_poses, art_creatures]


def win(path):
    return subprocess.run(["wslpath", "-w", str(path)], capture_output=True, text=True, check=True).stdout.strip()


def build(asset):
    """Escribe los cuadros sueltos y arma el .aseprite."""
    folder = WORK / asset.name
    if folder.exists():
        shutil.rmtree(folder)
    folder.mkdir(parents=True)
    cels = []
    for (layer, frame), canvas in sorted(asset.cels.items(), key=lambda item: (item[0][1], item[0][0])):
        if canvas.a[:, :, 3].max() == 0:
            continue
        path = folder / f"{layer}_{frame}.png"
        canvas.image().save(path)
        cels.append({"layer": layer, "frame": frame + 1, "image": win(path)})
    spec = {
        "out": win(SPRITES / f"{asset.name}_sprite.aseprite"),
        "width": asset.w,
        "height": asset.h,
        "layers": asset.layers,
        "frames": asset.durations,
        "cels": cels,
        "tags": [{"name": name, "from": start + 1, "to": end + 1, "repeats": asset.repeats.get(name, 0)}
                 for name, start, end in asset.tags],
    }
    spec_path = folder / "spec.json"
    spec_path.write_text(json.dumps(spec), encoding="utf-8")
    subprocess.run([ASEPRITE, "-b", "--script-param", "spec=" + win(spec_path), "--script", win(LUA)],
                   check=True, capture_output=True)


def contact_sheet(assets, path, scale=3):
    """Cada pieza con su nombre, el primer cuadro de cada tag, a ×3, sobre gris."""
    rows = []
    for asset in assets:
        images = []
        for name, start, _end in asset.tags:
            images.append((name, asset.flat(start)))
        rows.append((asset.name + "_sprite", images))
    width = 1900
    pad = 10
    y = pad
    placed = []
    for title, images in rows:
        x = pad
        row_h = 0
        line = []
        for name, image in images:
            w, h = image.width * scale, image.height * scale
            if x + w > width - pad and line:
                placed.append((title, line, y, row_h))
                title = ""
                y += row_h + 34
                x = pad
                row_h = 0
                line = []
            line.append((name, image, x))
            x += w + 14
            row_h = max(row_h, h)
        placed.append((title, line, y, row_h))
        y += row_h + 44
    sheet = Image.new("RGBA", (width, y + pad), (58, 58, 66, 255))
    draw = ImageDraw.Draw(sheet)
    for title, line, top, _row_h in placed:
        if title:
            draw.text((pad, top - 2), title, fill=(255, 220, 120, 255))
        for name, image, x in line:
            big = image.resize((image.width * scale, image.height * scale), Image.NEAREST)
            back = Image.new("RGBA", big.size, (88, 88, 98, 255))
            back.alpha_composite(big)
            sheet.alpha_composite(back, (x, top + 12))
            draw.text((x, top + 14 + big.height), name, fill=(220, 220, 220, 255))
    path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(path)


def main(arguments):
    sheet_only = "--sheet" in arguments
    preview = "--preview" in arguments or sheet_only
    names = [name for name in arguments if not name.startswith("--")]
    SPRITES.mkdir(parents=True, exist_ok=True)
    TILES.mkdir(parents=True, exist_ok=True)
    made = []
    for module in MODULES:
        for make in module.ASSETS:
            asset = make()
            if names and asset.name not in names:
                continue
            if not sheet_only:
                build(asset)
            made.append(asset)
            print("sprite", asset.name, asset.w, "x", asset.h, [tag[0] for tag in asset.tags])
        for name, make in getattr(module, "TILES", {}).items():
            if sheet_only or (names and name not in names):
                continue
            make().save(TILES / f"{name}.png")
            print("tiles ", name)
    if preview and made:
        contact_sheet(made, PREVIEW / "placeholders.png")
        print("hoja de contacto:", PREVIEW / "placeholders.png")


if __name__ == "__main__":
    main(sys.argv[1:])
