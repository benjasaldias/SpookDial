"""Procesa las grabaciones que dejó Benja en audio/sfx/ para usarlas en el juego (sesión S21x, 27 de noviembre).

Los originales de Benja no se tocan: de cada uno sale un archivo nuevo en audio/sfx/, con su tramo, su ecualización y
su sonoridad (LUFS, ITU-R BS.1770, con picos bajo -1 dBFS), igual que los sonidos de tools/make_sounds.py. Así el
volumen de cada uno se decide aquí y las alucinaciones suenan parejas entre sí.

- creature_breathing_monster.ogg: la respiración de la criatura de la ventana, a partir de la respiración de zombie.
  Más grave (6 semitonos abajo), más lenta (como de pulmones más grandes) y con menos agudos, para que suene menos a
  zombie y más a monstruo (pedido de Benja). Va en bucle: su final empalma con su comienzo.
- hallucination_door_knock.wav: el golpe en la puerta, como una alucinación más (se suma a la lista; decisión de Benja).
- hallucination_breath_stinger.wav: el breath stinger, como una alucinación más (decisión de Benja), recortado a sus
  6 s útiles (después solo queda el eco que se apaga).

Uso, desde la carpeta del proyecto (necesita numpy, scipy y ffmpeg, que están en /usr/bin/python3):
    /usr/bin/python3 tools/process_recordings.py                              # todos
    /usr/bin/python3 tools/process_recordings.py creature_breathing_monster   # solo los que se nombran
Después hay que volver a importar en Godot, con el editor cerrado (CLAUDE.md, "Entorno técnico").
"""
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import numpy as np  # noqa: E402

from sound_lib import RATE, compress, fade, load, loop_seamless, master, write  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SFX = ROOT / "audio" / "sfx"

ZOMBIE = SFX / "freesound_community-zombie-breathing-54693.mp3"
DOOR_KNOCK = SFX / "soundreality-door-knock-175164.mp3"
BREATH_STINGER = SFX / "freesound_community-breath-stinger1-96164.mp3"

# La respiración de la criatura. Cada valor se puede cambiar y volver a correr el script.
MONSTER_SEMITONES = -6.0     # cuánto más grave: -6 es media octava
MONSTER_TEMPO = 0.85         # más lenta: 0,85 dura un 18 % más
MONSTER_HIGH_CUT_DB = -9.0   # cuánto bajan los agudos, sobre 1800 Hz (lo que más suena a zombie)
MONSTER_LOW_BOOST_DB = 4.0   # cuánto suben los graves, bajo 160 Hz (el cuerpo)
MONSTER_LUFS = -20.0         # como la respiración sintetizada de antes
# El tramo de la grabación: los primeros 50 s son parejos; después la respiración se aleja y baja 10 dB.
MONSTER_SECONDS = 50.0
LOOP_CROSSFADE = 1.5


def _ffmpeg_filter(x, chain):
    """Pasa `x` (mono, a RATE) por una cadena de filtros de ffmpeg."""
    raw = x.astype(np.float32).tobytes()
    command = ["ffmpeg", "-v", "error", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-", "-af", chain,
               "-f", "f32le", "-ar", str(RATE), "-"]
    out = subprocess.run(command, input=raw, check=True, capture_output=True).stdout
    return np.frombuffer(out, dtype=np.float32).astype(np.float64)


def write_ogg(path, x, quality=5):
    """OGG Vorbis mono a 44 100 Hz: los sonidos largos, que en WAV pesarían mucho."""
    raw = x.astype(np.float32).tobytes()
    command = ["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-",
               "-c:a", "libvorbis", "-q:a", str(quality), str(path)]
    subprocess.run(command, input=raw, check=True)


def creature_breathing_monster(semitones=MONSTER_SEMITONES, tempo=MONSTER_TEMPO, high_cut_db=MONSTER_HIGH_CUT_DB,
                               low_boost_db=MONSTER_LOW_BOOST_DB):
    """La respiración de zombie, más grave, más lenta y con menos agudos. El formante también baja (no se conserva),
    que es lo que la hace sonar a un cuerpo más grande. Un compresor suave la deja pareja, para que detrás de un panel
    siempre se oiga algo."""
    x = load(ZOMBIE, 0.0, MONSTER_SECONDS + LOOP_CROSSFADE / tempo)
    ratio = 2 ** (semitones / 12)
    chain = ",".join([
        f"rubberband=pitch={ratio:.4f}:tempo={tempo}",
        "highpass=f=40",                                  # el retumbo del micrófono, que no se oye y gasta volumen
        f"lowshelf=f=160:g={low_boost_db}",
        f"highshelf=f=1800:g={high_cut_db}",
        "lowpass=f=4500",
    ])
    y = _ffmpeg_filter(x, chain)
    y = compress(y, -30, 2.5, attack=0.02, release=0.3)
    y = loop_seamless(y, LOOP_CROSSFADE)
    return master(y, MONSTER_LUFS)


def hallucination_door_knock():
    """El golpe en la puerta, a la sonoridad de los golpes en la ventana (-20 LUFS)."""
    return master(fade(load(DOOR_KNOCK, 0.0, 1.85), 0.005, 0.1), -20.0)


def hallucination_breath_stinger():
    """El breath stinger hasta que su eco casi no se oye (6 s), a -22 LUFS, como el susurro y los pasos."""
    return master(fade(load(BREATH_STINGER, 0.0, 6.0), 0.005, 1.0), -22.0)


RECORDINGS = {
    "creature_breathing_monster": (creature_breathing_monster, "ogg"),
    "hallucination_door_knock": (hallucination_door_knock, "wav"),
    "hallucination_breath_stinger": (hallucination_breath_stinger, "wav"),
}


def main(names):
    for name in names or RECORDINGS:
        recipe, extension = RECORDINGS[name]
        sound = recipe()
        path = SFX / f"{name}.{extension}"
        if extension == "ogg":
            write_ogg(path, sound)
        else:
            write(path, sound)
        print(f"{path.relative_to(ROOT)}: {len(sound) / RATE:.2f} s")


if __name__ == "__main__":
    main(sys.argv[1:])
