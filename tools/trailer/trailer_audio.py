"""El sonido del tráiler (S21y, docs/39): los sonidos sintetizados (el pulso, los golpes, el riser, los barridos y los
clics), la música (el coro de Benja reordenado por frases y el soundscape debajo) y la mezcla final.

Todo es estéreo a 44 100 Hz (sound_lib.RATE). Una pista es un arreglo de (muestras, 2).
"""
import subprocess
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import sound_lib as sl  # noqa: E402

RATE = sl.RATE


# --- Lectura y colocación --------------------------------------------------------------------------------------------

def load_stereo(path, start=None, end=None):
    """Lee cualquier archivo que entienda ffmpeg, en estéreo a 44 100 Hz, entre `start` y `end` segundos."""
    command = ["ffmpeg", "-v", "error"]
    if start is not None:
        command += ["-ss", str(start)]
    if end is not None:
        command += ["-to", str(end)]
    command += ["-i", str(path), "-f", "f32le", "-ac", "2", "-ar", str(RATE), "-"]
    data = np.frombuffer(subprocess.run(command, check=True, capture_output=True).stdout, dtype=np.float32)
    return data.astype(np.float64).reshape(-1, 2)


def stereo(x, pan=0.0):
    """Un sonido mono en estéreo, con `pan` de -1 (izquierda) a 1 (derecha), a potencia constante."""
    if x.ndim == 2:
        return x
    angle = (pan + 1) * np.pi / 4
    return np.stack([x * np.cos(angle), x * np.sin(angle)], axis=1) * np.sqrt(2)


def db(value):
    return 10 ** (value / 20)


def place(buffer, sound, at, gain_db=0.0):
    """Suma `sound` (mono o estéreo) en `buffer` desde el segundo `at`, recortando lo que se sale."""
    sound = stereo(sound) * db(gain_db)
    start = int(round(at * RATE))
    if start < 0:
        sound = sound[-start:]
        start = 0
    end = min(start + len(sound), len(buffer))
    if end > start:
        buffer[start:end] += sound[:end - start]


def envelope(length, points):
    """Una curva de ganancia (en dB) por tramos lineales: `points` son pares (segundo, dB)."""
    t = np.arange(length) / RATE
    times, values = zip(*points)
    return db(np.interp(t, times, values))


def fades(x, fade_in=0.0, fade_out=0.0):
    x = x.copy()
    n_in, n_out = int(fade_in * RATE), int(fade_out * RATE)
    if n_in > 0:
        x[:n_in] *= np.sin(np.linspace(0, np.pi / 2, n_in))[:, None] ** 2
    if n_out > 0:
        x[-n_out:] *= np.cos(np.linspace(0, np.pi / 2, n_out))[:, None] ** 2
    return x


# --- Sonidos sintetizados --------------------------------------------------------------------------------------------

def heartbeat(seed=0):
    """Un latido grave, doble (lub-dub): el pulso del acto 2."""
    out = sl.silence(0.6)
    for at, gain, hz in ((0.0, 1.0, 58.0), (0.17, 0.6, 52.0)):
        t = sl.timeline(0.32)
        thump = np.sin(2 * np.pi * np.cumsum(hz + 30 * np.exp(-t / 0.02)) / RATE) * sl.attack_decay(0.32, 0.003, 0.09)
        click = sl.lowpass(sl.white(0.02, seed + int(at * 100)), 900) * sl.attack_decay(0.02, 0.001, 0.006)
        sl.place(out, thump, at, gain)
        sl.place(out, click, at, gain * 0.5)
    return sl.soft_clip(out * 1.4, 1.2)


def tick(seed=0):
    """Un tic seco de reloj, agudo y corto."""
    t = sl.timeline(0.05)
    body = np.sin(2 * np.pi * 2400 * t) * np.exp(-t / 0.006)
    noise = sl.highpass(sl.white(0.05, seed), 3000) * np.exp(-t / 0.004)
    return (body * 0.6 + noise * 0.5)


def braam(seconds=2.6, root=55.0, seed=0):
    """Un golpe grave de tráiler: un acorde de sierras desafinadas que se abre y se apaga, con un sub y un golpe de
    ruido al comienzo."""
    t = sl.timeline(seconds)
    rng = sl.generator(seed)
    out = np.zeros_like(t)
    for ratio, gain in ((1.0, 1.0), (1.5, 0.55), (2.0, 0.5), (2.0 * 1.06, 0.25)):
        for detune in (-0.004, 0.0, 0.005):
            phase = rng.uniform(0, 1)
            freq = root * ratio * (1 + detune)
            saw = 2 * ((freq * t + phase) % 1.0) - 1
            out += saw * gain
    out /= 6
    cutoff = 120 + 1600 * np.exp(-t / 0.35)
    out = sl.moving_resonance(out, cutoff, 0.9) * 0.6 + sl.lowpass(out, 400) * 0.6
    out *= sl.attack_decay(seconds, 0.015, seconds * 0.38)
    sub = np.sin(2 * np.pi * np.cumsum(root * (1 + 0.6 * np.exp(-t / 0.05))) / RATE) * sl.attack_decay(seconds, 0.004, 0.7)
    noise = sl.lowpass(sl.brown(seconds, seed + 7), 600) * sl.attack_decay(seconds, 0.002, 0.08)
    mix = out + sub * 0.9 + noise * 0.7
    mix = sl.soft_clip(mix * 1.6, 1.0)
    return mix / (np.abs(mix).max() + 1e-9)


def boom(seconds=3.5, seed=0):
    """Un golpe que cae (sub drop): para el título."""
    t = sl.timeline(seconds)
    hz = 30 + 60 * np.exp(-t / 0.25)
    sub = np.sin(2 * np.pi * np.cumsum(hz) / RATE) * sl.attack_decay(seconds, 0.003, 1.1)
    hit = sl.lowpass(sl.brown(seconds, seed), 800) * sl.attack_decay(seconds, 0.001, 0.12)
    mix = sl.soft_clip((sub + hit * 0.8) * 1.5, 1.0)
    return mix / (np.abs(mix).max() + 1e-9)


def whoosh(seconds=0.35, rising=True, seed=0):
    """Un barrido de ruido para un zoom de golpe."""
    t = sl.timeline(seconds)
    noise = sl.white(seconds, seed)
    start, end = (400, 5000) if rising else (5000, 400)
    hz = start * (end / start) ** (t / seconds)
    out = sl.moving_resonance(noise, hz, 2.5)
    out *= sl.hump(seconds, 0.85 if rising else 0.15, 1.5)
    return out / (np.abs(out).max() + 1e-9)


def riser(seconds=9.0, seed=0):
    """Una subida de tensión: ruido que se abre, un tono que sube y un trémolo que se acelera."""
    t = sl.timeline(seconds)
    u = t / seconds
    noise = sl.moving_resonance(sl.white(seconds, seed), 200 * (30 ** u), 1.2)
    tone = np.zeros_like(t)
    for ratio in (1.0, 1.5, 2.01):
        hz = 70 * ratio * (4 ** u)
        tone += np.sin(2 * np.pi * np.cumsum(hz) / RATE)
    tremolo = 0.6 + 0.4 * np.sin(2 * np.pi * np.cumsum(2 + 14 * u ** 2) / RATE)
    out = (noise * 0.6 + tone / 3 * 0.5) * tremolo * (u ** 2.2)
    return out / (np.abs(out).max() + 1e-9)


def click(seed=0):
    """El clic del mouse."""
    t = sl.timeline(0.03)
    body = sl.bandpass(sl.white(0.03, seed), 1500, 6000) * np.exp(-t / 0.003)
    return body / (np.abs(body).max() + 1e-9)


def glitch_burst(seconds=0.3, seed=0):
    """Un chasquido de cinta: ruido cortado en trozos, para los glitches de las tarjetas."""
    rng = sl.generator(seed)
    out = sl.bandpass(sl.white(seconds, seed), 800, 7000)
    gate = np.repeat(rng.uniform(0, 1, int(seconds * 60) + 1) > 0.45, int(RATE / 60) + 1)[:len(out)]
    return out * gate * sl.attack_decay(seconds, 0.002, seconds * 0.6)


# --- Música ----------------------------------------------------------------------------------------------------------

def arrange(source, segments, length, crossfade=0.4):
    """Reordena `source` (estéreo) en una pista de `length` segundos: `segments` son tuplas (destino, origen, largo,
    dB), cada una con un fundido cruzado de `crossfade` segundos a cada lado."""
    out = np.zeros((int(length * RATE), 2))
    for target, origin, seconds, gain_db in segments:
        a = max(origin - crossfade, 0.0)
        piece = source[int(a * RATE):int((origin + seconds + crossfade) * RATE)]
        lead = origin - a
        piece = fades(piece, lead, min(crossfade, len(piece) / RATE / 2))
        place(out, piece, target - lead, gain_db)
    return out


def track_with_envelope(track, points):
    return track * envelope(len(track), points)[:, None]
