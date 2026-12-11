"""Las poses que los sprites de Benja no tienen, armadas con sus propios píxeles (art/cinematics/characters/, que
exporta tools/cinematics/export_characters.py): la cabeza, el torso y los zapatos de sus cuadros, movidos y
completados donde la pose lo pide (las rodillas, las cuerdas, el celular).

Cada personaje tiene un archivo de poses (leon_poses_sprite.aseprite…) de 64×64, con el punto entre los pies (o
donde se apoya) en la columna 32 y la fila 55, como sus sprites: CineCharacter los muestra en el mismo lugar."""
import re
from pathlib import Path

from PIL import Image

from pixel import (Asset, CHAR, CYAN, GREY_DARK, GREY_LIGHT, ICE, NAVY_DARK, OCHRE, OUTLINE, RED, RED_DARK, TAN,
                   WHITE, YELLOW, Canvas, rgb)

ROOT = Path(__file__).resolve().parents[2]
CHARACTERS = ROOT / "art" / "cinematics" / "characters"
SIZE = 64
CENTER = 32
ROPE = [OCHRE, TAN, rgb("#e8c58c")]
# Las filas de un cuadro de Benja: la cabeza, el torso y los zapatos.
HEAD = (22, 41)
TORSO = (41, 51)
SHOES = (51, 55)
# Las manos flotan a los lados, en estas filas.
HANDS = (45, 49)
# La cara asustada de León con la cabeza levantada (TiedUp), en las coordenadas de la pose: salía de su capa Scared,
# que su archivo ya no tiene (9-dic), así que es una copia de la pose tal como estaba.
LEON_TIEDUP_FACE = CHARACTERS / "source" / "leon_tiedup_face.png"
# Desde este cuadro de su animación disappear, lo que ya no tiene un lugar claro en la pose sentada se borra.
DISSOLVE_HALF = 6
PANTS = {
    "leon": rgb("#712929"),
    "matias": rgb("#100f19"),
    "gonzalo": rgb("#100f17"),
    "agustin": rgb("#1b1a21"),
}
SKIN_HAND = {
    "leon": rgb("#efba74"),
    "matias": rgb("#efba74"),
    "gonzalo": rgb("#c58e4d"),
    "agustin": rgb("#efba74"),
}
_cache = {}


def frame(name, index, part="body"):
    """El cuadro `index` del personaje, centrado en un lienzo de 64×64 (sus filas no cambian)."""
    key = (name, index, part)
    if key not in _cache:
        sheet = Image.open(CHARACTERS / f"{name}_{part}.png").convert("RGBA")
        width = 48 if sheet.width // 48 * 48 == sheet.width and name in ("leon", "matias") else 36
        cell = sheet.crop((index * width, 0, (index + 1) * width, 64))
        canvas = Canvas(SIZE, SIZE)
        canvas.paste(cell, CENTER - width // 2, 0)
        _cache[key] = canvas
    return _cache[key].copy()


def rows(canvas, top, bottom, without_hands=True):
    """Las filas de `top` a `bottom` (sin incluir), sin las manos que flotan a los lados."""
    part = Canvas(SIZE, SIZE)
    for y in range(top, bottom):
        for x in range(SIZE):
            if without_hands and abs(x - CENTER) > 10 and HANDS[0] - 1 <= y <= HANDS[1]:
                continue
            if canvas.a[y, x, 3] > 0:
                part.a[y, x] = canvas.a[y, x]
    return part


def largest_part(canvas):
    """Solo el trozo de píxeles más grande (borra las manos y los puntos que flotan sueltos)."""
    opaque = canvas.a[:, :, 3] > 0
    seen = set()
    best = []
    for y0 in range(canvas.h):
        for x0 in range(canvas.w):
            if not opaque[y0, x0] or (x0, y0) in seen:
                continue
            group = []
            stack = [(x0, y0)]
            seen.add((x0, y0))
            while stack:
                x, y = stack.pop()
                group.append((x, y))
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < canvas.w and 0 <= ny < canvas.h and opaque[ny, nx] and (nx, ny) not in seen:
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            if len(group) > len(best):
                best = group
    result = Canvas(canvas.w, canvas.h)
    for x, y in best:
        result.a[y, x] = canvas.a[y, x]
    return result


def place(target, part, dy, dx=0):
    target.paste(part.shift(dx, dy), 0, 0)


def hand(canvas, x, y, name):
    """Una mano de Benja: un punto de 2×2 con su contorno."""
    for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        canvas.px(x + dx, y + dy, SKIN_HAND[name])
    for dx, dy in ((0, -1), (1, -1), (-1, 0), (2, 0), (-1, 1), (2, 1), (0, 2), (1, 2)):
        if not canvas.opaque(x + dx, y + dy):
            canvas.px(x + dx, y + dy, OUTLINE)


def rope_band(canvas, y, x0, x1):
    """Una cuerda que cruza el cuerpo, de x0 a x1, con su trenzado y su contorno."""
    for x in range(x0, x1 + 1):
        canvas.px(x, y, ROPE[2] if x % 3 == 0 else ROPE[1])
        canvas.px(x, y + 1, ROPE[0])
    canvas.px(x0 - 1, y, OUTLINE)
    canvas.px(x0 - 1, y + 1, OUTLINE)
    canvas.px(x1 + 1, y, OUTLINE)
    canvas.px(x1 + 1, y + 1, OUTLINE)


def tag_frames(name, tag):
    """Los cuadros de un tag de Benja (su índice en la tira y su duración en ms), del SpriteFrames que escribió
    export_characters.py."""
    text = (CHARACTERS / f"{name}_body_frames.tres").read_text(encoding="utf-8")
    found = re.search(r'\{"frames": \[([^\]]*)\], "loop": \w+, "name": &"%s"' % tag, text)
    if found is None:
        raise SystemExit(f"{name} no tiene el tag {tag}: vuelve a correr export_characters.py")
    entries = re.findall(r'"duration": ([\d.]+), "texture": SubResource\("frame_(\d+)"\)', found.group(1))
    # La duración está en cuadros de 10 por segundo (export_characters.FPS).
    return [(int(index), round(float(duration) * 100)) for duration, index in entries]


def seated(name, head_index, body_index, drop=2):
    """Sentado de frente o de espaldas: el cuerpo baja `drop` filas y los zapatos quedan en el piso."""
    canvas = Canvas(SIZE, SIZE)
    body = frame(name, body_index)
    head = frame(name, head_index)
    place(canvas, rows(body, *SHOES), 0)
    place(canvas, rows(body, *TORSO), drop)
    place(canvas, rows(head, *HEAD), drop)
    return canvas


def lying(standing, clockwise):
    """Un cuadro de pie, acostado en el suelo: girado 90° y con su lado de abajo en la fila 55."""
    turned = standing.rotate90(clockwise=clockwise)
    canvas = Canvas(SIZE, SIZE)
    box = turned.image().getbbox()
    part = turned.crop(*box)
    canvas.paste(part, CENTER - part.w // 2, 55 - part.h)
    return canvas


def headphones(canvas, top, left, right, side=None):
    """Los audífonos de Matías: el cintillo sobre el pelo y los fonos a los lados."""
    canvas.line(left + 2, top + 1, right - 2, top + 1, CHAR)
    canvas.line(left + 2, top, right - 2, top, OUTLINE)
    for x in ((left, right) if side is None else (side,)):
        canvas.rect(x - 1, top + 9, x + 1, top + 13, CHAR)
        canvas.vline(x, top + 10, top + 12, RED_DARK)


# --- León -------------------------------------------------------------------------------------------------------------

def tied_parts(head_up):
    """Las partes de León amarrado, en el orden en que se pegan: (su cuadro de Benja, sus filas, cuánto bajan). Con la
    cabeza gacha se ve el pelo de arriba (la cabeza de espaldas de Benja, su IU), más abajo."""
    return [(10, SHOES, 0), (10, TORSO, 3), (10, HEAD, 2) if head_up else (0, HEAD, 5)]


def tie(canvas):
    """Las 3 cuerdas que lo amarran a la silla."""
    rope_band(canvas, 46, CENTER - 8, CENTER + 7)
    rope_band(canvas, 50, CENTER - 8, CENTER + 7)
    rope_band(canvas, 54, CENTER - 7, CENTER + 6)


def tied(head_up):
    canvas = Canvas(SIZE, SIZE)
    for index, (top, bottom), drop in tied_parts(head_up):
        place(canvas, rows(frame("leon", index), top, bottom), drop)
    if head_up:
        canvas.paste(Canvas.from_image(Image.open(LEON_TIEDUP_FACE).convert("RGBA")), 0, 0)
    tie(canvas)
    return canvas


def dissolving(first, step):
    """León amarrado y con la cabeza gacha, en el cuadro `step` de su animación disappear (`first` es el primero): Benja
    la dibujó de pie y de espaldas, desde su IU, que es la cabeza de esta pose, así que su disolución se pasa a la pose
    fila por fila, con cada parte bajada como en ella. Lo que sigue igual conserva el color de la pose, lo que cambia
    toma el de Benja, lo que se deshizo se borra y lo que se desprende sube con su parte. Va sin las cuerdas: se quedan
    (leon_ropes) mientras él se deshace (Benja, 10-dic)."""
    start = frame("leon", first)
    now = frame("leon", first + step)
    canvas = Canvas(SIZE, SIZE)
    for index, (top, bottom), drop in tied_parts(False):
        part = rows(frame("leon", index), top, bottom)
        for y in range(top, bottom):
            for x in range(SIZE):
                if part.a[y, x, 3] == 0:
                    continue
                was = start.a[y, x]
                current = now.a[y, x]
                if current[3] == 0:
                    if was[3] > 0 or step >= DISSOLVE_HALF:
                        continue
                    color = part.a[y, x]
                elif was[3] > 0 and (current == was).all():
                    color = part.a[y, x]
                else:
                    color = current
                canvas.a[y + drop, x] = color
    for y in range(SIZE):
        drop = 5 if y < TORSO[0] else 3 if y < SHOES[0] else 0
        for x in range(SIZE):
            if now.a[y, x, 3] > 0 and start.a[y, x, 3] == 0 and y + drop < SIZE and canvas.a[y + drop, x, 3] == 0:
                canvas.a[y + drop, x] = now.a[y, x]
    return canvas


def leon_poses():
    """León amarrado a la silla, con la cabeza gacha y levantándola; deshaciéndose amarrado (TiedDisappear: su
    animación disappear, sentado), y tendido en el suelo del ritual."""
    asset = Asset("leon_poses", SIZE, SIZE)
    asset.add("TiedDown", [(tied(False), 100)])
    asset.add("TiedUp", [(tied(True), 100)])
    frames = tag_frames("leon", "disappear")
    first = frames[0][0]
    asset.add("TiedDisappear", [(dissolving(first, index - first), ms) for index, ms in frames], repeats=1)
    # Tendido en el suelo del círculo, con los ojos cerrados: su cuadro unconcious, acostado (Benja, 9-dic).
    # (El cuadro se busca por su tag: cuando Benja agrega cuadros antes, su número cambia.)
    unconscious = tag_frames("leon", "unconcious")[0][0]
    asset.add("Lying", [(lying(largest_part(rows(frame("leon", unconscious), 22, 57)), False), 100)])
    return asset


def leon_ropes():
    """Las cuerdas de León amarrado, solas (las de TiedDown y TiedUp, en el mismo lugar): se quedan mientras él se
    deshace y caen cuando ya no está. Se ven encima de León, así que van un poco más abajo en la escena (su pie en la
    fila 64 del lienzo, 9 filas bajo los pies de León)."""
    asset = Asset("leon_ropes", SIZE, SIZE)
    canvas = Canvas(SIZE, SIZE)
    tie(canvas)
    asset.add("Tied", [(canvas, 100)])
    return asset


# --- Matías -----------------------------------------------------------------------------------------------------------

def _stool(canvas):
    """El asiento de la silla del escritorio, bajo Matías sentado de espaldas."""
    canvas.rect(CENTER - 8, 50, CENTER + 7, 52, rgb("#8f563b"))
    canvas.hline(CENTER - 8, CENTER + 7, 50, rgb("#a8704a"))
    for x in (CENTER - 7, CENTER + 6):
        canvas.vline(x, 53, 56, rgb("#663931"))
    canvas.outline()


def matias_poses():
    """Matías sentado al escritorio de espaldas (con audífonos, escribiendo), girando la cabeza, en el suelo con el
    celular de linterna, mirando la cámara del vlog y de pie con el cuaderno."""
    asset = Asset("matias_poses", SIZE, SIZE)

    def at_desk(head_index, bob, side=None):
        canvas = Canvas(SIZE, SIZE)
        _stool(canvas)
        body = frame("matias", 0)
        place(canvas, rows(body, *TORSO), 2)
        head = rows(frame("matias", head_index), *HEAD)
        place(canvas, head, 2 + bob)
        headphones(canvas, 27 + 2 + bob, CENTER - 9, CENTER + 8, side)
        return canvas

    asset.add("SitBack", [(at_desk(0, 0), 260), (at_desk(0, 1), 180), (at_desk(0, 0), 320), (at_desk(0, 1), 140)])
    asset.add("SitStill", [(at_desk(0, 0), 100)])
    asset.add("SitTurn", [(at_desk(14, 0, CENTER + 7), 100)])

    def on_floor(lift):
        canvas = Canvas(SIZE, SIZE)
        body = frame("matias", 0)
        # Sentado en el suelo, de espaldas: el cuerpo bajo, las piernas hacia el escritorio (no se ven).
        place(canvas, rows(body, 41, 49), 6)
        place(canvas, rows(body, *HEAD), 7)
        for x in (CENTER - 11, CENTER + 8):
            canvas.rect(x, 53, x + 3, 55, PANTS["matias"])
        hand(canvas, CENTER - 15, 50, "matias")
        # La mano con el celular, levantada hacia el escritorio.
        hx, hy = CENTER + 13, 38 + lift
        hand(canvas, hx, hy, "matias")
        canvas.rect(hx, hy - 4, hx + 1, hy - 1, CHAR)
        canvas.px(hx, hy - 4, WHITE)
        canvas.px(hx + 1, hy - 4, ICE)
        return canvas

    asset.add("FloorPhone", [(on_floor(0), 90), (on_floor(1), 70), (on_floor(-1), 110), (on_floor(0), 80)])

    def standing_phone(index):
        canvas = rows(frame("matias", index), 22, 57)
        hx, hy = CENTER + 13, 42
        hand(canvas, hx, hy, "matias")
        canvas.rect(hx, hy - 4, hx + 1, hy - 1, CHAR)
        canvas.px(hx, hy - 4, WHITE)
        return canvas

    asset.add("PhoneUp", [(standing_phone(0), 100)])

    def holding_camera(index, look_down):
        canvas = Canvas(SIZE, SIZE)
        body = frame("matias", index)
        place(canvas, rows(body, 41, 57), 0)
        place(canvas, rows(body, *HEAD), 1 if look_down else 0)
        # La cámara del vlog en las 2 manos, frente al pecho.
        canvas.rect(CENTER - 4, 44, CENTER + 3, 48, CHAR)
        canvas.rect(CENTER - 3, 45, CENTER - 1, 47, GREY_DARK)
        canvas.px(CENTER - 2, 46, GREY_LIGHT)
        canvas.px(CENTER + 2, 45, RED)
        canvas.hline(CENTER - 4, CENTER + 3, 49, OUTLINE)
        hand(canvas, CENTER - 7, 46, "matias")
        hand(canvas, CENTER + 5, 46, "matias")
        return canvas

    asset.add("HoldCam", [(holding_camera(10, True), 700), (holding_camera(11, True), 600)])

    def with_notebook(index):
        canvas = rows(frame("matias", index), 22, 57, without_hands=False)
        canvas.rect(CENTER + 12, 44, CENTER + 16, 49, rgb("#0b2f26"))
        canvas.rect(CENTER + 13, 45, CENTER + 15, 48, rgb("#135242"))
        canvas.vline(CENTER + 12, 44, 49, GREY_LIGHT)
        hand(canvas, CENTER + 13, 47, "matias")
        return canvas

    asset.add("Notebook", [(with_notebook(10), 800), (with_notebook(11), 700)])
    return asset


# --- Gonzalo y Agustín ------------------------------------------------------------------------------------------------

def knocked_out(name, clockwise, with_gear=False):
    """Inconsciente en el suelo, boca abajo: su cuadro de espaldas (sin la cara), acostado."""
    back = frame(name, 0)
    if with_gear:
        back.paste(frame(name, 0, "gear"), 0, 0)
    return lying(largest_part(rows(back, 22, 57)), clockwise)


def gonzalo_poses():
    """Gonzalo inconsciente en el suelo del salón, boca abajo. Sin la mochila, que quedó tirada a su lado: con ella
    puesta, su pelo y la mochila (los 2 negros) no dejaban ver que era una persona."""
    asset = Asset("gonzalo_poses", SIZE, SIZE)
    asset.add("Down", [(knocked_out("gonzalo", True), 100)])
    return asset


def agustin_poses():
    """Agustín sentado en la litera leyendo la hoja del sótano (su holdingSheet), sentado sin la hoja e inconsciente en
    el suelo del salón, boca abajo."""
    asset = Asset("agustin_poses", SIZE, SIZE)
    asset.add("Down", [(knocked_out("agustin", False), 100)])
    sheet = tag_frames("agustin", "holdingSheet")[0][0]
    asset.add("SitRead", [(seated("agustin", sheet, sheet, drop=2), 100)])
    # Sentado, sin la hoja (Matías se la quitó).
    sitting = seated("agustin", 10, 10, drop=2)
    hand(sitting, CENTER - 7, 49, "agustin")
    hand(sitting, CENTER + 5, 49, "agustin")
    asset.add("Sit", [(sitting, 100)])
    return asset


# --- Lo que llevan en la mano --------------------------------------------------------------------------------------

def handheld():
    """Lo que brilla en la mano: la linterna (su foco) y el celular con la pantalla prendida."""
    asset = Asset("handheld", 6, 6)
    lamp = Canvas(6, 6)
    lamp.rect(1, 2, 3, 4, GREY_DARK)
    lamp.px(4, 2, WHITE)
    lamp.px(4, 3, YELLOW)
    lamp.px(4, 4, WHITE)
    lamp.px(5, 3, WHITE)
    asset.add("Flashlight", [(lamp, 100)])
    phone = Canvas(6, 6)
    phone.rect(2, 1, 3, 4, NAVY_DARK)
    phone.rect(2, 1, 3, 3, CYAN)
    phone.px(2, 1, ICE)
    asset.add("Phone", [(phone, 100)])
    return asset


ASSETS = [leon_poses, leon_ropes, matias_poses, gonzalo_poses, agustin_poses, handheld]
TILES = {}
