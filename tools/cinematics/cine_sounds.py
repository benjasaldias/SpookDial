"""Los sonidos de la cinemática final hechos con las grabaciones de Freesound que eligió Benja (S22, 10 de diciembre).

Los originales están en audio/source/freesound/ (Godot no los ve) y no se tocan: de cada uno sale el tramo que se usa,
ecualizado, en bucle sin costura si suena de fondo y con su sonoridad (LUFS, ITU-R BS.1770, con picos bajo -1 dBFS),
igual que los provisionales de tools/make_sounds.py, y se escribe en audio/cinematics/ con el nombre del provisional
que reemplaza (o uno nuevo). Cada receta dice de qué grabación sale; los autores y las licencias están en
audio/source/creditos.md.

Uso, desde la carpeta del proyecto (necesita numpy, scipy y ffmpeg, que están en /usr/bin/python3):
    /usr/bin/python3 tools/cinematics/cine_sounds.py              # todos
    /usr/bin/python3 tools/cinematics/cine_sounds.py cine_sea     # solo los que se nombran
Después hay que volver a importar con el Godot de Windows, con el editor cerrado:
    ~/tools/godot-wsl.sh --headless --path "$PWD" --import
"""
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import numpy as np  # noqa: E402
from scipy import signal  # noqa: E402

from sound_lib import RATE, fade, loop_seamless, loudness, master, pad, place, reverb, room_ir, samples, write  # noqa: E402,E501

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "audio" / "source" / "freesound"
WIND = ROOT / "audio" / "sfx" / "dragon-studio-cemetery-wind-467488.mp3"  # el viento de Benja (Pixabay)
CINE = ROOT / "audio" / "cinematics"

# Las salas, como las de make_sounds.py (las mismas semillas), en estéreo para lo que suena de fondo.
CABIN = room_ir(0.7, 0.45, seed=1, damping_hz=5000)
CAVE = room_ir(3.2, 2.8, seed=2, damping_hz=2600, predelay=0.04)
CAVE_WIDE = room_ir(3.2, 2.8, seed=2, damping_hz=2600, predelay=0.04, stereo=True)

# Las grabaciones, por su número de Freesound.
RAIN = 346642          # InspectorJ, lluvia en las ventanas, desde adentro (CC BY 4.0)
SEA = 411509           # felix.blume, olas contra las rocas (CC0)
DRAGON_WING = 483095   # Brsjak, 3 aletazos lentos (CC BY 4.0)
GIANT_WINGS = 572216   # shatterstars, aletazos parejos y graves (CC0)
GLASS_IMPACT = 418194  # deleted_user_3656686, un golpe al vidrio con cuerpo (CC0)
GLASS_SHATTER = 203368  # C_Rogers, vidrio que se rompe (CC0)
SPARKS = 849772        # mikiko850, chispas sueltas y un arco seguido (CC BY 4.0)
ARC_BED = 871766       # harrisonlace, electricidad pareja con un zumbido grave (CC0)
TESLA = 881275         # Qvantor, el arco de una bobina de Tesla (CC0)
CELERY = 574752        # ericnorcross81, apio que se quiebra: 13 quiebres sueltos (CC0)
CRUNCH = 369601        # EvanBoyerman, un hueso que cruje (CC BY 3.0)
SNAPPING = 578874      # samueleunimancer, quiebres seguidos (CC0)
BONES = 621977         # rydra_wong, varios huesos que crujen (CC0)
FLESH = 155973         # MrPokephile, mordiscos de carne (CC0)
SPEED_BOOST = 826627   # Artninja, un golpe atronador que sube (CC BY 4.0)
THUNDER = 243614       # foad, un rayo muy cerca (CC0)
CHOIR = 619558         # szegvari, un coro de hombres en una nota (CC0)
RITUAL = 793490        # Matio888, un zumbido ritual grave (CC BY 4.0)
WITCHES = 505432       # humanfobia, la invocación de las brujas (CC BY-NC 4.0): la música de los créditos
LIGHTNING = 434359     # csengeri, un rayo que cae muy cerca (CC0)
# Las de la versión 8 (Benja, 10-dic).
KEYS = (561697, 561698, 561699)  # MattRuthSound, una tecla mecánica cada una (CC BY 4.0)
RICE = 70099           # julesibulesi, arroz que cae por un embudo (CC BY 4.0): León se hace ceniza
FIRE = 791151          # Zeinel-2-and-Hope-sounds-3, llamas (CC0)
CLOSET_DOOR = 537737   # steeltowngaming, una puerta de clóset que se cierra (CC0)
DOOR_CREAK = 813652    # Wavewire, una puerta de madera que cruje (CC BY 4.0)


def source(number):
    """El original de Freesound con ese número (los nombres empiezan con él; el de los créditos, con "[credits]"), o
    la ruta de otra grabación."""
    if isinstance(number, Path):
        return number
    return next(SOURCE.glob(f"*{number}__*"))


def load(number, start=None, end=None, channels=1):
    """Un tramo del original, a 44 100 Hz, en mono (un vector) o en estéreo (una matriz de 2 columnas)."""
    command = ["ffmpeg", "-v", "error", "-i", str(source(number))]
    if start is not None:
        command += ["-ss", f"{start:.4f}"]
    if end is not None:
        command += ["-t", f"{end - (start or 0.0):.4f}"]
    command += ["-f", "f32le", "-ac", str(channels), "-ar", str(RATE), "-"]
    data = np.frombuffer(subprocess.run(command, check=True, capture_output=True).stdout, dtype=np.float32)
    data = data.astype(np.float64)
    return data if channels == 1 else data.reshape(-1, channels)


def ff(x, chain):
    """Pasa `x` (mono o estéreo) por una cadena de filtros de ffmpeg."""
    channels = 1 if x.ndim == 1 else x.shape[1]
    command = ["ffmpeg", "-v", "error", "-f", "f32le", "-ar", str(RATE), "-ac", str(channels), "-i", "-",
               "-af", chain, "-f", "f32le", "-ar", str(RATE), "-ac", str(channels), "-"]
    out = subprocess.run(command, input=x.astype(np.float32).tobytes(), check=True, capture_output=True).stdout
    data = np.frombuffer(out, dtype=np.float32).astype(np.float64)
    return data if channels == 1 else data.reshape(-1, channels)


def cut(x, start, end):
    return x[samples(start):samples(end)].copy()


def level(x, lufs):
    """Lleva `x` a una sonoridad, sin limitar: para mezclar capas parejas antes de master()."""
    return x * 10 ** ((lufs - loudness(x)) / 20)


def stereo(x):
    return x if x.ndim > 1 else np.stack([x, x], axis=1)


def xfade(a, b, seconds):
    """Une `a` y `b` fundiendo los últimos `seconds` de `a` con los primeros de `b`, con la misma potencia (lo que se
    funde es ruido, como el mar: con la misma amplitud, el empalme se oiría más bajo)."""
    n = samples(seconds)
    t = np.linspace(0, np.pi / 2, n)
    fade_in, fade_out = np.sin(t), np.cos(t)
    if a.ndim > 1:
        fade_in, fade_out = fade_in[:, None], fade_out[:, None]
    middle = a[-n:] * fade_out + b[:n] * fade_in
    return np.concatenate([a[:-n], middle, b[n:]])


def finish(x, lufs, loop=False):
    """Como cine_master() de make_sounds.py: un pasa altos de fase cero en 25 Hz (lo que no se oye gasta volumen), en
    círculo si es un bucle (para que el empalme siga sin costura), y la sonoridad, con los picos bajo -1 dBFS."""
    sos = signal.butter(4, 25, "high", fs=RATE, output="sos")
    if loop:
        n = len(x)
        y = signal.sosfiltfilt(sos, np.concatenate([x, x, x]), axis=0)[n:2 * n]
    else:
        y = fade(signal.sosfiltfilt(sos, x, axis=0), 0.002, 0.002)
    return master(y, lufs)


# --- Escena 1 y 2: la lluvia y el mar ---------------------------------------------------------------------------------

def cine_rain():
    """La lluvia en las ventanas de la cabaña, oída desde adentro. La grabación es muy baja y trae un retumbo grave
    (casi el 80 % de su energía, bajo los 200 Hz, que no es lluvia): se quita, y se aclaran un poco las gotas."""
    x = load(RAIN, 0.3, 31.3, channels=2)
    x = ff(x, "highpass=f=110:poles=2,highpass=f=110:poles=2,equalizer=f=300:t=q:w=1.2:g=-2,"
              "treble=g=2:f=6000")
    return finish(loop_seamless(x, 2.5), -27, loop=True)


# Los 4 reventones del original (en segundos) que arman el mar, en orden: caen en los segundos 3, 11 y 19 de la
# escena 2, justo cuando revienta la espuma, y el cuarto cierra el bucle (vuelve a caer en el 3).
SEA_CRASHES = (430.0, 210.45, 382.8, 575.65)
SEA_GAP = 8.0
SEA_FIRST = 3.0
SEA_JOIN = 1.0


def cine_sea():
    """El mar que revienta abajo, sin verse, de noche: 4 olas grandes del original, unidas durante la resaca, más
    graves y con menos espuma que en la grabación (está abajo del acantilado)."""
    half = SEA_JOIN / 2
    loop = SEA_GAP * 3
    joined = None
    for index, crash in enumerate(SEA_CRASHES):
        # Cada ola, desde un poco antes de armarse hasta su resaca; la última, solo lo que se funde con el comienzo.
        start = crash - SEA_FIRST - (0.0 if index == 0 else half)
        end = crash - SEA_FIRST + (SEA_GAP + half if index < 3 else 1.5 + half)
        chunk = load(SEA, start, end, channels=2)
        joined = chunk if joined is None else xfade(joined, chunk, SEA_JOIN)
    joined = joined[:samples(loop + 1.5)]
    x = ff(joined, "highpass=f=30,lowpass=f=5000:poles=2,bass=g=3:f=120")
    return finish(loop_seamless(x, 1.5), -24, loop=True)


def cine_wind():
    """El viento de Benja en bucle sin corte, para las escenas 2 y 3: su archivo sube desde el silencio en el primer
    segundo y medio y se apaga en el último, así que al repetirse se cortaba casi 1 s cada 12,6 s (desde la v1). Aquí
    va desde que ya sopla hasta antes de que se apague, con sus 2 ráfagas, y el final se funde con el comienzo. Con la
    misma sonoridad del original, para que los volúmenes de la cinemática no cambien."""
    x = load(WIND, 1.7, 10.9, channels=2)
    return finish(loop_seamless(x, 2.0), -13, loop=True)


def cine_neck_crack():
    """León levanta la cabeza (escena 1; Benja, 10-dic: breve y leve): 2 crujidos chicos de huesos, uno tras otro, como
    un cuello que se endereza, sin graves (es un hueso chico) y con el eco corto de la cabaña."""
    x = ff(load(BONES, 0.205, 0.42), "highpass=f=220:poles=2")
    x = reverb(pad(fade(x, 0.002, 0.05), 0.5), CABIN, 0.15)
    return finish(x, -26)


# --- Escena 3: el teclado, las cenizas, las alas, el monitor y la puerta ------------------------------------------------

# Dónde se suelta cada tecla de las grabaciones (después solo queda el resorte que zumba, muy bajo).
KEY_LENGTH = 0.2
TYPING_LOOP = 4.0


def _keys():
    """Las 3 teclas, sin el retumbo del piso de la grabación y a la misma sonoridad."""
    return [level(fade(ff(load(key, 0.0, KEY_LENGTH), "highpass=f=120"), 0.0, 0.04), -24) for key in KEYS]


def cine_typing():
    """Matías escribe en el teclado, en bucle de 4 s: las 3 teclas de MattRuthSound (cada una, una sola tecla que se
    aprieta y se suelta) alternadas sin repetir la misma 2 veces seguidas, a la velocidad de alguien que escribe un
    mensaje: ráfagas de 2 a 7 teclas cada 0,08 a 0,17 s, la barra espaciadora (una tecla más grave y más fuerte) entre
    palabras y alguna pausa para pensar. Cada tecla con su volumen y su altura (hasta ±4 %). Las teclas que se salen
    del bucle vuelven a su comienzo, así que empalma sin costura."""
    keys = _keys()
    rng = np.random.default_rng(1331)
    out = np.zeros(samples(TYPING_LOOP))
    at, last = 0.02, -1
    while at < TYPING_LOOP:
        for _ in range(int(rng.integers(2, 8))):
            choice = int(rng.integers(0, 3))
            if choice == last:
                choice = (choice + 1) % 3
            last = choice
            stretch = rng.uniform(0.96, 1.04)
            key = signal.resample(keys[choice], int(len(keys[choice]) * stretch))
            _place_wrapped(out, key, at, rng.uniform(0.55, 1.0))
            at += rng.uniform(0.08, 0.17)
        # La barra espaciadora: la misma tecla, más grave.
        space = signal.resample(keys[int(rng.integers(0, 3))], int(len(keys[0]) * 1.18))
        _place_wrapped(out, space, at, 1.1)
        at += rng.uniform(0.18, 0.3) + (rng.uniform(0.3, 0.6) if rng.random() < 0.25 else 0.0)
    return finish(reverb(out, CABIN, 0.1), -24, loop=True)


def _place_wrapped(buffer, sound, at, gain=1.0):
    """Como place(), pero en círculo: lo que se sale por el final del bucle vuelve a entrar por su comienzo."""
    start = samples(at) % len(buffer)
    head = min(len(sound), len(buffer) - start)
    buffer[start:start + head] += sound[:head] * gain
    if head < len(sound):
        tail = sound[head:]
        buffer[:len(tail)] += tail * gain


def cine_ash():
    """León se deshace amarrado en su silla (Benja, 10-dic: el arroz es León que se hace ceniza): el arroz que cae por
    un embudo, sin el retumbo del embudo, desde que empieza a deshacerse (0,9 s) hasta que la ceniza termina de caer."""
    x = ff(load(RICE, 0.0, 2.4), "highpass=f=180:poles=2,lowpass=f=10000")
    x = reverb(pad(fade(x, 0.12, 1.2), 0.6), CABIN, 0.2)
    return finish(x, -27)


# La puerta que queda golpeando (escena 3) repite la animación Bang de la puerta (tools/cinematics/art_cabin.py), que
# dura 3,22 s: se cierra de golpe al comenzar, se abre, casi se cierra a los 1,68 s y se vuelve a abrir.
DOOR_LOOP = 3.22
DOOR_SLAM = 0.0
DOOR_KNOCK = 1.68
# Lo que se mueve: cuando la puerta se abre y cuando vuelve a abrirse.
DOOR_SWINGS = ((0.85, 0.0, 0.8), (2.72, 0.95, 1.5))
# Dónde golpea la puerta del clóset en su grabación.
CLOSET_HIT = 0.425


def cine_door_bang():
    """La puerta que queda golpeando con el viento (Benja, 10-dic: la puerta del clóset que se cierra), en bucle con la
    animación: el portazo cuando se cierra del todo y un golpe más suave, un poco más agudo, cuando casi se cierra. Lo
    que suena antes del golpe (la puerta que viene) entra por el final del bucle."""
    door = ff(load(CLOSET_DOOR, CLOSET_HIT - 0.12, CLOSET_HIT + 0.9), "highpass=f=45")
    door = fade(door, 0.03, 0.2)
    out = np.zeros(samples(DOOR_LOOP))
    _place_wrapped(out, door, DOOR_SLAM - 0.12)
    knock = ff(door, "rubberband=pitch=1.06")
    _place_wrapped(out, knock, DOOR_KNOCK - 0.12, 10 ** (-8 / 20))
    return finish(_wrapped_reverb(out, CABIN, 0.3), -21, loop=True)


def cine_door_creak():
    """Las bisagras de esa puerta, bajas, en bucle con ella (Benja, 10-dic): crujen cuando se abre y cuando vuelve a
    abrirse."""
    creak = ff(load(DOOR_CREAK, 0.0, 1.6), "highpass=f=90")
    out = np.zeros(samples(DOOR_LOOP))
    for at, start, end in DOOR_SWINGS:
        _place_wrapped(out, fade(cut(creak, start, end), 0.06, 0.15), at)
    return finish(_wrapped_reverb(out, CABIN, 0.3), -30, loop=True)


def _wrapped_reverb(x, ir, wet):
    """La reverberación de un bucle: la cola que se sale del final vuelve a entrar por el comienzo."""
    tail = len(ir)
    long = reverb(np.concatenate([x, np.zeros(tail)]), ir, wet)
    out = long[:len(x)].copy()
    out[:tail] += long[len(x):len(x) + tail][:len(out)]
    return out



def cine_wings():
    """La sombra de León abre las alas: el primer aletazo lento del dragón, 3 semitonos más grave y más lento, como
    algo grande que se despliega en la pared."""
    x = load(DRAGON_WING, 0.06, 0.8)
    x = ff(x, "rubberband=pitch=0.8409:tempo=0.8,lowpass=f=6000")
    x = reverb(pad(fade(x, 0.02, 0.25), 0.6), CABIN, 0.35)
    return finish(x, -24)


def cine_wings_roof():
    """Un roce en el techo, en lo oscuro: 2 aletazos de las alas gigantes, apagados, como detrás de las vigas."""
    x = load(GIANT_WINGS, 1.0, 1.95)
    x = ff(x, "lowpass=f=1200:poles=2,highpass=f=50")
    x = reverb(pad(fade(x, 0.03, 0.3), 0.6), CABIN, 0.5)
    return finish(x, -30)


def cine_wings_fall():
    """El Piuchén se deja caer desde el techo: un aletazo gigante y el roce del dragón, que se apagan justo antes del
    golpe al monitor (0,65 s después)."""
    flap = level(load(GIANT_WINGS, 2.05, 2.5), -20)
    whoosh = level(ff(load(DRAGON_WING, 0.8, 1.35), "rubberband=pitch=0.8909"), -20)
    out = np.zeros(samples(0.75))
    place(out, fade(whoosh, 0.03, 0.15), 0.0, 0.8)
    place(out, fade(flap, 0.005, 0.12), 0.08)
    out = reverb(pad(fade(out, 0.0, 0.12), 0.4), CABIN, 0.3)
    return finish(out, -22)


def cine_pc_hit():
    """El golpe al monitor: el golpe al vidrio (con su cuerpo grave, el escritorio) y, 12 ms después, los trozos del
    vidrio que se rompe."""
    impact = level(ff(load(GLASS_IMPACT, 0.0, 0.65), "bass=g=4:f=100"), -14)
    shatter = level(load(GLASS_SHATTER, 0.0, 0.83), -14)
    out = np.zeros(samples(1.4))
    place(out, impact, 0.0)
    place(out, shatter, 0.012, 10 ** (-3 / 20))
    return finish(reverb(fade(out, 0.0, 0.2), CABIN, 0.25), -14)


def cine_sparks():
    """Las chispas del monitor roto: un chasquido con el golpe, un arco que zumbea y se corta en seco cuando la pantalla
    muere (0,5 s después del golpe), y 2 chispas sueltas en lo negro. El zumbido grave sale de la cama eléctrica."""
    sparks = load(SPARKS)
    hum = level(ff(load(ARC_BED, 1.0, 1.5), "lowpass=f=400:poles=2"), -24)
    arc = level(cut(sparks, 3.2, 3.64), -22)
    out = np.zeros(samples(1.4))
    place(out, fade(cut(sparks, 0.0, 0.16), 0.0, 0.02), 0.0)
    place(out, fade(arc + hum[:len(arc)], 0.02, 0.006), 0.06)
    place(out, fade(cut(sparks, 1.25, 1.39), 0.0, 0.02), 0.62)
    place(out, fade(cut(sparks, 1.965, 2.12), 0.0, 0.02), 0.98, 0.6)
    return finish(reverb(out, CABIN, 0.15), -20)


# --- El fuego: las velas y el altar (Benja, 10-dic) ------------------------------------------------------------------

# Las llamas de la grabación: de 0,1 a 1,9 s, el soplo grave de las llamas con chasquidos; después casi nada, salvo
# unos chasquidos sueltos. La grabación es muy baja (-61 LUFS): se sube a una sonoridad de trabajo antes de mezclar.
FLAMES = (0.1, 1.9)
# Los chasquidos sueltos (desde, hasta).
FIRE_POPS = ((0.72, 0.8), (0.99, 1.05), (1.22, 1.3), (2.92, 3.0), (3.1, 3.17))


def _fire():
    return level(ff(load(FIRE), "highpass=f=50,lowpass=f=10000"), -30)


def cine_candle():
    """Una vela del túnel que se enciende sola (escena 4): un chasquido y el soplo de la llama que prende, que dura
    menos que lo que tarda en encenderse la vela siguiente (0,75 s)."""
    fire = _fire()
    out = np.zeros(samples(0.75))
    place(out, fade(cut(fire, *FIRE_POPS[4]), 0.001, 0.02), 0.0)
    place(out, fade(cut(fire, 0.15, 0.85), 0.04, 0.3), 0.03)
    return finish(reverb(pad(out, 0.6), CAVE, 0.3), -26)


def cine_candle_out():
    """La vela de la cabaña se apaga sola (escena 3): la llama que chisporrotea y se muere, un poco más grave."""
    x = ff(cut(_fire(), 0.95, 1.75), "rubberband=pitch=0.9")
    return finish(reverb(pad(fade(x, 0.005, 0.55), 0.5), CABIN, 0.2), -28)


def cine_fire():
    """El fuego del altar, en bucle de 8 s (escena 5). La grabación dura 4 s y el fuego de verdad no se repite: el
    bucle se teje con trozos de 0,5 a 0,9 s de sus llamas, tomados al azar (siempre los mismos: la semilla es fija),
    con ventanas que se solapan a la mitad para que el soplo no se corte, y sus chasquidos sueltos repartidos encima."""
    fire = _fire()
    rng = np.random.default_rng(11)
    seconds, crossfade = 9.0, 1.0
    out = np.zeros(samples(seconds))
    at = 0.0
    while at < seconds:
        length = rng.uniform(0.5, 0.9)
        start = rng.uniform(FLAMES[0], FLAMES[1] - length)
        grain = cut(fire, start, start + length)
        place(out, grain * np.hanning(len(grain)), at, rng.uniform(0.75, 1.0))
        at += length / 2
    for _ in range(16):
        start, end = FIRE_POPS[int(rng.integers(0, len(FIRE_POPS)))]
        place(out, fade(cut(fire, start, end), 0.001, 0.02), rng.uniform(0.0, seconds - 0.1),
              10 ** (rng.uniform(-9, 0) / 20))
    out = reverb(out, CAVE, 0.3)
    return finish(loop_seamless(out, crossfade), -26, loop=True)


# --- Escena 5: los crujidos de la levitación ---------------------------------------------------------------------------

# Los quiebres del apio que suenan a hueso (segundo en que empieza cada uno): los tirones con la cara tranquila.
CELERY_SNAPS = (0.36, 1.255, 3.92, 7.075)


def _creak(snap):
    """Un quiebre del apio con su cuerpo: sin el retumbo del piso de la grabación, con una copia 5 semitonos más grave
    debajo (que suene a hueso, no a verdura) y el eco del salón."""
    x = load(CELERY, snap - 0.01, snap + 0.32)
    x = ff(x, "highpass=f=90:poles=2")
    low = ff(x, "rubberband=pitch=0.7492")
    n = min(len(x), len(low))
    x = fade(x[:n] + 0.5 * low[:n], 0.002, 0.08)
    return finish(reverb(pad(x, 1.2), CAVE, 0.25), -21)


def cine_creak_1():
    return _creak(CELERY_SNAPS[0])


def cine_creak_2():
    return _creak(CELERY_SNAPS[1])


def cine_creak_3():
    return _creak(CELERY_SNAPS[2])


def cine_creak_4():
    return _creak(CELERY_SNAPS[3])


def _crack(layers):
    """Un crujido de los tirones con la cara asustada: más violento, con varias capas (huesos, carne), y el eco del
    salón. `layers` son (sonido, segundo, dB)."""
    length = max(at + len(sound) / RATE for sound, at, _ in layers)
    out = np.zeros(samples(length))
    for sound, at, gain_db in layers:
        place(out, fade(level(ff(sound, "highpass=f=70"), -20), 0.002, 0.04), at, 10 ** (gain_db / 20))
    return finish(reverb(pad(out, 1.4), CAVE, 0.3), -19)


def cine_crack_1():
    """El hueso que cruje, con un mordisco de carne debajo."""
    return _crack([(load(CRUNCH, 0.17, 0.64), 0.0, 0.0), (load(FLESH, 9.32, 9.75), 0.0, -7.0)])


def cine_crack_2():
    """Quiebres seguidos, como dedos que se tuercen."""
    return _crack([(load(SNAPPING, 0.02, 0.62), 0.0, 0.0)])


def cine_crack_3():
    """Varios huesos que crujen a la vez."""
    return _crack([(load(BONES, 0.03, 0.6), 0.0, 0.0)])


def cine_crack_4():
    """Un quiebre del apio y un crujido de huesos encima, con carne."""
    return _crack([(load(CELERY, 4.66, 4.98), 0.0, 0.0), (load(BONES, 0.8, 1.15), 0.05, -3.0),
                   (load(FLESH, 4.83, 5.2), 0.0, -8.0)])


# --- Escena 5: la tormenta roja y el estallido ---------------------------------------------------------------------

def cine_crackle():
    """La tormenta roja, en bucle: la cama eléctrica pareja (con su zumbido grave) y arcos sueltos de la bobina de
    Tesla encima, repartidos al azar (siempre los mismos: la semilla es fija) de un lado y del otro, con el eco del
    salón."""
    bed = level(load(ARC_BED, 0.3, 8.8, channels=2), -18)
    arcs = level(load(TESLA, 0.0, 2.45, channels=2), -18)
    rng = np.random.default_rng(7)
    out = bed.copy()
    for _ in range(12):
        start = rng.uniform(0.0, 2.1)
        seconds = rng.uniform(0.12, 0.35)
        piece = fade(cut(arcs, start, start + seconds), 0.004, 0.05)
        side = rng.uniform(0.3, 1.0)
        piece = piece * (np.array([side, 1.0]) if rng.random() < 0.5 else np.array([1.0, side]))
        place(out, piece, rng.uniform(0.0, 7.2), 10 ** (rng.uniform(-6, 0) / 20))
    out = reverb(out, CAVE_WIDE, 0.2)
    return finish(loop_seamless(out, 1.0), -18, loop=True)


# Los rayos, uno por uno (Benja, 10-dic: que se oigan los rayos que salen de León, los chicos breves y bajos y los
# grandes intensos). CineStormSound elige uno de cada tipo según el largo de cada rayo que nace, y los alterna.
# Los chispazos (rayos chicos): arcos sueltos de la bobina de Tesla (uno, 2 o 3 seguidos) y un chispazo.
ZAPS = ((TESLA, 0.035, 0.115), (TESLA, 0.23, 0.33), (SPARKS, 0.0, 0.09), (TESLA, 1.76, 1.91))
# Los chasquidos (rayos medianos): el primer desgarro de los 2 rayos de verdad, sin su trueno.
BOLTS = ((LIGHTNING, 2.02, 2.6), (LIGHTNING, 3.14, 3.6), (THUNDER, 7.4, 7.95))
# Los truenos (rayos grandes): los 2 rayos enteros, con el comienzo del retumbo.
THUNDERS = ((THUNDER, 7.38, 10.8), (LIGHTNING, 2.0, 5.6))


def _zap(index):
    """Un chispazo: muy corto, sin graves, con un poco del eco del salón."""
    number, start, end = ZAPS[index]
    x = fade(ff(load(number, start, end), "highpass=f=250:poles=2"), 0.001, 0.03)
    return finish(reverb(pad(x, 0.5), CAVE, 0.15), -22)


def _bolt(index):
    """Un chasquido de rayo: el desgarro de un rayo de verdad, con poco trueno, y un chispazo encima al comienzo, que
    lo hace sonar a electricidad."""
    number, start, end = BOLTS[index]
    crack = level(ff(load(number, start, end), "highpass=f=90"), -18)
    spark = level(ff(load(SPARKS, 0.62, 0.7), "highpass=f=300"), -18)
    out = fade(crack, 0.002, 0.25)
    place(out, fade(spark, 0.001, 0.03), 0.0, 10 ** (-8 / 20))
    return finish(reverb(pad(out, 0.8), CAVE, 0.25), -20)


def _thunder(index):
    """Un trueno: el rayo entero, con su golpe y el comienzo del retumbo que llena el salón, en estéreo."""
    number, start, end = THUNDERS[index]
    x = ff(load(number, start, end, channels=2), "highpass=f=30")
    x = fade(x, 0.003, 1.6)
    return finish(reverb(np.concatenate([x, np.zeros((samples(1.0), 2))]), CAVE_WIDE, 0.25), -17)


def cine_burst():
    """Los rayos estallan: el golpe atronador de Artninja sube durante 0,45 s y revienta justo cuando estalla la
    tormenta, con el chasquido de un rayo de verdad encima (foad). La cinemática lo corta a los 0,3 s del golpe."""
    rise = level(load(SPEED_BOOST, 0.05, 3.2, channels=2), -16)
    thunder = level(load(THUNDER, 7.38, 9.8, channels=2), -14)
    out = np.zeros((samples(2.6), 2))
    place(out, rise, 0.0)
    place(out, fade(thunder, 0.004, 0.6), 0.41)
    return finish(fade(out, 0.0, 0.4), -16)


# --- El canto de los brujos y la música de los créditos -------------------------------------------------------------

# Un solo acorde del coro: a los 36 s del original cambia.
CHOIR_START = 2.0
CHOIR_END = 35.5


def _choir():
    return load(CHOIR, CHOIR_START, CHOIR_END, channels=2)


def cine_chant():
    """El canto de los brujos: muchas voces graves en una sola nota, que respiran, en bucle."""
    return finish(loop_seamless(_choir(), 3.0), -20, loop=True)


def cine_chant_low():
    """El canto cambia de nota, más grave (guion): el mismo coro, 3 semitonos abajo sin que las voces cambien de
    cuerpo, con el zumbido ritual de Matio888 debajo, que le da peso."""
    choir = level(ff(_choir(), "rubberband=pitch=0.8409:formant=preserved"), -20)
    drone = level(load(RITUAL, 30.0, 30.0 + CHOIR_END - CHOIR_START, channels=2), -20)
    n = min(len(choir), len(drone))
    x = choir[:n] + drone[:n] * 10 ** (-9 / 20)
    return finish(loop_seamless(x, 3.0), -19, loop=True)


def cine_chant_far():
    """El canto, al fondo del túnel: sin agudos y con el eco largo de la cueva."""
    x = ff(_choir(), "lowpass=f=700:poles=2,lowpass=f=900")
    x = reverb(x, CAVE_WIDE, 0.9, 0.5)
    return finish(loop_seamless(x, 3.0), -30, loop=True)


def cine_credits_music():
    """La música de los créditos (la eligió Benja): la invocación de humanfobia desde su comienzo, que son unos 15 s
    de zumbido grave (el guion pide "silencio, apenas un zumbido grave") antes de que entre la percusión. Dura lo que
    los créditos; la cinemática la apaga con el último crédito."""
    x = load(WITCHES, 0.0, 48.0, channels=2)
    return finish(fade(x, 1.5, 0.5), -20)


SOUNDS = {
    "cine_rain": cine_rain,
    "cine_sea": cine_sea,
    "cine_wind": cine_wind,
    "cine_neck_crack": cine_neck_crack,
    "cine_typing": cine_typing,
    "cine_ash": cine_ash,
    "cine_door_bang": cine_door_bang,
    "cine_door_creak": cine_door_creak,
    "cine_candle": cine_candle,
    "cine_candle_out": cine_candle_out,
    "cine_fire": cine_fire,
    "cine_wings": cine_wings,
    "cine_wings_roof": cine_wings_roof,
    "cine_wings_fall": cine_wings_fall,
    "cine_pc_hit": cine_pc_hit,
    "cine_sparks": cine_sparks,
    "cine_creak_1": cine_creak_1,
    "cine_creak_2": cine_creak_2,
    "cine_creak_3": cine_creak_3,
    "cine_creak_4": cine_creak_4,
    "cine_crack_1": cine_crack_1,
    "cine_crack_2": cine_crack_2,
    "cine_crack_3": cine_crack_3,
    "cine_crack_4": cine_crack_4,
    "cine_crackle": cine_crackle,
    **{f"cine_zap_{index + 1}": (lambda i=index: _zap(i)) for index in range(len(ZAPS))},
    **{f"cine_bolt_{index + 1}": (lambda i=index: _bolt(i)) for index in range(len(BOLTS))},
    **{f"cine_thunder_{index + 1}": (lambda i=index: _thunder(i)) for index in range(len(THUNDERS))},
    "cine_burst": cine_burst,
    "cine_chant": cine_chant,
    "cine_chant_low": cine_chant_low,
    "cine_chant_far": cine_chant_far,
    "cine_credits_music": cine_credits_music,
}


def main(names):
    for name in names or SOUNDS:
        sound = SOUNDS[name]()
        write(CINE / f"{name}.wav", sound)
        channels = "estéreo" if sound.ndim > 1 else "mono"
        print(f"audio/cinematics/{name}.wav: {len(sound) / RATE:.2f} s, {channels}, {loudness(sound):.1f} LUFS")


if __name__ == "__main__":
    main(sys.argv[1:])
