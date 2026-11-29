"""Monta el tráiler (S21y, docs/39) con las tomas que grabó tools/trailer/record_takes.sh y el guion de
tools/trailer/edl.py: la cámara (zooms, barridos y temblores sobre cuadros de 3840×2160), las tarjetas de texto, los
glitches de la cinta VHS, el título y el sonido.

Uso (con /usr/bin/python3, que tiene numpy, scipy y Pillow):
    /usr/bin/python3 tools/trailer/render_trailer.py              # el tráiler a 2560×1440
    /usr/bin/python3 tools/trailer/render_trailer.py --preview    # a 1280×720, más rápido, para revisar
    /usr/bin/python3 tools/trailer/render_trailer.py --frames 120,300,900   # solo esos cuadros, como PNG
    /usr/bin/python3 tools/trailer/render_trailer.py --audio-only

Deja el video en C:\\dev\\trailer\\ (TRAILER_DIR cambia la carpeta).
"""
import argparse
import json
import math
import os
import subprocess
import sys
from functools import lru_cache
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import trailer_audio as ta  # noqa: E402

FPS = 30
DESK_W, DESK_H = 1280, 720
SOURCE_SCALE = 3
TRAILER_DIR = Path(os.environ.get("TRAILER_DIR", "/mnt/c/dev/trailer"))
TAKES_DIR = TRAILER_DIR / "takes"
FONT_PATH = PROJECT / "fonts/departure_mono/DepartureMono-Regular.otf"

BONE = (232, 228, 216)
RED = (214, 58, 58)
AMBER = (242, 181, 68)


# --- Tomas -----------------------------------------------------------------------------------------------------------

class Take:
    """Una toma grabada: sus cuadros, sus marcas y su audio."""

    def __init__(self, name):
        self.name = name
        self.dir = TAKES_DIR / name
        data = json.loads((self.dir / "marks.json").read_text())
        self.frames = data["frames"]
        self.marks = data["marks"]

    def mark(self, name, index=0):
        found = [m for m in self.marks if m["name"] == name]
        if not found:
            raise KeyError(f"{self.name}: no hay marca {name!r}")
        return found[index]

    def marks_named(self, name):
        return [m for m in self.marks if m["name"] == name]

    def frame_of(self, name, index=0):
        return self.mark(name, index)["frame"]

    def rect(self, name, index=0):
        m = self.mark(name, index)
        return (m["x"], m["y"], m["w"], m["h"])

    def path(self, frame):
        frame = max(0, min(int(frame), self.frames - 1))
        return self.dir / f"{frame:05d}.png"


# --- Cámara ----------------------------------------------------------------------------------------------------------
# Una cámara es una función (u, t) -> (cx, cy, z): el centro en el escritorio de 1280×720 y el zoom (1 = todo).
# u va de 0 a 1 en la toma y t son los segundos desde que empezó.

def ease_in_out(u):
    return 0.5 - 0.5 * math.cos(math.pi * max(0.0, min(1.0, u)))


def ease_out(u, power=3.0):
    u = max(0.0, min(1.0, u))
    return 1 - (1 - u) ** power


def view_of(rect, fill=0.8):
    """La vista que encuadra `rect` (x, y, w, h) ocupando `fill` del ancho o del alto."""
    x, y, w, h = rect
    z = min(fill * DESK_W / max(w, 1), fill * DESK_H / max(h, 1))
    return (x + w / 2, y + h / 2, max(z, 1.0))


def fixed(view, drift=0.0, pan=(0.0, 0.0)):
    """Una vista quieta, con un acercamiento lento (`drift`: cuánto crece el zoom en la toma) y un paneo leve."""
    cx, cy, z = view

    def camera(u, t):
        return (cx + pan[0] * u, cy + pan[1] * u, z * (1 + drift * u))
    return camera


def move(a, b, ease=ease_in_out, start=0.0, end=1.0):
    """De la vista `a` a la `b`, entre `start` y `end` (fracciones de la toma)."""
    def camera(u, t):
        k = ease((u - start) / max(end - start, 1e-6))
        z = math.exp(math.log(a[2]) + (math.log(b[2]) - math.log(a[2])) * k)
        return (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, z)
    return camera


def crash(a, b, frames=4, drift=0.04):
    """Zoom de golpe: de `a` a `b` en `frames` cuadros y después se queda, acercándose apenas."""
    def camera(u, t):
        k = ease_out(t * FPS / frames, 2.5)
        z = math.exp(math.log(a[2]) + (math.log(b[2]) - math.log(a[2])) * k)
        settle = max(0.0, t - frames / FPS)
        return (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, z * (1 + drift * settle))
    return camera


def keys(points):
    """Una cámara por tramos: `points` son pares (segundos, vista), con fundido suave entre cada par."""
    def camera(u, t):
        if t <= points[0][0]:
            return points[0][1]
        for (t0, a), (t1, b) in zip(points, points[1:]):
            if t <= t1:
                k = ease_in_out((t - t0) / max(t1 - t0, 1e-6))
                z = math.exp(math.log(a[2]) + (math.log(b[2]) - math.log(a[2])) * k)
                return (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, z)
        return points[-1][1]
    return camera


FULL = (640.0, 360.0, 1.0)


def clamp_view(cx, cy, z):
    z = max(z, 1.0)
    half_w, half_h = DESK_W / 2 / z, DESK_H / 2 / z
    return (min(max(cx, half_w), DESK_W - half_w), min(max(cy, half_h), DESK_H - half_h), z)


def shake_offset(t, amount, seed):
    """Un temblor de cámara suave (en píxeles del escritorio)."""
    if amount <= 0:
        return 0.0, 0.0
    s = seed * 1.7
    x = math.sin(t * 37.0 + s) * 0.6 + math.sin(t * 61.0 + 2 * s) * 0.4
    y = math.sin(t * 43.0 + 3 * s) * 0.6 + math.sin(t * 71.0 + s) * 0.4
    return x * amount, y * amount


# --- Tomas del guion --------------------------------------------------------------------------------------------------

class Shot:
    """Un tramo del tráiler, de `start` a `start + length` segundos."""
    start = 0.0
    length = 0.0
    glitch_in = 0
    glitch_out = 0
    seed = 0

    def render(self, t, size):
        raise NotImplementedError


class TakeShot(Shot):
    """Un tramo de una toma: desde el cuadro `src` (más `speed` cuadros por cuadro), con la cámara `camera`."""

    def __init__(self, start, length, take, src, camera=None, speed=1.0, shake=0.0, shake_from=0.0, glitch_in=0,
                 glitch_out=0, flash=(), caption=None, audio_db=0.0, audio=True, seed=0, dim=0.0, freeze_after=None):
        self.start, self.length, self.take, self.src = start, length, take, src
        self.camera = camera or fixed(FULL)
        self.speed, self.shake, self.shake_from = speed, shake, shake_from
        self.glitch_in, self.glitch_out, self.flash = glitch_in, glitch_out, flash
        self.caption, self.audio_db, self.audio, self.seed, self.dim = caption, audio_db, audio, seed, dim
        self.freeze_after = freeze_after

    def source_frame(self, t):
        local = t if self.freeze_after is None else min(t, self.freeze_after)
        return self.src + int(round(local * FPS * self.speed))

    def render(self, t, size):
        u = t / self.length if self.length > 0 else 0.0
        cx, cy, z = self.camera(u, t)
        dx, dy = shake_offset(t, self.shake if t >= self.shake_from else 0.0, self.seed)
        cx, cy, z = clamp_view(cx + dx, cy + dy, z)
        image = load_frame(str(self.take.path(self.source_frame(t))))
        half_w, half_h = DESK_W / 2 / z, DESK_H / 2 / z
        box = ((cx - half_w) * SOURCE_SCALE, (cy - half_h) * SOURCE_SCALE,
               (cx + half_w) * SOURCE_SCALE, (cy + half_h) * SOURCE_SCALE)
        resample = Image.LANCZOS if (box[2] - box[0]) > size[0] else Image.BICUBIC
        frame = np.asarray(image.resize(size, resample, box=box), dtype=np.float32)
        if self.dim:
            frame *= (1 - self.dim)
        for at, amount, frames in self.flash:
            k = (t - at) * FPS
            if 0 <= k < frames:
                frame = frame + (255 - frame) * amount * (1 - k / frames)
        return frame


class Card(Shot):
    """Una tarjeta negra con texto que se escribe letra a letra, como el chat."""

    def __init__(self, start, length, lines, color=BONE, size=77, cps=40.0, type_from=0.1, glitch_in=0, glitch_out=0,
                 seed=0, cursor=True, hit_shake=0.0, center=True):
        self.start, self.length, self.lines, self.color, self.size = start, length, lines, color, size
        self.cps, self.type_from, self.glitch_in, self.glitch_out, self.seed = cps, type_from, glitch_in, glitch_out, seed
        self.cursor, self.hit_shake, self.center = cursor, hit_shake, center

    def render(self, t, size):
        frame = vhs_black(size, int(t * 24) + self.seed * 100)
        scale = size[0] / 2560
        font = font_at(int(round(self.size * scale)))
        image = Image.fromarray(frame.astype(np.uint8))
        draw = ImageDraw.Draw(image)
        shown = int(max(0.0, t - self.type_from) * self.cps)
        line_h = int(self.size * scale * 1.45)
        total_h = line_h * len(self.lines)
        y = (size[1] - total_h) // 2
        dx, dy = shake_offset(t, self.hit_shake * max(0.0, 1 - t * 4) * scale * 10, self.seed)
        remaining = shown
        caret = None
        for line in self.lines:
            visible = line[:max(0, remaining)]
            remaining -= len(line)
            full_w = draw.textlength(line, font=font)
            x = (size[0] - full_w) / 2 if self.center else size[0] * 0.12
            if visible:
                draw.text((x + 3 * scale + dx, y + dy), visible, font=font, fill=(90, 20, 20))
                draw.text((x + dx, y + dy), visible, font=font, fill=self.color)
            if remaining <= 0 and caret is None:
                caret = (x + draw.textlength(visible, font=font) + dx, y + dy)
            y += line_h
        if self.cursor and caret is not None and int(t * 2.5) % 2 == 0:
            cw, ch = self.size * scale * 0.55, self.size * scale * 1.0
            draw.rectangle([caret[0] + 4 * scale, caret[1] + 0.1 * ch, caret[0] + 4 * scale + cw, caret[1] + ch],
                           fill=self.color)
        frame = np.asarray(image, dtype=np.float32)
        return chroma(frame, int(2 * scale))


class Black(Shot):
    def __init__(self, start, length):
        self.start, self.length = start, length

    def render(self, t, size):
        return np.zeros((size[1], size[0], 3), dtype=np.float32)


class Title(Shot):
    """El título sobre el cuarto del menú como cinta VHS."""

    def __init__(self, start, length, take, src, text="KALKU", glitches=(0.0, 1.9)):
        self.start, self.length, self.take, self.src, self.text, self.glitches = start, length, take, src, text, glitches
        self.glitch_in = 6
        self.seed = 77

    def render(self, t, size):
        image = load_frame(str(self.take.path(self.src + int(t * FPS))))
        frame = np.asarray(image.resize(size, Image.LANCZOS), dtype=np.float32) * 0.6
        scale = size[0] / 2560
        font = font_at(int(round(330 * scale)))
        canvas = Image.fromarray(frame.astype(np.uint8))
        draw = ImageDraw.Draw(canvas)
        w = draw.textlength(self.text, font=font)
        x, y = (size[0] - w) / 2, size[1] * 0.36
        fade = min(1.0, t / 0.15)
        draw.text((x + 6 * scale, y + 6 * scale), self.text, font=font, fill=(40, 20, 5))
        draw.text((x, y), self.text, font=font, fill=tuple(int(c * fade) for c in AMBER))
        frame = np.asarray(canvas, dtype=np.float32)
        for at in self.glitches[1:]:
            k = (t - at) * FPS
            if 0 <= k < 5:
                frame = glitch(frame, 0.8 * (1 - k / 5), self.seed + int(k), scale)
        fade_out = max(0.0, (t - (self.length - 0.8)) / 0.8)
        return frame * (1 - fade_out)


# --- Imagen ----------------------------------------------------------------------------------------------------------

@lru_cache(maxsize=2)
def load_frame(path):
    return Image.open(path).convert("RGB")


@lru_cache(maxsize=16)
def font_at(size):
    return ImageFont.truetype(str(FONT_PATH), size)


@lru_cache(maxsize=4)
def _vignette(width, height):
    y, x = np.mgrid[0:height, 0:width]
    d = np.sqrt(((x - width / 2) / (width / 2)) ** 2 + ((y - height / 2) / (height / 2)) ** 2)
    return np.clip(1.0 - 0.35 * np.clip(d - 0.55, 0, 1) ** 1.6, 0, 1)[..., None].astype(np.float32)


def vhs_black(size, seed):
    """El negro de la cinta: grano estirado a lo ancho y líneas, muy oscuro."""
    w, h = size
    rng = np.random.default_rng(seed)
    noise = rng.random((h // 4, w // 32)).astype(np.float32)
    noise = np.asarray(Image.fromarray((noise * 255).astype(np.uint8)).resize((w, h), Image.BILINEAR), dtype=np.float32)
    frame = (noise / 255.0) * 14.0
    frame[::4] *= 0.5
    return np.repeat(frame[..., None], 3, axis=2)


def chroma(frame, offset):
    if offset <= 0:
        return frame
    out = frame.copy()
    out[:, offset:, 0] = frame[:, :-offset, 0]
    out[:, :-offset, 2] = frame[:, offset:, 2]
    return out


def glitch(frame, amount, seed, scale=1.0):
    """La imagen se descompone como una cinta: franjas corridas, colores separados y estática."""
    if amount <= 0:
        return frame
    rng = np.random.default_rng(seed)
    out = frame.copy()
    h, w = frame.shape[:2]
    for _ in range(int(6 + amount * 14)):
        y0 = rng.integers(0, h)
        band = int(rng.integers(4, max(6, int(h * 0.08))))
        shift = int(rng.normal(0, amount * 90 * scale))
        out[y0:y0 + band] = np.roll(out[y0:y0 + band], shift, axis=1)
    out = chroma(out, int(amount * 16 * scale))
    noise = rng.random((h // 3, w // 24)).astype(np.float32)
    noise = np.asarray(Image.fromarray((noise * 255).astype(np.uint8)).resize((w, h), Image.NEAREST), dtype=np.float32)
    out = out * (1 - 0.35 * amount) + noise[..., None] * 0.35 * amount
    if rng.random() < amount * 0.6:
        out = np.roll(out, int(rng.integers(-h // 12, h // 12)), axis=0)
    return out


def caption(frame, text, t, scale):
    """Un subtítulo abajo a la izquierda, sobre una franja oscura, que se escribe rápido."""
    shown = text[:int(max(0.0, t - 0.05) * 45)]
    if not shown:
        return frame
    image = Image.fromarray(np.clip(frame, 0, 255).astype(np.uint8))
    draw = ImageDraw.Draw(image, "RGBA")
    font = font_at(int(round(66 * scale)))
    w = draw.textlength(text, font=font)
    x, y = 90 * scale, image.height - 190 * scale
    draw.rectangle([x - 28 * scale, y - 22 * scale, x + w + 28 * scale, y + 88 * scale], fill=(5, 6, 10, 200))
    draw.rectangle([x - 28 * scale, y - 22 * scale, x - 20 * scale, y + 88 * scale], fill=AMBER + (255,))
    draw.text((x, y), shown, font=font, fill=BONE)
    return np.asarray(image, dtype=np.float32)


def finish(frame, n, size):
    """Lo que va en todo el tráiler: viñeta suave y un grano leve."""
    frame = frame * _vignette(size[0], size[1])
    rng = np.random.default_rng(n * 13 + 5)
    grain = rng.normal(0, 3.0, (size[1] // 2, size[0] // 2)).astype(np.float32)
    grain = np.repeat(np.repeat(grain, 2, axis=0), 2, axis=1)
    frame = frame + grain[..., None]
    return np.clip(frame, 0, 255).astype(np.uint8)


# --- Guion -----------------------------------------------------------------------------------------------------------

_PLAN = None


def plan():
    global _PLAN
    if _PLAN is None:
        import edl
        takes = {name: Take(name) for name in sorted(os.listdir(TAKES_DIR)) if (TAKES_DIR / name / "marks.json").exists()}
        _PLAN = edl.build(takes)
    return _PLAN


def render_frame(args):
    n, size = args
    shots = plan()["shots"]
    t = n / FPS
    shot = None
    for candidate in shots:
        if candidate.start <= t < candidate.start + candidate.length:
            shot = candidate
    if shot is None:
        return finish(np.zeros((size[1], size[0], 3), dtype=np.float32), n, size).tobytes()
    local = t - shot.start
    frame = shot.render(local, size)
    scale = size[0] / 2560
    k_in = local * FPS
    if shot.glitch_in and k_in < shot.glitch_in:
        frame = glitch(frame, 1 - k_in / shot.glitch_in, shot.seed * 31 + n, scale)
    k_out = (shot.length - local) * FPS
    if shot.glitch_out and k_out < shot.glitch_out:
        frame = glitch(frame, 1 - k_out / shot.glitch_out, shot.seed * 17 + n, scale)
    text = getattr(shot, "caption", None)
    if text:
        frame = caption(frame, text, local, scale)
    return finish(frame, n, size).tobytes()


# --- Sonido ----------------------------------------------------------------------------------------------------------

def build_audio(total):
    p = plan()
    mix = np.zeros((int((total + 1) * ta.RATE), 2))
    music = np.zeros_like(mix)
    for cue in p["music"]:
        cue(music)
    mix += music
    # El audio de cada toma, bajo su tramo.
    for shot in p["shots"]:
        if not isinstance(shot, TakeShot) or not shot.audio or shot.speed != 1.0:
            continue
        audio = take_audio(shot.take.name)
        a = shot.src / FPS
        piece = audio[int(a * ta.RATE):int((a + shot.length) * ta.RATE)]
        if shot.freeze_after is not None:
            piece = piece[:int(shot.freeze_after * ta.RATE)]
        piece = ta.fades(piece, 0.01, min(0.04, len(piece) / ta.RATE / 2))
        ta.place(mix, piece, shot.start, shot.audio_db)
    for cue in p["sfx"]:
        cue(mix)
    mix = mix[:int(total * ta.RATE)]
    # Sin el retumbo que no se oye (y que solo le quita espacio al limitador).
    mix = np.stack([ta.sl.highpass(mix[:, 0], 30), ta.sl.highpass(mix[:, 1], 30)], axis=1)
    # Silencio total donde el guion lo pide (el negro antes del título).
    for a, b in p.get("mute", []):
        start, end = int(a * ta.RATE), int(b * ta.RATE)
        ramp = int(0.006 * ta.RATE)
        mix[start:start + ramp] *= np.linspace(1, 0, ramp)[:, None]
        mix[start + ramp:end] = 0.0
    return ta.sl.master(mix, -14.0, -1.0)


@lru_cache(maxsize=16)
def take_audio(name):
    return ta.load_stereo(TAKES_DIR / name / "audio.wav")


# --- Principal -------------------------------------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--preview", action="store_true")
    parser.add_argument("--frames", default="")
    parser.add_argument("--audio-only", action="store_true")
    parser.add_argument("--out", default="")
    parser.add_argument("--workers", type=int, default=8)
    args = parser.parse_args()
    size = (1280, 720) if args.preview else (2560, 1440)
    p = plan()
    total = p["length"]
    n_frames = int(round(total * FPS))
    TRAILER_DIR.mkdir(parents=True, exist_ok=True)
    if args.frames:
        out_dir = TRAILER_DIR / "frames_check"
        out_dir.mkdir(exist_ok=True)
        for n in [int(v) for v in args.frames.split(",")]:
            data = render_frame((n, size))
            Image.frombytes("RGB", size, data).save(out_dir / f"f{n:05d}.png")
        print("cuadros en", out_dir)
        return
    audio_path = TRAILER_DIR / "trailer_audio.wav"
    ta.sl.write(audio_path, build_audio(total))
    print("audio:", audio_path)
    if args.audio_only:
        return
    name = args.out or ("kalku_trailer_preview.mp4" if args.preview else "kalku_entrega_5.mp4")
    video_path = TRAILER_DIR / name
    # CRF 20 a 1440p: unos 300 MB, por el grano de cada cuadro; YouTube lo vuelve a comprimir igual.
    crf = "22" if args.preview else "20"
    preset = "veryfast" if args.preview else "medium"
    command = ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{size[0]}x{size[1]}",
               "-r", str(FPS), "-i", "-", "-i", str(audio_path), "-map", "0:v", "-map", "1:a",
               "-c:v", "libx264", "-preset", preset, "-crf", crf, "-pix_fmt", "yuv420p", "-tune", "film",
               "-c:a", "aac", "-b:a", "320k", "-movflags", "+faststart", "-shortest", str(video_path)]
    encoder = subprocess.Popen(command, stdin=subprocess.PIPE)
    # Cada proceso lee cuadros de 3840×2160: con más de 8, 12 GB de memoria no alcanzan y el Pool se cuelga.
    # Por tandas: si los procesos van más rápido que el codificador, los cuadros listos (11 MB cada uno a 1440p) se
    # acumulan en memoria hasta agotarla.
    batch = args.workers * 6
    with Pool(args.workers, maxtasksperchild=200) as pool:
        for start in range(0, n_frames, batch):
            frames = [(n, size) for n in range(start, min(start + batch, n_frames))]
            for data in pool.imap(render_frame, frames, chunksize=2):
                encoder.stdin.write(data)
            print(f"cuadro {min(start + batch, n_frames)}/{n_frames}", flush=True)
    encoder.stdin.close()
    encoder.wait()
    print("video:", video_path)


if __name__ == "__main__":
    # edl.py importa este módulo por su nombre: se corre desde ahí para que las clases sean las mismas.
    import render_trailer
    render_trailer.main()
