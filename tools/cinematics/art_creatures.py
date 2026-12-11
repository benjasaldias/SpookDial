"""El Piuchén (la serpiente con alas que tenía la forma de León) y sus ojos en la viga."""
import math

from pixel import (Asset, HAIR_YELLOW, OUTLINE, PLUM, RED, RED_DARK, SKIN, SKIN_LIGHT, WHITE, YELLOW, Canvas, mix,
                   noise2, ramp, rgb, BAYER4)

SCALES = [rgb("#141a16"), rgb("#1f2a22"), rgb("#2d3d30"), rgb("#3f5440"), rgb("#5c7a55")]
MEMBRANE = [rgb("#1e1218"), PLUM, rgb("#5e3550")]
BONE = rgb("#2a1c24")


# --- El Piuchén ----------------------------------------------------------------------------------------------------

def _body(canvas, points, width):
    """El cuerpo de serpiente: círculos a lo largo de la curva, claros arriba a la izquierda y con escamas."""
    for index, (px_, py_) in enumerate(points):
        t = index / max(len(points) - 1, 1)
        radius = max(1.2, width * (1 - 0.75 * t))
        r = int(math.ceil(radius))
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                d = math.hypot(dx, dy) / radius
                if d <= 1:
                    light = 0.55 - 0.35 * (dx + dy) / (2 * radius) - 0.25 * d
                    if (int(px_ + dx) + int(py_ + dy) * 2) % 5 == 0:
                        light -= 0.15
                    canvas.px(int(round(px_ + dx)), int(round(py_ + dy)), ramp(SCALES, light))


def _curve(start, end, bend, count=40):
    """Una curva de `start` a `end` que se arquea `bend` píxeles hacia un lado."""
    (x0, y0), (x1, y1) = start, end
    nx, ny = -(y1 - y0), (x1 - x0)
    length = math.hypot(nx, ny) or 1
    nx, ny = nx / length, ny / length
    points = []
    for index in range(count):
        t = index / (count - 1)
        s = math.sin(math.pi * t) * bend + math.sin(math.pi * 2 * t) * bend * 0.35
        points.append((x0 + (x1 - x0) * t + nx * s, y0 + (y1 - y0) * t + ny * s))
    return points


def _wing(canvas, shoulder, tip, spread):
    """Un ala de cuero: la membrana entre el hueso del borde y 2 dedos, con el borde festoneado."""
    sx, sy = shoulder
    tx, ty = tip
    fingers = []
    for k in (0.55, 0.85):
        fx = sx + (tx - sx) * k
        fy = sy + (ty - sy) * k + spread * (1.1 - k) * 1.4
        fingers.append((fx, fy + spread * 0.6))
    membrane = [(sx, sy), (tx, ty), fingers[1], ((fingers[0][0] + fingers[1][0]) / 2, fingers[0][1] - 2),
                fingers[0], (sx + (fingers[0][0] - sx) * 0.4, sy + spread * 0.9)]
    canvas.polygon([(round(x), round(y)) for x, y in membrane], MEMBRANE[1])
    for y in range(canvas.h):
        for x in range(canvas.w):
            if canvas.get(x, y) == MEMBRANE[1] and BAYER4[y % 4, x % 4] < 0.3:
                canvas.px(x, y, MEMBRANE[0])
    canvas.line(round(sx), round(sy), round(tx), round(ty), BONE)
    for fx, fy in fingers:
        canvas.line(round(sx), round(sy), round(fx), round(fy), BONE)
    canvas.px(round(tx), round(ty), MEMBRANE[2])


def _head(canvas, cx, cy, facing, open_mouth=False):
    """La cabeza: de serpiente, con la cara de León a medio deshacerse (un mechón rubio, un ojo de persona y piel
    que todavía no es escama)."""
    for dy in range(-4, 5):
        for dx in range(-6, 7):
            if (dx / 6.2) ** 2 + (dy / 4.4) ** 2 <= 1:
                human = dx * facing < 0 and noise2(dx, dy, 150) > 0.25
                color = mix(SKIN, SKIN_LIGHT, 0.3) if human else ramp(SCALES, 0.6 - dy * 0.06)
                if human and dy > 1:
                    color = SKIN
                canvas.px(cx + dx, cy + dy, color)
    for dx in range(-3, 4):
        canvas.px(cx - facing * 2 + dx, cy - 5, HAIR_YELLOW)
        if dx % 2 == 0:
            canvas.px(cx - facing * 2 + dx, cy - 6, HAIR_YELLOW)
    canvas.px(cx - facing * 3, cy - 1, WHITE)
    canvas.px(cx - facing * 2, cy - 1, OUTLINE)
    canvas.px(cx + facing * 3, cy - 1, YELLOW)
    canvas.px(cx + facing * 3, cy, RED)
    snout = cx + facing * 6
    if open_mouth:
        canvas.line(snout - facing * 4, cy + 2, snout + facing, cy + 4, RED_DARK)
        canvas.px(snout, cy + 3, WHITE)
        canvas.px(snout - facing * 2, cy + 3, WHITE)
    else:
        canvas.line(snout - facing * 4, cy + 2, snout, cy + 2, OUTLINE)


def _piuchen(pose):
    canvas = Canvas(64, 64)
    if pose == "dive":
        _wing(canvas, (30, 22), (6, 2), 6)
        _wing(canvas, (34, 22), (58, 2), 6)
        _body(canvas, _curve((32, 50), (34, 4), 4), 4.5)
        _head(canvas, 32, 55, 1, open_mouth=True)
    elif pose == "spread":
        _wing(canvas, (28, 30), (2, 16), 8)
        _wing(canvas, (36, 30), (62, 16), 8)
        _body(canvas, _curve((30, 40), (40, 8), 6), 5)
        _head(canvas, 28, 44, -1, open_mouth=True)
    elif pose == "coil":
        _wing(canvas, (26, 36), (4, 24), 7)
        _wing(canvas, (36, 36), (60, 22), 7)
        points = [(32 + 13 * math.cos(a) * (1 - a / 14), 52 + 5 * math.sin(a)) for a in
                  [i * 0.25 for i in range(40)]]
        _body(canvas, points, 5)
        _body(canvas, _curve((28, 50), (26, 38), 3, 12), 4.5)
        _head(canvas, 24, 34, -1)
    elif pose == "strike":
        _wing(canvas, (30, 32), (8, 14), 6)
        _wing(canvas, (38, 32), (58, 12), 6)
        points = [(34 + 12 * math.cos(a) * (1 - a / 14), 54 + 4 * math.sin(a)) for a in
                  [i * 0.25 for i in range(40)]]
        _body(canvas, points, 5)
        _body(canvas, _curve((30, 50), (14, 48), -5, 14), 4.5)
        _head(canvas, 10, 50, -1, open_mouth=True)
    canvas.outline(OUTLINE)
    return canvas


def piuchen():
    """El Piuchén cae desde el techo sobre el escritorio (Fall: se lanza, abre las alas y se enrosca) y golpea el
    monitor, a su izquierda (Hit). Solo se le ve un instante, a la luz de la pantalla. El punto de apoyo es el
    centro de la fila de abajo."""
    asset = Asset("piuchen", 64, 64)
    asset.add("Fall", [(_piuchen("dive"), 120), (_piuchen("spread"), 110), (_piuchen("coil"), 300)])
    asset.add("Hit", [(_piuchen("coil"), 90), (_piuchen("strike"), 260), (_piuchen("coil"), 200)])
    asset.add("None", [(Canvas(64, 64), 100)])
    return asset


def piuchen_eyes():
    """Los 2 ojos del Piuchén que se abren en la oscuridad, sobre la viga (brillan): rojos, con la pupila de
    serpiente."""
    w, h = 14, 5
    asset = Asset("piuchen_eyes", w, h)
    asset.add("Closed", [(Canvas(w, h), 100)])
    frames = []
    for opening in (0, 1, 2):
        canvas = Canvas(w, h)
        for ex in (3, 10):
            if opening == 0:
                canvas.hline(ex - 1, ex + 1, 2, RED_DARK)
                continue
            rows_ = (1, 2, 3) if opening == 2 else (2, 3)
            for y in rows_:
                canvas.hline(ex - 2, ex + 2, y, RED)
            canvas.hline(ex - 1, ex + 1, 2, rgb("#ff5a4a"))
            canvas.px(ex, 2, OUTLINE)
            if opening == 2:
                canvas.px(ex, 1, OUTLINE)
                canvas.px(ex - 1, 3, YELLOW)
        frames.append((canvas, 160 if opening < 2 else 100))
    asset.add("Open", frames)
    open_ = Canvas(w, h)
    for ex in (3, 10):
        for y in (1, 2, 3):
            open_.hline(ex - 2, ex + 2, y, RED)
        open_.hline(ex - 1, ex + 1, 2, rgb("#ff5a4a"))
        open_.vline(ex, 1, 2, OUTLINE)
        open_.px(ex - 1, 3, YELLOW)
    asset.add("Stare", [(open_, 100)])
    return asset


# --- Los créditos -------------------------------------------------------------------------------------------------

FACE_W, FACE_H = 96, 124
EYES = ((38, 54), (57, 54))


ASSETS = [piuchen, piuchen_eyes]
TILES = {}
