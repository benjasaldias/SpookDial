"""La cabaña de las escenas 1 y 3 (y de la intro), a la escala de los chicos de Benja: los tiles del piso y de los
muros, la viga, la ventana, la puerta, las literas, el escritorio de Matías con su pantalla, las sillas, la vela, la
sombra de León y los objetos que se mueven (el bidón, la mochila, la hoja, el mapa y el cuaderno)."""
from PIL import Image

from pixel import (Asset, ramp, BLUE, BROWN, BROWN_DARK, CHAR, CLEAR, CREAM, CYAN, GREY, GREY_DARK, GREY_LIGHT, ICE,
                   INDIGO, KHAKI, NAVY, NAVY_DARK, OCHRE, OLIVE, OLIVE_DARK, ORANGE, OUTLINE, PLUM, RED, RED_DARK,
                   SKY, SLATE_DARK, STEEL, STONE, TAN, TEAL, WHITE, WOOD, WOOD_LIGHT, YELLOW, BLOOD, Canvas, alpha,
                   dithered_ramp, mix, noise2, rgb, smooth_noise)

WOOD_RAMP = [BROWN_DARK, BROWN, WOOD, WOOD_LIGHT]
LOG_RAMP = [rgb("#3a211c"), BROWN_DARK, BROWN, WOOD, WOOD_LIGHT]
ROPE = [OCHRE, TAN, rgb("#e8c58c")]
TILE = 16


# --- Tiles -------------------------------------------------------------------------------------------------------------

def _floor_tile(canvas, ox, oy, seed):
    """Tablas del piso, horizontales, de 4 px, con su junta oscura y alguna unión entre tablas."""
    for y in range(TILE):
        board = y // 4
        for x in range(TILE):
            if y % 4 == 3:
                color = BROWN_DARK
            else:
                tone = smooth_noise(board * 7 + seed, 0, 1, seed) * 0.2
                grain = 0.12 if smooth_noise(ox + x, board * 5, 3, seed) > 0.72 else 0.0
                light = 0.5 + tone - grain - (0.18 if y % 4 == 2 else 0.0) + (0.1 if y % 4 == 0 else 0.0)
                color = ramp(WOOD_RAMP, light)
            canvas.px(ox + x, oy + y, color)
        if y % 4 == 0:
            cut = int(noise2(seed, board, 7) * 14) + 1
            if noise2(seed, board, 9) > 0.35:
                canvas.vline(ox + cut, oy + y, oy + y + 2, BROWN_DARK)
    knot = noise2(seed, 3, 11)
    if knot > 0.5:
        kx, ky = ox + 3 + int(knot * 9), oy + 1 + 4 * int(noise2(seed, 4, 12) * 3)
        canvas.px(kx, ky, BROWN_DARK)
        canvas.px(kx + 1, ky, BROWN)


def _log_tile(canvas, ox, oy, seed, top=False, base=False):
    """Troncos horizontales del muro, de 8 px, redondos (claros arriba y oscuros abajo), con la corteza."""
    shade = [0.05, 0.75, 0.9, 0.8, 0.65, 0.5, 0.32, 0.12]
    for y in range(TILE):
        row = y % 8
        for x in range(TILE):
            bark = -0.18 if smooth_noise(ox + x, oy + y * 3, 3, seed + y // 8) > 0.74 else 0.0
            value = shade[row] * 0.9 + bark
            if top:
                value *= 0.55 + 0.45 * (y / TILE)
            color = ramp(LOG_RAMP, value)
            if row == 0:
                color = rgb("#2a1714") if noise2(ox + x, oy + y, seed + 5) > 0.2 else BROWN_DARK
            canvas.px(ox + x, oy + y, color)
    if base:
        # El zócalo: una tabla oscura donde el muro toca el piso.
        canvas.rect(ox, oy + 11, ox + TILE - 1, oy + 14, BROWN)
        canvas.hline(ox, ox + TILE - 1, oy + 11, WOOD)
        canvas.hline(ox, ox + TILE - 1, oy + 15, rgb("#2a1714"))


def _side_tile(canvas, ox, oy, left):
    """El muro de un costado, visto de canto: troncos que vienen hacia la cámara."""
    for y in range(TILE):
        for x in range(TILE):
            edge = x if left else TILE - 1 - x
            value = 0.2 + 0.55 * (1 - edge / TILE)
            if y % 8 == 0:
                value *= 0.4
            canvas.px(ox + x, oy + y, ramp(LOG_RAMP, value))


def cabin_tiles():
    """El atlas de la cabaña (16×16): fila 0, el piso (4 variantes); fila 1, el muro (4); fila 2, el muro de arriba,
    el zócalo y los 2 costados."""
    canvas = Canvas(TILE * 4, TILE * 3)
    for index in range(4):
        _floor_tile(canvas, index * TILE, 0, 10 + index)
        _log_tile(canvas, index * TILE, TILE, 20 + index)
    _log_tile(canvas, 0, TILE * 2, 30, top=True)
    _log_tile(canvas, TILE, TILE * 2, 31, base=True)
    _side_tile(canvas, TILE * 2, TILE * 2, True)
    _side_tile(canvas, TILE * 3, TILE * 2, False)
    return canvas.image()


# --- La viga, la ventana y la puerta -------------------------------------------------------------------------------

def beam():
    """La viga del techo, de lado a lado de la cabaña: un tronco con su corteza y 2 clavos."""
    asset = Asset("cabin_beam", 208, 12)
    canvas = Canvas(208, 12)
    shade = [0.0, 0.55, 0.85, 0.95, 0.85, 0.7, 0.55, 0.4, 0.25, 0.1]
    for y in range(1, 11):
        for x in range(208):
            bark = -0.2 if smooth_noise(x, y * 3, 4, 41) > 0.7 else 0.0
            canvas.px(x, y, ramp(LOG_RAMP, shade[y - 1] + bark))
    canvas.hline(0, 207, 0, OUTLINE)
    canvas.hline(0, 207, 11, OUTLINE)
    for x in (52, 150):
        canvas.px(x, 5, GREY_LIGHT)
        canvas.px(x, 6, GREY_DARK)
    asset.add("Idle", [(canvas, 100)])
    return asset


def window():
    """La ventana del muro: el marco de madera con su cruz y el alféizar. El vidrio va aparte (brilla)."""
    asset = Asset("cabin_window", 26, 24)
    canvas = Canvas(26, 24)
    canvas.rect(1, 0, 24, 19, BROWN)
    canvas.rect(3, 2, 22, 17, CLEAR)
    canvas.hline(1, 24, 0, WOOD)
    canvas.vline(1, 0, 19, WOOD)
    canvas.vline(12, 2, 17, BROWN)
    canvas.vline(13, 2, 17, BROWN_DARK)
    canvas.hline(3, 22, 9, BROWN)
    canvas.hline(3, 22, 10, BROWN_DARK)
    # El alféizar, que sobresale.
    canvas.rect(0, 20, 25, 21, WOOD)
    canvas.hline(0, 25, 20, WOOD_LIGHT)
    canvas.rect(0, 22, 25, 22, BROWN_DARK)
    canvas.outline()
    asset.add("Idle", [(canvas, 100)])
    return asset


def _rain_streaks(canvas, frame, color, drops, seed):
    for index in range(14):
        x = int(noise2(index, seed, 1) * 26) + frame * 3
        y = int(noise2(index, seed, 2) * 22) + frame * 6
        for step in range(3):
            canvas.px((x - step) % 20, (y + step * 2) % 16, color)
    for index in range(drops):
        canvas.px(int(noise2(index, seed, 3) * 20), int(noise2(index, seed, 4) * 16), WHITE if seed < 50 else ICE)


def window_glass():
    """El vidrio de la ventana, que brilla: de día, el gris de la lluvia; de noche, azul oscuro. La lluvia cae en 3
    cuadros, en diagonal, con gotas pegadas al vidrio."""
    asset = Asset("cabin_window_glass", 20, 16)
    for tag, top, bottom, streak, seed in (("Day", ICE, GREY_LIGHT, WHITE, 1), ("Night", INDIGO, NAVY, STEEL, 51)):
        frames = []
        for frame in range(3):
            canvas = Canvas(20, 16)
            for y in range(16):
                for x in range(20):
                    canvas.px(x, y, dithered_ramp([bottom, top], 1 - y / 15 * 0.8, x, y))
            _rain_streaks(canvas, frame, streak, 4, seed)
            # Lo que se ve afuera: la línea de los árboles, oscura.
            for x in range(20):
                height = 2 + int(smooth_noise(x, 0, 3, seed + 2) * 4)
                canvas.vline(x, 16 - height, 15, mix(bottom, NAVY_DARK, 0.6))
            frames.append((canvas, 120))
        asset.add(tag, frames)
    return asset


def _door_planks(canvas, x0, y0, width, height):
    for x in range(width):
        plank = x // 5
        for y in range(height):
            grain = 0.15 if smooth_noise(plank * 9, y, 4, 60) > 0.75 and x % 5 == 2 else 0.0
            light = 0.62 - grain - (0.35 if x % 5 == 4 else 0) + (0.12 if x % 5 == 0 else 0)
            canvas.px(x0 + x, y0 + y, ramp(WOOD_RAMP, light))
    # La Z de refuerzo.
    for y in (4, height - 6):
        canvas.rect(x0, y0 + y, x0 + width - 1, y0 + y + 1, BROWN)
        canvas.hline(x0, x0 + width - 1, y0 + y, WOOD_LIGHT)
    canvas.line(x0 + 1, y0 + height - 6, x0 + width - 2, y0 + 6, BROWN)


def door():
    """La puerta de la cabaña, en el muro del fondo: cerrada, abierta (el hueco oscuro) y golpeando con el viento."""
    asset = Asset("cabin_door", 24, 40)

    def framed(opening):
        canvas = Canvas(24, 40)
        canvas.rect(0, 0, 23, 39, BROWN_DARK)
        canvas.rect(2, 2, 21, 39, rgb("#0c0b10"))
        # La lluvia afuera, apenas.
        if opening > 0:
            for index in range(8):
                canvas.px(3 + int(noise2(index, 2, 1) * 17), 4 + int(noise2(index, 2, 2) * 34), mix(NAVY, GREY, 0.3))
        width = max(0, round(20 * (1 - opening)))
        if width > 0:
            _door_planks(canvas, 2, 2, width, 38)
            if width > 4:
                canvas.px(2 + width - 3, 22, GREY_LIGHT)
                canvas.px(2 + width - 3, 23, GREY_DARK)
        canvas.hline(0, 23, 0, WOOD)
        canvas.outline()
        return canvas

    asset.add("Closed", [(framed(0.0), 100)])
    asset.add("Open", [(framed(0.85), 100)])
    asset.add("Bang", [(framed(0.0), 900), (framed(0.3), 120), (framed(0.7), 500), (framed(0.45), 160),
                       (framed(0.05), 1100), (framed(0.5), 300), (framed(0.2), 140)])
    return asset


# --- Los muebles -----------------------------------------------------------------------------------------------------

def bunk():
    """Las literas sin hacer, contra el muro: 4 postes, 2 camas con frazadas revueltas y la escalera."""
    asset = Asset("cabin_bunk", 44, 52)
    canvas = Canvas(44, 52)
    # Los postes.
    for x in (1, 40):
        canvas.rect(x, 2, x + 2, 50, WOOD)
        canvas.vline(x, 2, 50, WOOD_LIGHT)
        canvas.vline(x + 2, 2, 50, BROWN)
    # Las dos camas: el marco, el colchón y la frazada.
    for top, blanket, blanket_dark, seed in ((10, RED, RED_DARK, 3), (32, OLIVE, OLIVE_DARK, 7)):
        canvas.rect(3, top + 6, 40, top + 9, BROWN)
        canvas.hline(3, 40, top + 6, WOOD)
        canvas.rect(4, top + 1, 39, top + 5, CREAM)
        canvas.hline(4, 39, top + 5, TAN)
        for x in range(4, 40):
            lump = int(smooth_noise(x, top, 5, seed) * 4)
            for y in range(top - lump + 1, top + 6):
                plaid = (x // 3 + y // 3) % 2 == 0
                canvas.px(x, y, blanket if plaid else blanket_dark)
        # La almohada.
        canvas.rect(5, top - 1, 12, top + 2, WHITE)
        canvas.hline(5, 12, top + 2, GREY_LIGHT)
    # La escalera, a la derecha.
    canvas.vline(36, 14, 50, BROWN)
    for y in range(20, 50, 6):
        canvas.hline(34, 39, y, WOOD_LIGHT)
    canvas.outline()
    asset.add("Idle", [(canvas, 100)])
    return asset


def _desk_base(canvas, broken):
    """El escritorio en 3/4: la cubierta, el frente con un cajón y las patas."""
    canvas.rect(0, 20, 55, 27, WOOD)
    canvas.hline(0, 55, 20, WOOD_LIGHT)
    canvas.rect(0, 28, 55, 36, BROWN)
    canvas.hline(0, 55, 28, BROWN_DARK)
    canvas.rect(3, 37, 5, 45, BROWN)
    canvas.rect(50, 37, 52, 45, BROWN)
    canvas.rect(30, 30, 47, 34, WOOD)
    canvas.px(38, 32, OCHRE)
    if broken:
        # La cubierta rajada donde cayó.
        canvas.line(22, 20, 28, 27, BROWN_DARK)
        canvas.line(28, 27, 26, 33, BROWN_DARK)
        canvas.px(23, 21, OUTLINE)


def _monitor(canvas, tilt):
    """El monitor, de frente: el marco negro y el pie. La pantalla va aparte (brilla)."""
    x0 = 17 + tilt
    canvas.rect(x0, 0, x0 + 23, 16, CHAR)
    canvas.hline(x0, x0 + 23, 0, GREY_DARK)
    canvas.rect(x0 + 2, 2, x0 + 21, 14, NAVY_DARK)
    canvas.rect(x0 + 10, 17, x0 + 13, 20, CHAR)
    canvas.rect(x0 + 7, 20, x0 + 16, 21, GREY_DARK)


def desk():
    """El escritorio de Matías: el monitor, el teclado, el mixer, el micrófono y, de día, los audífonos. Roto: el
    monitor torcido, el teclado y el micrófono por el suelo."""
    asset = Asset("cabin_desk", 56, 46)
    for tag, broken, headphones in (("Day", False, True), ("Night", False, False), ("Broken", True, False)):
        canvas = Canvas(56, 46)
        _desk_base(canvas, broken)
        _monitor(canvas, -2 if broken else 0)
        if not broken:
            # El teclado.
            canvas.rect(16, 23, 39, 25, GREY_DARK)
            for x in range(17, 39, 2):
                canvas.px(x, 24, GREY)
            # El mixer, con sus faders y la luz azul.
            canvas.rect(3, 19, 13, 24, CHAR)
            for x in (5, 8, 11):
                canvas.vline(x, 20, 23, GREY_DARK)
                canvas.px(x, 21 + (x % 3), GREY_LIGHT)
            canvas.px(4, 20, SKY)
            # El micrófono, en su brazo.
            canvas.line(48, 20, 48, 10, GREY_DARK)
            canvas.line(48, 10, 44, 6, GREY_DARK)
            canvas.rect(42, 3, 45, 7, CHAR)
            canvas.px(43, 4, GREY)
            if headphones:
                canvas.line(5, 18, 7, 15, CHAR)
                canvas.line(7, 15, 11, 15, CHAR)
                canvas.line(11, 15, 13, 18, CHAR)
                canvas.rect(4, 17, 5, 19, RED_DARK)
                canvas.rect(12, 17, 13, 19, RED_DARK)
        else:
            # El teclado partido, colgando del borde, y el mixer volcado.
            canvas.line(12, 25, 22, 28, GREY_DARK)
            canvas.line(13, 26, 21, 29, GREY)
            canvas.rect(4, 22, 12, 25, CHAR)
            canvas.px(6, 23, SKY)
            canvas.line(48, 24, 54, 18, GREY_DARK)
            canvas.rect(52, 14, 55, 17, CHAR)
        canvas.outline()
        asset.add(tag, [(canvas, 100)])
    return asset


def _screen_text(canvas, frame):
    """El chat en la pantalla, chico: líneas de colores (los amigos) que van apareciendo."""
    colors = [rgb("#ff8fad"), rgb("#80a6ff"), rgb("#cca1ff"), CYAN]
    for line in range(4):
        if line > frame + 1:
            break
        y = 2 + line * 3
        length = 6 + int(noise2(line, frame // 4, 2) * 10)
        canvas.hline(1, 2, y, colors[line % 4])
        canvas.hline(4, min(18, 4 + length), y, mix(ICE, NAVY, 0.25))


def screen():
    """La pantalla del monitor (brilla): apagada, encendida con el chat, rajada con chispas y muerta."""
    asset = Asset("cabin_screen", 20, 13)
    off = Canvas(20, 13)
    off.rect(0, 0, 19, 12, NAVY_DARK)
    off.px(15, 2, rgb("#1d1c2c"))
    asset.add("Off", [(off, 100)])
    frames = []
    for frame in range(4):
        canvas = Canvas(20, 13)
        canvas.rect(0, 0, 19, 12, rgb("#1e2a6e"))
        canvas.hline(0, 19, 0, rgb("#2b3c8f"))
        _screen_text(canvas, frame)
        frames.append((canvas, 700))
    asset.add("On", frames)
    frames = []
    for frame in range(6):
        canvas = Canvas(20, 13)
        canvas.rect(0, 0, 19, 12, rgb("#1e2a6e") if frame % 2 == 0 else rgb("#0e1440"))
        # La raja: líneas blancas desde donde golpeó.
        for end in ((0, 2), (19, 9), (4, 12), (14, 0), (19, 3)):
            canvas.line(8, 5, end[0], end[1], WHITE if frame < 3 else GREY_LIGHT)
        canvas.rect(6, 4, 10, 7, OUTLINE)
        # Las chispas.
        for index in range(3 + frame % 3):
            sx = int(noise2(index, frame, 5) * 20)
            sy = int(noise2(index, frame, 6) * 13)
            canvas.px(sx, sy, YELLOW)
            canvas.px(sx + 1, sy, WHITE)
        frames.append((canvas, 70))
    asset.add("Cracked", frames)
    dead = Canvas(20, 13)
    dead.rect(0, 0, 19, 12, rgb("#07070c"))
    for end in ((0, 2), (19, 9), (4, 12), (14, 0), (19, 3)):
        dead.line(8, 5, end[0], end[1], rgb("#22222e"))
    asset.add("Dead", [(dead, 100)])
    return asset


def sparks():
    """Las chispas que saltan del monitor roto (brillan): 6 cuadros rápidos que caen y se apagan."""
    asset = Asset("pc_sparks", 32, 28)
    frames = []
    for frame in range(8):
        canvas = Canvas(32, 28)
        for index in range(7):
            angle = noise2(index, 1, 3) * 3.1 + 3.3
            speed = 4 + noise2(index, 2, 3) * 8
            t = frame + noise2(index, 3, 3) * 2
            x = 16 + int(speed * t * 0.6 * __import__("math").cos(angle))
            y = 8 + int(-speed * t * 0.5 * abs(__import__("math").sin(angle)) + 0.45 * t * t)
            if 0 <= t < 6:
                color = WHITE if t < 2 else (YELLOW if t < 4 else ORANGE)
                canvas.px(x, y, color)
                canvas.px(x, y - 1, alpha(color, 150))
        frames.append((canvas, 60))
    asset.add("Burst", frames)
    asset.add("None", [(Canvas(32, 28), 100)])
    return asset


def smoke():
    """El humo del PC roto: volutas grises que suben despacio (se ven con la linterna)."""
    asset = Asset("pc_smoke", 24, 36)
    frames = []
    for frame in range(8):
        canvas = Canvas(24, 36)
        for puff in range(5):
            age = (frame + puff * 1.6) % 8
            cx = 12 + int(smooth_noise(puff * 5 + age, 0, 3, 77) * 8) - 4
            cy = 32 - int(age * 4)
            radius = 2 + age * 0.45
            shade = 170 - int(age * 18)
            for y in range(int(cy - radius), int(cy + radius) + 1):
                for x in range(int(cx - radius), int(cx + radius) + 1):
                    if (x - cx) ** 2 + (y - cy) ** 2 <= radius * radius:
                        canvas.dither_px(x, y, alpha(GREY, shade), 0.55)
        frames.append((canvas, 160))
    asset.add("Rise", frames)
    return asset


def desk_chair():
    """La silla del escritorio de Matías, de madera: de pie (de espaldas) y caída en el piso."""
    asset = Asset("desk_chair", 22, 24)
    up = Canvas(22, 24)
    up.rect(5, 2, 16, 4, WOOD)
    up.hline(5, 16, 2, WOOD_LIGHT)
    up.vline(6, 5, 12, BROWN)
    up.vline(15, 5, 12, BROWN)
    up.rect(4, 12, 17, 15, WOOD)
    up.hline(4, 17, 12, WOOD_LIGHT)
    for x in (5, 16):
        up.vline(x, 16, 23, BROWN)
    up.outline()
    asset.add("Up", [(up, 100)])
    fallen = Canvas(22, 24)
    fallen.rect(2, 14, 19, 17, WOOD)
    fallen.hline(2, 19, 14, WOOD_LIGHT)
    fallen.rect(1, 18, 4, 21, BROWN)
    fallen.line(6, 18, 12, 22, BROWN)
    fallen.line(15, 18, 20, 21, BROWN)
    fallen.rect(14, 8, 16, 13, WOOD)
    fallen.outline()
    asset.add("Fallen", [(fallen, 100)])
    return asset


def leon_chair():
    """La silla donde amarraron a León, de frente: sola (él va encima, con sus cuerdas) y vacía, con las cuerdas
    cortadas colgando del respaldo."""
    asset = Asset("leon_chair", 24, 30)

    def chair(empty):
        canvas = Canvas(24, 30)
        canvas.vline(4, 0, 22, BROWN)
        canvas.vline(19, 0, 22, BROWN)
        canvas.rect(4, 1, 19, 3, WOOD)
        canvas.rect(4, 7, 19, 8, WOOD)
        canvas.hline(4, 19, 1, WOOD_LIGHT)
        canvas.rect(3, 17, 20, 20, WOOD)
        canvas.hline(3, 20, 17, WOOD_LIGHT)
        for x in (4, 19):
            canvas.vline(x, 21, 29, BROWN)
        if empty:
            for x0, length in ((7, 9), (15, 12)):
                for y in range(length):
                    canvas.px(x0 + (1 if y % 4 > 1 else 0), 4 + y, ROPE[1] if y % 2 else ROPE[0])
            canvas.hline(5, 18, 4, ROPE[1])
            canvas.hline(5, 18, 5, ROPE[0])
        canvas.outline()
        return canvas

    asset.add("Tied", [(chair(False), 100)])
    asset.add("Empty", [(chair(True), 100)])
    return asset


def cut_ropes():
    """Las cuerdas en el suelo, sueltas y cortadas."""
    asset = Asset("cut_ropes", 22, 8)
    canvas = Canvas(22, 8)
    for x in range(1, 21):
        y = 3 + int(2 * __import__("math").sin(x * 0.7))
        canvas.px(x, y, ROPE[1])
        canvas.px(x, y + 1, ROPE[0])
    for x in range(4, 16):
        y = 5 - int(1.5 * __import__("math").sin(x * 0.9 + 1))
        canvas.px(x, y, ROPE[2])
    canvas.outline()
    asset.add("Idle", [(canvas, 100)])
    return asset


def jerrycan():
    """El bidón de parafina, azul como los de Chile, con su tapa y su manilla."""
    asset = Asset("jerrycan", 12, 14)
    canvas = Canvas(12, 14)
    canvas.rect(1, 3, 10, 13, STEEL)
    canvas.rect(2, 4, 4, 12, BLUE)
    canvas.vline(9, 4, 13, INDIGO)
    canvas.rect(3, 0, 7, 2, STEEL)
    canvas.hline(4, 6, 1, CLEAR)
    canvas.rect(8, 1, 9, 2, RED)
    canvas.hline(2, 9, 7, INDIGO)
    canvas.outline()
    asset.add("Idle", [(canvas, 100)])
    return asset


# La mochila de Gonzalo, con los colores de la que Benja le dibujó en su capa backpack.
PACK = rgb("#475085")
PACK_DARK = rgb("#293262")
PACK_MID = rgb("#303b7e")
PACK_STRAP = rgb("#c58e4d")


def backpack():
    """La mochila de Gonzalo (Benja, 9-dic: la lleva él desde que salen): en el suelo de la cabaña, antes de que se la
    cargue, y tirada a su lado en el salón. Puesta, es la capa backpack de su sprite. Back queda por si se usa."""
    asset = Asset("backpack", 14, 14)
    floor = Canvas(14, 14)
    floor.rect(1, 4, 12, 12, PACK_DARK)
    floor.rect(2, 3, 11, 6, PACK)
    floor.rect(4, 8, 9, 11, PACK_MID)
    floor.hline(4, 9, 8, PACK_STRAP)
    floor.line(3, 3, 6, 1, PACK_MID)
    floor.line(10, 3, 7, 1, PACK_MID)
    floor.outline()
    asset.add("Floor", [(floor, 100)])
    worn = Canvas(14, 14)
    worn.rect(3, 1, 10, 12, PACK_DARK)
    worn.rect(4, 2, 9, 5, PACK)
    worn.rect(5, 7, 8, 10, PACK_MID)
    worn.hline(5, 8, 7, PACK_STRAP)
    worn.outline()
    asset.add("Back", [(worn, 100)])
    return asset


def paper():
    """La hoja del sótano (con su escritura) y el mapa: doblado y abierto, con el camino en rojo."""
    asset = Asset("papers", 12, 10)
    sheet = Canvas(12, 10)
    sheet.rect(3, 1, 8, 8, CREAM)
    for y in (3, 5, 7):
        sheet.hline(4, 7, y, GREY)
    sheet.outline()
    asset.add("Sheet", [(sheet, 100)])
    folded = Canvas(12, 10)
    folded.rect(3, 3, 8, 7, TAN)
    folded.vline(5, 3, 7, OCHRE)
    folded.outline()
    asset.add("MapFolded", [(folded, 100)])
    opened = Canvas(12, 10)
    opened.rect(1, 1, 10, 8, TAN)
    for x in (4, 7):
        opened.vline(x, 1, 8, OCHRE)
    opened.line(2, 7, 6, 4, RED)
    opened.line(6, 4, 9, 2, RED)
    opened.px(9, 2, BLOOD)
    opened.outline()
    asset.add("MapOpen", [(opened, 100)])
    return asset


def notebook_prop():
    """El cuaderno de Matías, chico: abierto en el escritorio, cerrado en el suelo y en la mano."""
    asset = Asset("notebook_prop", 12, 8)
    open_ = Canvas(12, 8)
    open_.rect(1, 2, 10, 6, CREAM)
    open_.vline(5, 2, 6, GREY)
    open_.vline(6, 2, 6, GREY_DARK)
    for y in (3, 5):
        open_.hline(2, 4, y, STEEL)
        open_.hline(7, 9, y, STEEL)
    open_.outline()
    asset.add("Open", [(open_, 100)])
    closed = Canvas(12, 8)
    closed.rect(3, 2, 8, 6, rgb("#0b2f26"))
    closed.rect(4, 3, 7, 5, rgb("#135242"))
    closed.vline(3, 2, 6, GREY_LIGHT)
    closed.outline()
    asset.add("Closed", [(closed, 100)])
    return asset


def candle():
    """La vela que Matías dejó junto a la silla de León (brilla): la llama tiembla, se inclina hacia un lado sin
    viento, se apaga sola (un hilo de humo) y queda apagada."""
    asset = Asset("candle", 9, 20)

    def body(canvas):
        canvas.rect(3, 13, 5, 19, CREAM)
        canvas.vline(3, 13, 19, rgb("#fff4dc"))
        canvas.px(5, 19, TAN)
        canvas.px(4, 12, CHAR)
        canvas.hline(2, 6, 19, TAN)

    def flame(canvas, lean, height):
        tip = 12 - height
        for y in range(tip, 12):
            t = (y - tip) / max(height, 1)
            x = 4 + round(lean * (1 - t))
            canvas.px(x, y, YELLOW if t > 0.35 else ORANGE)
            if t > 0.5:
                canvas.px(x + (1 if lean >= 0 else -1), y, ORANGE)
        canvas.px(4, 11, WHITE)

    frames = []
    for lean, height in ((0, 5), (0, 6), (1, 5), (0, 4)):
        canvas = Canvas(9, 20)
        body(canvas)
        flame(canvas, lean * 0.5, height)
        frames.append((canvas, 130))
    asset.add("Idle", frames)
    frames = []
    for lean, height in ((1, 6), (2, 7), (3, 7), (3, 8), (3, 7)):
        canvas = Canvas(9, 20)
        body(canvas)
        flame(canvas, lean, height)
        frames.append((canvas, 180))
    asset.add("Lean", frames)
    frames = []
    for step in range(6):
        canvas = Canvas(9, 20)
        body(canvas)
        if step == 0:
            flame(canvas, 0, 3)
        for index in range(step):
            y = 11 - index * 2 - step % 2
            canvas.px(4 + (index % 2), y, alpha(GREY_LIGHT, 200 - index * 30))
        frames.append((canvas, 140))
    asset.add("Out", frames)
    off = Canvas(9, 20)
    body(off)
    asset.add("Off", [(off, 100)])
    return asset


def _shadow_body(canvas, cx, base, scale, wings):
    """La sombra de León sentado, proyectada en el muro: la cabeza grande, el cuerpo y la silla."""
    shade = (8, 6, 12, 205)
    head_r = 8 * scale
    head_y = base - 30 * scale
    canvas.ellipse(cx, head_y, head_r, head_r * 0.95, shade)
    canvas.rect(cx - 7 * scale, head_y + head_r - 1, cx + 7 * scale, base - 8 * scale, shade)
    canvas.rect(cx - 9 * scale, base - 9 * scale, cx + 9 * scale, base, shade)
    if wings > 0:
        span = 22 * wings * scale
        for side in (-1, 1):
            root_x = cx + side * 6 * scale
            root_y = head_y + head_r + 2
            tip = (root_x + side * span, root_y - 14 * wings * scale)
            points = [(root_x, root_y), tip, (root_x + side * span * 0.8, root_y + 6 * scale),
                      (root_x + side * span * 0.55, root_y + 2 * scale), (root_x + side * span * 0.4, root_y + 10 * scale),
                      (root_x + side * span * 0.2, root_y + 6 * scale), (root_x + side * 2, root_y + 12 * scale)]
            canvas.polygon(points, shade)


def leon_shadow():
    """La sombra de León en el muro (escena 3): quieta, crece y abre 2 alas. Es negra y transparente."""
    asset = Asset("leon_shadow", 72, 56)
    still = Canvas(72, 56)
    _shadow_body(still, 36, 55, 0.8, 0)
    asset.add("Still", [(still, 100)])
    frames = []
    for step, scale in enumerate((0.85, 0.95, 1.05, 1.15, 1.22)):
        canvas = Canvas(72, 56)
        _shadow_body(canvas, 36, 55, scale, 0)
        frames.append((canvas, 300))
    asset.add("Grow", frames)
    frames = []
    for wings in (0.2, 0.45, 0.7, 0.9, 1.0):
        canvas = Canvas(72, 56)
        _shadow_body(canvas, 36, 55, 1.22, wings)
        frames.append((canvas, 160))
    asset.add("Wings", frames)
    return asset


ASSETS = [beam, window, window_glass, door, bunk, desk, screen, sparks, smoke, desk_chair, leon_chair, cut_ropes,
          jerrycan, backpack, paper, notebook_prop, candle, leon_shadow]
TILES = {"cabin_tiles": cabin_tiles}
