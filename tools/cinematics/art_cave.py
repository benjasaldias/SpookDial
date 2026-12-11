"""La cueva de los brujos de las escenas 2, 4 y 5: los tiles de roca mojada, la grieta de la entrada trasera con su
luz al fondo, la espuma del mar, la neblina, las rocas, las velas del túnel, la cámara del vlog con su luz REC, el
altar con su fuego, las piedras del círculo y los rayos rojos de la levitación (provisionales: los dibuja Benja)."""
import math

from pixel import (Asset, BLOOD, CHAR, CREAM, GREY, GREY_DARK, GREY_LIGHT, ICE, NAVY_DARK, ORANGE, OUTLINE, RED,
                   RED_DARK, STONE, TAN, YELLOW, Canvas, alpha, mix, noise2, ramp, rgb, BAYER4)

TILE = 16
ROCK = [rgb("#101018"), rgb("#1a1a24"), CHAR, rgb("#3b3a48"), STONE, GREY_DARK, GREY]
WET = [rgb("#14141e"), rgb("#20202c"), rgb("#2c2c3a"), rgb("#3d3d4d"), rgb("#55566a")]
FIRE = [RED_DARK, RED, ORANGE, YELLOW, rgb("#fff7c8")]
RAY = [BLOOD, RED, rgb("#e43b44"), rgb("#ff7a7a"), rgb("#ffd6d6")]


def tile_noise(x, y, scale, seed):
    """Ruido suave que se repite cada 16 px: los tiles calzan entre sí."""
    period = max(1, TILE // scale)
    gx, gy = x / scale, y / scale
    x0, y0 = math.floor(gx), math.floor(gy)
    tx, ty = gx - x0, gy - y0
    tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)

    def at(i, j):
        return noise2(i % period, j % period, seed)

    a, b, c, d = at(x0, y0), at(x0 + 1, y0), at(x0, y0 + 1), at(x0 + 1, y0 + 1)
    return (a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty


# --- Tiles -------------------------------------------------------------------------------------------------------------

def _floor_tile(canvas, ox, oy, seed, light=0.0):
    """Roca mojada del suelo: lajas grandes con grietas finas y algún brillo de agua."""
    for y in range(TILE):
        for x in range(TILE):
            big = tile_noise(x, y, 8, seed)
            small = tile_noise(x, y, 4, seed + 7)
            value = 0.35 + 0.35 * big + 0.15 * small + light
            if abs(big - 0.5) < 0.035:
                value = 0.12
            color = ramp(WET, value)
            canvas.px(ox + x, oy + y, color)
    for index in range(3):
        if noise2(seed, index, 3) > 0.45:
            gx = ox + int(noise2(seed, index, 4) * 14) + 1
            gy = oy + int(noise2(seed, index, 5) * 14) + 1
            canvas.px(gx, gy, GREY)
            canvas.px(gx + 1, gy, WET[3])


def _wall_tile(canvas, ox, oy, seed):
    """La pared de roca: capas casi horizontales, con vetas de agua que bajan."""
    for y in range(TILE):
        for x in range(TILE):
            strata = tile_noise(x * 0.5, y * 2, 4, seed)
            blob = tile_noise(x, y, 8, seed + 3)
            value = 0.25 + 0.4 * blob + 0.25 * strata
            if (y + int(blob * 6)) % 8 == 0:
                value -= 0.22
            if (y + int(blob * 6)) % 8 == 1:
                value += 0.12
            color = ramp(ROCK, value)
            canvas.px(ox + x, oy + y, color)
    for index in range(2):
        sx = ox + int(noise2(seed, index, 8) * 15)
        for y in range(TILE):
            if noise2(sx, y, seed) > 0.3:
                canvas.px(sx, oy + y, mix(canvas.get(sx, oy + y), GREY_LIGHT, 0.25))


def _top_tile(canvas, ox, oy, seed):
    """Donde la pared se pierde hacia el techo: la roca se apaga hacia arriba."""
    _wall_tile(canvas, ox, oy, seed)
    for y in range(TILE):
        for x in range(TILE):
            fade = 1 - y / TILE
            if BAYER4[y % 4, x % 4] < fade * 1.1:
                canvas.px(ox + x, oy + y, rgb("#0a0a10"))


def _base_tile(canvas, ox, oy, seed):
    """El pie de la pared: el suelo en sombra con piedras sueltas."""
    _floor_tile(canvas, ox, oy, seed, light=-0.18)
    for x in range(TILE):
        h = 2 + int(tile_noise(x, 0, 4, seed) * 3)
        for y in range(h):
            canvas.px(ox + x, oy + y, ROCK[1] if y < h - 1 else ROCK[2])


def _gravel_tile(canvas, ox, oy, seed):
    """El sendero: piedrecillas claras sobre la roca."""
    _floor_tile(canvas, ox, oy, seed, light=0.05)
    for index in range(10):
        gx = ox + int(noise2(seed, index, 21) * 15)
        gy = oy + int(noise2(seed, index, 22) * 15)
        canvas.px(gx, gy, GREY if index % 3 else GREY_LIGHT)
        canvas.px(gx, gy + 1, ROCK[1])


def _puddle_tile(canvas, ox, oy, seed):
    """Un charco: agua negra con un reflejo."""
    _floor_tile(canvas, ox, oy, seed)
    for y in range(3, 13):
        for x in range(2, 14):
            if ((x - 8) / 6) ** 2 + ((y - 8) / 4.5) ** 2 < 1:
                canvas.px(ox + x, oy + y, NAVY_DARK)
    canvas.hline(ox + 5, ox + 8, oy + 6, WET[3])
    canvas.px(ox + 10, oy + 9, WET[4])


def cave_tiles():
    """El atlas de la cueva (16×16): fila 0, el suelo (4 variantes); fila 1, la pared (4); fila 2, la pared que se
    apaga hacia el techo, el pie de la pared, el sendero y un charco."""
    canvas = Canvas(TILE * 4, TILE * 3)
    for index in range(4):
        _floor_tile(canvas, index * TILE, 0, 40 + index)
        _wall_tile(canvas, index * TILE, TILE, 50 + index)
    _top_tile(canvas, 0, TILE * 2, 60)
    _base_tile(canvas, TILE, TILE * 2, 61)
    _gravel_tile(canvas, TILE * 2, TILE * 2, 62)
    _puddle_tile(canvas, TILE * 3, TILE * 2, 63)
    return canvas.image()


# --- La entrada trasera --------------------------------------------------------------------------------------------

def cave_crack():
    """La grieta de la entrada trasera, apenas más alta que una persona (los chicos miden unos 34 px): negra por
    dentro, con el borde de roca mojada."""
    w, h = 30, 46
    asset = Asset("cave_crack", w, h)
    canvas = Canvas(w, h)

    def half_width(y):
        t = y / (h - 1)
        return 2 + 10 * math.sin(math.pi * min(1.0, t * 0.85 + 0.12)) + (noise2(y, 1, 70) - 0.5) * 2

    for y in range(h):
        hw = half_width(y)
        lean = int(round((y / h) * 3))
        for x in range(w):
            dx = x - 15 - lean
            if abs(dx) <= hw + 2:
                # El borde: roca que entra hacia la oscuridad.
                canvas.px(x, y, ROCK[2] if dx < 0 else ROCK[1])
            if abs(dx) <= hw:
                depth = 1 - abs(dx) / max(hw, 1)
                canvas.px(x, y, rgb("#07070b") if depth > 0.25 else rgb("#0e0e15"))
        left = 15 + lean - int(hw) - 2
        canvas.px(left, y, GREY_DARK if noise2(y, 2, 71) > 0.4 else ROCK[3])
    asset.add("Idle", [(canvas, 100)])
    return asset


def crack_glow():
    """La luz naranja que tiembla muy al fondo de la grieta (brilla)."""
    w, h = 8, 12
    asset = Asset("crack_glow", w, h)
    frames = []
    for index, (rx, ry, core) in enumerate(((2.6, 4.6, 0.55), (3.0, 5.2, 0.7), (2.4, 4.2, 0.5), (2.8, 5.0, 0.65))):
        canvas = Canvas(w, h)
        for y in range(h):
            for x in range(w):
                d = ((x - 3.5) / rx) ** 2 + ((y - 6.5) / ry) ** 2
                if d < 1:
                    value = (1 - d) * core * 1.6
                    if BAYER4[y % 4, x % 4] < value + 0.25:
                        canvas.px(x, y, ramp(FIRE[:3], value))
        frames.append((canvas, 110 + 30 * (index % 2)))
    asset.add("Flicker", frames)
    return asset


def sea_spray():
    """La espuma del mar que revienta abajo, sin verse: sube por el borde del acantilado y se deshace."""
    w, h = 72, 30
    asset = Asset("sea_spray", w, h)
    frames = []
    for step in range(8):
        canvas = Canvas(w, h)
        rise = [0, 6, 13, 19, 22, 18, 10, 3][step]
        spread = 4 + step * 3
        for index in range(60):
            if index / 60 > rise / 22 + 0.1:
                continue
            x = int(36 + (noise2(index, step // 3, 80) - 0.5) * spread * 2)
            y = h - 1 - int(noise2(index, 2, 81) * rise)
            if 0 <= x < w and 0 <= y < h:
                fade = 1 - step / 9
                canvas.px(x, y, alpha(ICE if noise2(index, 3, 82) > 0.5 else GREY_LIGHT, 210 * fade))
        for x in range(w):
            if noise2(x, step, 83) > 0.55:
                canvas.px(x, h - 1, alpha(GREY_LIGHT, 140))
        frames.append((canvas, 140))
    asset.add("Burst", frames)
    asset.add("None", [(Canvas(w, h), 100)])
    return asset


def fog_band():
    """Una franja de neblina, con la trama: se mueve despacio de lado."""
    w, h = 220, 34
    asset = Asset("fog_band", w, h)
    canvas = Canvas(w, h)
    for y in range(h):
        for x in range(w):
            body = math.sin(math.pi * y / (h - 1))
            value = body * (0.35 + 0.65 * tile_noise(x % 64, y, 8, 90)) * 0.7
            if BAYER4[y % 4, x % 4] < value:
                canvas.px(x, y, alpha(GREY_LIGHT, 70))
    asset.add("Idle", [(canvas, 100)])
    return asset


def cave_rock():
    """Las rocas sueltas: una grande (donde se esconde Matías en el salón), una chica y una en punta. El punto de
    apoyo es el centro de la fila de abajo."""
    w, h = 40, 32
    asset = Asset("cave_rock", w, h)

    def rock(rx, ry, seed, point=0.0):
        canvas = Canvas(w, h)
        cy = h - 1 - ry
        for y in range(h):
            for x in range(w):
                dx, dy = (x - 20) / rx, (y - cy) / ry
                if dy < 0:
                    dx *= 1 + point * -dy
                bump = (noise2(x // 3, y // 3, seed) - 0.5) * 0.25
                d = dx * dx + dy * dy + bump
                if d < 1 and y < h:
                    light = 0.55 - 0.35 * dy - 0.2 * dx + 0.2 * tile_noise(x, y, 4, seed)
                    canvas.px(x, y, ramp(ROCK, light))
        for x in range(w):
            if canvas.opaque(x, h - 1):
                canvas.px(x, h - 1, ROCK[0])
        canvas.outline(OUTLINE)
        return canvas

    asset.add("Big", [(rock(18, 14, 100), 100)])
    asset.add("Small", [(rock(9, 6, 101), 100)])
    asset.add("Pointy", [(rock(8, 15, 102, point=0.9), 100)])
    return asset


# --- El túnel ------------------------------------------------------------------------------------------------------

def tunnel_candle():
    """Una vela derretida del túnel (brilla): apagada, encendiéndose sola y prendida."""
    w, h = 7, 13
    asset = Asset("tunnel_candle", w, h)

    def stub(canvas):
        canvas.rect(2, 8, 4, 12, CREAM)
        canvas.px(1, 12, CREAM)
        canvas.px(5, 12, TAN)
        canvas.px(4, 9, TAN)
        canvas.px(2, 10, rgb("#fff4dc"))
        canvas.px(3, 7, CHAR)

    def flame(canvas, height, lean=0):
        for i in range(height):
            y = 6 - i
            t = i / max(height - 1, 1)
            x = 3 + (lean if t > 0.6 else 0)
            canvas.px(x, y, FIRE[3] if t < 0.4 else FIRE[2])
            if t < 0.3 and height > 3:
                canvas.px(x + 1, y, FIRE[2])
        canvas.px(3, 6, FIRE[4])

    off = Canvas(w, h)
    stub(off)
    asset.add("Off", [(off, 100)])
    frames = []
    for height in (1, 2, 4, 5):
        canvas = Canvas(w, h)
        stub(canvas)
        flame(canvas, height)
        frames.append((canvas, 70))
    asset.add("Ignite", frames)
    frames = []
    for height, lean in ((4, 0), (5, 0), (4, 1), (3, 0)):
        canvas = Canvas(w, h)
        stub(canvas)
        flame(canvas, height, lean)
        frames.append((canvas, 140))
    asset.add("Lit", frames)
    return asset


def vlog_camera():
    """La cámara del vlog, tirada de lado en el suelo del túnel (la luz REC va aparte, porque brilla)."""
    w, h = 16, 10
    asset = Asset("vlog_camera", w, h)
    canvas = Canvas(w, h)
    canvas.rect(3, 3, 12, 8, CHAR)
    canvas.hline(3, 12, 3, GREY_DARK)
    canvas.rect(0, 4, 2, 7, GREY_DARK)
    canvas.px(0, 5, ICE)
    canvas.px(1, 5, STONE)
    canvas.rect(13, 4, 14, 6, rgb("#1c1b26"))
    canvas.hline(5, 9, 6, STONE)
    canvas.px(11, 7, GREY)
    canvas.outline(OUTLINE)
    asset.add("Idle", [(canvas, 100)])
    return asset


def rec_light():
    """La luz roja de REC, que parpadea (brilla)."""
    asset = Asset("rec_light", 3, 3)
    on = Canvas(3, 3)
    on.px(1, 1, rgb("#ff4040"))
    on.px(0, 1, alpha(RED, 160))
    on.px(2, 1, alpha(RED, 160))
    on.px(1, 0, alpha(RED, 160))
    on.px(1, 2, alpha(RED, 160))
    off = Canvas(3, 3)
    off.px(1, 1, RED_DARK)
    asset.add("Blink", [(on, 500), (off, 500)])
    asset.add("Off", [(off, 100)])
    return asset


# --- El salón del ritual -------------------------------------------------------------------------------------------

def altar():
    """El altar al fondo del salón: una laja de piedra sobre 2 bloques, con anillos tallados y ceniza."""
    w, h = 56, 34
    asset = Asset("altar", w, h)
    canvas = Canvas(w, h)
    for x0 in (8, 38):
        for y in range(14, h):
            for x in range(x0, x0 + 11):
                light = 0.45 - 0.3 * (y - 14) / 20 + 0.15 * tile_noise(x, y, 4, 110)
                canvas.px(x, y, ramp(ROCK, light))
    for y in range(6, 15):
        for x in range(2, w - 2):
            top = y < 9
            light = (0.7 if top else 0.4) + 0.15 * tile_noise(x, y, 4, 111)
            canvas.px(x, y, ramp(ROCK, light))
    for cx in (18, 37):
        for angle in range(0, 360, 30):
            x = cx + round(3 * math.cos(math.radians(angle)))
            y = 11 + round(1.6 * math.sin(math.radians(angle)))
            canvas.px(x, y, ROCK[1])
    canvas.rect(20, 4, 35, 6, rgb("#2a2a33"))
    canvas.hline(21, 34, 4, GREY_DARK)
    canvas.outline(OUTLINE)
    asset.add("Idle", [(canvas, 100)])
    return asset


def altar_fire():
    """El fuego bajo del altar, que no da calor (brilla): lenguas cortas, más rojas que naranjas."""
    w, h = 30, 20
    asset = Asset("altar_fire", w, h)
    frames = []
    for step in range(6):
        canvas = Canvas(w, h)
        for x in range(3, w - 3):
            base = 1 - abs(x - w / 2) / (w / 2 - 2)
            height = base * (9 + 6 * noise2(x // 2, step, 120)) + 2
            for i in range(int(height)):
                y = h - 1 - i
                t = i / max(height, 1)
                value = (1 - t) * (0.55 + 0.45 * base)
                if BAYER4[y % 4, x % 4] < 0.25 + value:
                    canvas.px(x, y, ramp(FIRE[:4], value))
        for index in range(3):
            sx = 6 + int(noise2(index, step, 121) * 18)
            sy = 2 + int(noise2(index, step, 122) * 6)
            canvas.px(sx, sy, FIRE[2])
        frames.append((canvas, 110))
    asset.add("Burn", frames)
    return asset


def ritual_stone():
    """Una piedra del círculo, en 3 formas."""
    w, h = 12, 10
    asset = Asset("ritual_stone", w, h)
    for tag, (rx, ry, seed) in (("A", (5, 4, 130)), ("B", (4, 5, 131)), ("C", (5, 3, 132))):
        canvas = Canvas(w, h)
        cy = h - 1 - ry
        for y in range(h):
            for x in range(w):
                dx, dy = (x - 6) / rx, (y - cy) / ry
                if dx * dx + dy * dy < 1:
                    canvas.px(x, y, ramp(ROCK, 0.6 - 0.3 * dy - 0.15 * dx + 0.15 * noise2(x, y, seed)))
        canvas.outline(OUTLINE)
        asset.add(tag, [(canvas, 100)])
    return asset


RAY_ANGLES = (("Up", 0), ("L1", -7), ("R1", 8), ("L2", -15), ("R2", 16), ("L3", -22), ("R3", 23))


ASSETS = [cave_crack, crack_glow, sea_spray, fog_band, cave_rock, tunnel_candle, vlog_camera, rec_light, altar,
          altar_fire, ritual_stone]
TILES = {"cave_tiles": cave_tiles}
