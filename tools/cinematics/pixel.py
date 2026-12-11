"""Herramientas de dibujo de pixel art para el arte de las cinemáticas (tools/make_cinematic_art.py).

Un `Canvas` es una imagen RGBA en un arreglo de numpy, con primitivas que trabajan píxel a píxel: sin suavizado,
siempre en coordenadas enteras. La paleta es la de los sprites de Benja (DB32 y sus tonos de piel).
"""
import math

import numpy as np
from PIL import Image


def rgb(code, alpha=255):
    code = code.lstrip("#")
    return (int(code[0:2], 16), int(code[2:4], 16), int(code[4:6], 16), alpha)


# La paleta de los sprites de Benja (DB32, más los tonos de piel y de pelo que usa).
OUTLINE = rgb("#000000")
NAVY = rgb("#222034")
NAVY_DARK = rgb("#141320")
PLUM = rgb("#45283c")
BROWN_DARK = rgb("#4c2822")
BROWN = rgb("#663931")
WOOD = rgb("#8f563b")
WOOD_LIGHT = rgb("#a8704a")
ORANGE = rgb("#df7126")
ORANGE_DARK = rgb("#c16d34")
TAN = rgb("#d9a066")
SKIN = rgb("#e5b26d")
SKIN_LIGHT = rgb("#f0cf97")
SKIN_PALE = rgb("#fbe3c2")
CREAM = rgb("#eec39a")
YELLOW = rgb("#fbf236")
HAIR_YELLOW = rgb("#eae571")
GREEN_LIGHT = rgb("#99e550")
GREEN = rgb("#6abe30")
TEAL = rgb("#37946e")
OLIVE = rgb("#4b692f")
OLIVE_DARK = rgb("#385120")
MOSS = rgb("#524b24")
SLATE_DARK = rgb("#323c39")
INDIGO = rgb("#3f3f74")
STEEL = rgb("#306082")
BLUE = rgb("#5b6ee1")
SKY = rgb("#639bff")
CYAN = rgb("#5fcde4")
ICE = rgb("#cbdbfc")
WHITE = rgb("#ffffff")
GREY_LIGHT = rgb("#9badb7")
GREY = rgb("#847e87")
GREY_DARK = rgb("#696a6a")
STONE = rgb("#595652")
CHAR = rgb("#2f2e3d")
PURPLE = rgb("#76428a")
RED = rgb("#ac3232")
RED_DARK = rgb("#782424")
BLOOD = rgb("#881d1d")
BLOOD_DARK = rgb("#4a1515")
PINK = rgb("#d95763")
KHAKI = rgb("#8f974a")
OCHRE = rgb("#8a6f30")
CLEAR = (0, 0, 0, 0)


def mix(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(4))


def alpha(color, value):
    return (color[0], color[1], color[2], int(value))


BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 + 1 / 32.0


class Canvas:
    def __init__(self, width, height):
        self.w = width
        self.h = height
        self.a = np.zeros((height, width, 4), dtype=np.uint8)

    @staticmethod
    def from_image(image):
        canvas = Canvas(image.width, image.height)
        canvas.a = np.array(image.convert("RGBA"), dtype=np.uint8)
        return canvas

    def copy(self):
        other = Canvas(self.w, self.h)
        other.a = self.a.copy()
        return other

    def image(self):
        return Image.fromarray(self.a, "RGBA")

    def inside(self, x, y):
        return 0 <= x < self.w and 0 <= y < self.h

    def px(self, x, y, color):
        x, y = int(x), int(y)
        if self.inside(x, y):
            if len(color) == 4 and color[3] < 255 and color[3] > 0:
                base = self.a[y, x].astype(float)
                t = color[3] / 255.0
                if base[3] == 0:
                    self.a[y, x] = color
                else:
                    rgb_ = base[:3] * (1 - t) + np.array(color[:3]) * t
                    self.a[y, x] = (*[int(round(v)) for v in rgb_], max(int(base[3]), color[3]))
            else:
                self.a[y, x] = color

    def get(self, x, y):
        if self.inside(x, y):
            return tuple(int(v) for v in self.a[y, x])
        return CLEAR

    def opaque(self, x, y):
        return self.inside(x, y) and self.a[y, x, 3] > 0

    def rect(self, x0, y0, x1, y1, color):
        """Rectángulo lleno; x1 e y1 incluidos."""
        for y in range(int(y0), int(y1) + 1):
            for x in range(int(x0), int(x1) + 1):
                self.px(x, y, color)

    def hline(self, x0, x1, y, color):
        self.rect(x0, y, x1, y, color)

    def vline(self, x, y0, y1, color):
        self.rect(x, y0, x, y1, color)

    def line(self, x0, y0, x1, y1, color):
        x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            self.px(x0, y0, color)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy
                x0 += sx
            if e2 <= dx:
                err += dx
                y0 += sy

    def ellipse(self, cx, cy, rx, ry, color):
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                if ((x + 0.5 - cx) / max(rx, 0.01)) ** 2 + ((y + 0.5 - cy) / max(ry, 0.01)) ** 2 <= 1.0:
                    self.px(x, y, color)

    def polygon(self, points, color):
        xs = [p[0] for p in points]
        ys = [p[1] for p in points]
        for y in range(int(min(ys)), int(max(ys)) + 1):
            for x in range(int(min(xs)), int(max(xs)) + 1):
                if _inside_polygon(x + 0.5, y + 0.5, points):
                    self.px(x, y, color)

    def stamp(self, x, y, rows, palette):
        """Un sprite escrito con letras: cada letra es un color de `palette`; '.' y ' ' son transparentes."""
        for dy, row in enumerate(rows):
            for dx, key in enumerate(row):
                if key not in ". ":
                    self.px(x + dx, y + dy, palette[key])

    def paste(self, other, x, y):
        """Pega `other` (Canvas o Image) encima, respetando la transparencia."""
        source = other.a if isinstance(other, Canvas) else np.array(other.convert("RGBA"))
        for sy in range(source.shape[0]):
            for sx in range(source.shape[1]):
                if source[sy, sx, 3] > 0:
                    self.px(x + sx, y + sy, tuple(int(v) for v in source[sy, sx]))

    def crop(self, x0, y0, x1, y1):
        """Un pedazo, de x0 a x1 sin incluir."""
        other = Canvas(x1 - x0, y1 - y0)
        for y in range(y0, y1):
            for x in range(x0, x1):
                if self.inside(x, y):
                    other.a[y - y0, x - x0] = self.a[y, x]
        return other

    def clear_rect(self, x0, y0, x1, y1):
        for y in range(int(y0), int(y1) + 1):
            for x in range(int(x0), int(x1) + 1):
                if self.inside(x, y):
                    self.a[y, x] = CLEAR

    def outline(self, color=OUTLINE, diagonal=False):
        """Un contorno de un píxel alrededor de lo opaco (como el de Benja)."""
        mask = self.a[:, :, 3] > 0
        grown = mask.copy()
        grown[1:, :] |= mask[:-1, :]
        grown[:-1, :] |= mask[1:, :]
        grown[:, 1:] |= mask[:, :-1]
        grown[:, :-1] |= mask[:, 1:]
        if diagonal:
            grown[1:, 1:] |= mask[:-1, :-1]
            grown[:-1, :-1] |= mask[1:, 1:]
            grown[1:, :-1] |= mask[:-1, 1:]
            grown[:-1, 1:] |= mask[1:, :-1]
        ring = grown & ~mask
        self.a[ring] = color

    def recolor(self, mapping):
        """Cambia colores exactos: {de: a}."""
        for source, target in mapping.items():
            hit = np.all(self.a == np.array(source, dtype=np.uint8), axis=2)
            self.a[hit] = target

    def shift(self, dx, dy):
        other = Canvas(self.w, self.h)
        for y in range(self.h):
            for x in range(self.w):
                if self.a[y, x, 3] > 0 and other.inside(x + dx, y + dy):
                    other.a[y + dy, x + dx] = self.a[y, x]
        return other

    def flip_h(self):
        other = Canvas(self.w, self.h)
        other.a = self.a[:, ::-1].copy()
        return other

    def rotate90(self, clockwise=True):
        other = Canvas(self.h, self.w)
        other.a = np.rot90(self.a, -1 if clockwise else 1).copy()
        return other

    def dither_rect(self, x0, y0, x1, y1, color, density):
        """Rellena con una trama de Bayer: `density` de 0 a 1 de los píxeles."""
        for y in range(int(y0), int(y1) + 1):
            for x in range(int(x0), int(x1) + 1):
                if BAYER4[y % 4, x % 4] < density:
                    self.px(x, y, color)

    def dither_px(self, x, y, color, density):
        if BAYER4[int(y) % 4, int(x) % 4] < density:
            self.px(x, y, color)


def _inside_polygon(x, y, points):
    inside = False
    j = len(points) - 1
    for i in range(len(points)):
        xi, yi = points[i]
        xj, yj = points[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-9) + xi:
            inside = not inside
        j = i
    return inside


def noise2(x, y, seed=0):
    """Un número de 0 a 1 que depende solo de (x, y, seed): para texturas que siempre salen iguales."""
    h = (int(x) * 374761393 + int(y) * 668265263 + seed * 2147483647) & 0xFFFFFFFF
    h = (h ^ (h >> 13)) * 1274126177 & 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF) / 65535.0


def smooth_noise(x, y, scale, seed=0):
    """Ruido suave (interpolado) de 0 a 1."""
    gx, gy = x / scale, y / scale
    x0, y0 = math.floor(gx), math.floor(gy)
    tx, ty = gx - x0, gy - y0
    tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
    a = noise2(x0, y0, seed)
    b = noise2(x0 + 1, y0, seed)
    c = noise2(x0, y0 + 1, seed)
    d = noise2(x0 + 1, y0 + 1, seed)
    return (a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty


def ramp(colors, value):
    """El color de una rampa (de oscuro a claro) para un valor de 0 a 1."""
    index = int(max(0, min(len(colors) - 1, round(value * (len(colors) - 1)))))
    return colors[index]


def dithered_ramp(colors, value, x, y):
    """Como ramp, pero entre 2 escalones elige con la trama de Bayer."""
    scaled = max(0.0, min(1.0, value)) * (len(colors) - 1)
    low = int(math.floor(scaled))
    frac = scaled - low
    if low >= len(colors) - 1:
        return colors[-1]
    return colors[low + 1] if BAYER4[int(y) % 4, int(x) % 4] < frac else colors[low]


class Asset:
    """Una pieza de arte: sus capas (de abajo hacia arriba), sus cuadros (con su duración en ms) y sus tags."""

    def __init__(self, name, width, height, layers=("Base",)):
        self.name = name
        self.w = width
        self.h = height
        self.layers = list(layers)
        self.durations = []
        self.cels = {}
        self.tags = []
        # Los tags que se ven una sola vez (tag → veces): en Aseprite, su "Repeat"; Aseprite Wizard no los repite.
        self.repeats = {}

    def add(self, tag, frames, repeats=0):
        """Agrega un tag con sus cuadros: cada uno es (Canvas o {capa: Canvas}, ms). Con `repeats`, el tag se ve esas
        veces y se queda en su último cuadro (sin él, se repite)."""
        if repeats:
            self.repeats[tag] = repeats
        start = len(self.durations)
        for content, ms in frames:
            index = len(self.durations)
            self.durations.append(int(ms))
            if isinstance(content, Canvas):
                content = {self.layers[0]: content}
            for layer, canvas in content.items():
                assert layer in self.layers, (self.name, layer)
                assert canvas.w == self.w and canvas.h == self.h, (self.name, layer, canvas.w, canvas.h)
                self.cels[(layer, index)] = canvas
        self.tags.append((tag, start, len(self.durations) - 1))
        return self

    def flat(self, frame):
        """El cuadro `frame` con todas sus capas juntas."""
        image = Image.new("RGBA", (self.w, self.h))
        for layer in self.layers:
            canvas = self.cels.get((layer, frame))
            if canvas is not None:
                image.alpha_composite(canvas.image())
        return image
