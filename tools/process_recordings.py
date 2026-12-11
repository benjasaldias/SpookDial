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

Desde el 10 de diciembre (S22), también los del juego que salen de las grabaciones de Freesound que buscó Benja
(audio/source/freesound/, con sus créditos en audio/source/creditos.md), con las herramientas de
tools/cinematics/cine_sounds.py:

- hand_snap_1.wav y hand_snap_2.wav: los tirones de la Mano, 2 quiebres de hueso (Benja: un par, no muchos, para que
  se reconozca la Mano). La Mano los alterna (audio/sfx/hand_snap.tres).
- audio/music/calm.ogg: la música de las calmas, el zumbido ritual de Matio888, bajo, ecualizado y parejo (Benja: que
  no sature y que no tenga saltos de volumen).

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
from scipy.ndimage import gaussian_filter1d  # noqa: E402

from sound_lib import RATE, compress, fade, limit, load, loop_seamless, loudness, master, pad, reverb, write  # noqa: E402,E501

sys.path.insert(0, str(Path(__file__).resolve().parent / "cinematics"))
import cine_sounds as cine  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SFX = ROOT / "audio" / "sfx"
MUSIC = ROOT / "audio" / "music"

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
    """OGG Vorbis a 44 100 Hz, mono o estéreo: los sonidos largos, que en WAV pesarían mucho."""
    raw = x.astype(np.float32).tobytes()
    channels = 1 if x.ndim == 1 else x.shape[1]
    command = ["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", str(channels), "-i", "-",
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


# --- La Mano (Benja, 10-dic) -----------------------------------------------------------------------------------------

# Los 2 quiebres del apio (segundo en que empieza cada uno): los mismos que el primer y el tercer crujido de la
# levitación de León en la cinemática final, que sube a tirones como la Mano.
HAND_SNAPS = (cine.CELERY_SNAPS[0], cine.CELERY_SNAPS[2])
HAND_LUFS = -26.0  # como el crujido sintetizado de antes: sutil, se oye detrás del cuaderno sin tapar nada


def _hand_snap(snap):
    """Un quiebre del apio que suena a hueso de dedo: sin el retumbo de la grabación, con una copia 5 semitonos más grave
    debajo (más suave que en la cinemática: es una mano, no un cuerpo) y el eco corto del cuarto."""
    x = cine.ff(cine.load(cine.CELERY, snap - 0.01, snap + 0.3), "highpass=f=110:poles=2")
    low = cine.ff(x, "rubberband=pitch=0.7492")
    n = min(len(x), len(low))
    x = fade(x[:n] + 0.35 * low[:n], 0.002, 0.08)
    return master(reverb(pad(x, 0.15), cine.CABIN, 0.12), HAND_LUFS)


def hand_snap_1():
    return _hand_snap(HAND_SNAPS[0])


def hand_snap_2():
    return _hand_snap(HAND_SNAPS[1])


# --- La música de las calmas (Benja, 10-dic) -----------------------------------------------------------------------

# El tramo del zumbido de Matio888: parejo de punta a punta (antes de los 90 s se apagan sus agudos y después tiene
# barridos agudos sueltos, que serían los saltos que Benja no quiere).
CALM_FROM = 10.0
CALM_TO = 88.0
CALM_CROSSFADE = 4.0
CALM_LUFS = -31.0         # bajo: más que el ambiente del cuarto, menos que una ráfaga de viento
CALM_CEILING_DB = -14.0   # ningún pico pasa de aquí
CALM_SWELL_RATIO = 4.0    # cuánto se aplanan sus oleadas lentas (unos 5 dB, después de ecualizar)
CALM_SMOOTHING = 0.25     # en cuánto tiempo se mide la sonoridad que se nivela (segundos de la campana)


def calm():
    """El zumbido ritual de Matio888 (lo eligió Benja). Casi toda su energía son 2 notas graves, 71 y 141 Hz, que a
    poco volumen retumban sin dejar oír lo demás: se bajan, junto con lo que no se oye (bajo 50 Hz) y el brillo de
    arriba, y suben un poco sus armónicos del medio, que son los que se oyen bajito. Sus oleadas se aplanan con un
    nivelador lento, y un limitador le pone techo, así que no tiene saltos. En bucle de 74 s."""
    x = cine.load(cine.RITUAL, CALM_FROM, CALM_TO, channels=2)
    x = cine.ff(x, ",".join([
        "highpass=f=50:poles=2",
        "equalizer=f=141:t=q:w=3:g=-9",
        "equalizer=f=71:t=q:w=2:g=-5",
        "equalizer=f=420:t=q:w=1:g=2",
        "highshelf=f=3000:g=-3",
        "lowpass=f=8000",
    ]))
    # El nivelador: la sonoridad de cada medio segundo (sin retraso: se mira hacia adelante y hacia atrás) se acerca a
    # la mediana, subiendo lo bajo y bajando lo alto, igual en los 2 canales.
    power = gaussian_filter1d((x ** 2).mean(axis=1), CALM_SMOOTHING * RATE)
    envelope = np.sqrt(power + 1e-12)
    ratio = envelope / np.median(envelope)
    gain = np.clip(ratio ** (1.0 / CALM_SWELL_RATIO - 1.0), 0.5, 2.0)
    x = x * gain[:, None]
    x = loop_seamless(x, CALM_CROSSFADE)
    x = cine.finish(x, CALM_LUFS, loop=True)
    return limit(x, CALM_CEILING_DB)


RECORDINGS = {
    "creature_breathing_monster": (creature_breathing_monster, "ogg"),
    "hallucination_door_knock": (hallucination_door_knock, "wav"),
    "hallucination_breath_stinger": (hallucination_breath_stinger, "wav"),
    "hand_snap_1": (hand_snap_1, "wav"),
    "hand_snap_2": (hand_snap_2, "wav"),
    "calm": (calm, "music"),
}


def main(names):
    for name in names or RECORDINGS:
        recipe, extension = RECORDINGS[name]
        sound = recipe()
        path = SFX / f"{name}.{extension}"
        if extension == "music":
            path = MUSIC / f"{name}.ogg"
            write_ogg(path, sound, quality=4)
        elif extension == "ogg":
            write_ogg(path, sound)
        else:
            write(path, sound)
        print(f"{path.relative_to(ROOT)}: {len(sound) / RATE:.2f} s, {loudness(sound):.1f} LUFS")


if __name__ == "__main__":
    main(sys.argv[1:])
