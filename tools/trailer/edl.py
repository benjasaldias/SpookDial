"""El guion del tráiler de KALKU (S21y, docs/39): qué toma va en cada segundo, con qué cámara y qué texto, y lo que
suena. Para cambiar un corte, se cambia un número y se vuelve a correr render_trailer.py.

Las tomas son las de test/record_trailer.gd; sus marcas (marks.json) dicen en qué cuadro pasa cada cosa y dónde está
en el escritorio de 1280×720. El acto 2 va sobre un pulso de 100 por minuto (un golpe cada 0,6 s), el tempo de Audio
Sync en la noche 2, y el clímax, al doble.
"""
from pathlib import Path

import numpy as np

import trailer_audio as ta
from render_trailer import (AMBER, BONE, FPS, FULL, RED, Black, Card, TakeShot, Title, crash, fixed, keys, move,
                            view_of)

PROJECT = Path(__file__).resolve().parent.parent.parent
SFX = PROJECT / "audio/sfx"
MUSIC = PROJECT / "audio/music"
CHOIR = MUSIC / "tomas_herudek-creepy-female-choir-singing-amp-breathing-247697.mp3"
SOUNDSCAPE = MUSIC / "universfield-dark-horror-soundscape-345814.mp3"

BEAT = 0.6
ACT2 = 13.2
CLIMAX = 46.0
CUT = 54.5
TITLE = 55.5
LENGTH = 60.5


def build(takes):
    shots = []
    sfx = []
    whooshes = []

    def add(shot, whoosh=False):
        shots.append(shot)
        if whoosh:
            whooshes.append(shot.start)
        return shot

    call, room, solve, wrong = takes["call"], takes["room"], takes["solve"], takes["wrong"]
    sync, download, window, hand = takes["sync"], takes["download"], takes["window"], takes["hand"]
    phone, meters, chaos, help_, menu = takes["phone"], takes["meters"], takes["chaos"], takes["help"], takes["menu"]

    # --- Acto 1: la premisa (0–13,2 s) ----------------------------------------------------------------------------
    add(Card(0.0, 3.0, ["Tus 3 amigos graban", "un vlog de terror."], size=99, cps=26, type_from=0.35, glitch_out=3, seed=1))
    line = call.rect("call_line_1")
    add(TakeShot(3.0, 3.3, call, call.frame_of("call_open") - 2,
                 fixed(view_of(line, 0.92), drift=0.18), glitch_in=3, audio_db=2.0, seed=2))
    add(Card(6.3, 2.1, ["Tú los guías.", "Sin salir de tu escritorio."], size=99, cps=30, type_from=0.15, glitch_out=2, seed=3))
    moon = (412.0, 228.0, 3.6)
    add(TakeShot(8.4, 3.6, room, 40, move(moon, (640.0, 380.0, 1.08), start=0.05, end=0.95), audio_db=-2.0, seed=4))
    add(TakeShot(12.0, 0.6, room, 150, fixed((402.0, 638.0, 5.5), drift=0.05), audio_db=-4.0, seed=5))
    entry = solve.rect("entry_leon")
    add(TakeShot(12.6, 0.6, solve, solve.frame_of("alarm") + 4,
                 crash(FULL, view_of(entry, 0.55), frames=4), shake=1.5, seed=6), whoosh=True)

    # --- Acto 2: cómo se juega (13,2–35,4 s), sobre el pulso -----------------------------------------------------------
    first = solve.rect("first_message")
    questions = solve.rect("question")
    t0 = ACT2
    add(TakeShot(t0, 5 * BEAT, solve, solve.frame_of("first_message") - 4,
                 keys([(0.0, view_of(first, 0.95)), (1.9, view_of(first, 0.95)),
                       (2.6, view_of((36, 400, 398, 90), 0.95))]), seed=7))
    add(Card(t0 + 5 * BEAT, BEAT * 1.33, ["PREGUNTA."], size=132, cps=60, type_from=0.0, cursor=False, hit_shake=1,
             seed=8))
    t1 = t0 + 5 * BEAT + BEAT * 1.33
    answers_area = (36, 235, 398, 150)
    add(TakeShot(t1, 1.2, solve, solve.frame_of("clue") - 10, fixed(view_of(answers_area, 0.95), drift=0.08), seed=9))
    name = solve.rect("name")
    add(TakeShot(t1 + 1.2, 1.0, solve, solve.frame_of("name") - 6,
                 keys([(0.0, view_of((36, 384, 398, 40), 0.7)), (0.2, view_of((36, 384, 398, 40), 0.7)),
                       (0.34, view_of(name, 0.95))]), shake=0.8, shake_from=0.2, seed=10), whoosh=False)
    sfx.append(("whoosh", t1 + 1.2 + 0.1))
    t2 = t1 + 2.2
    add(Card(t2, BEAT * 1.33, ["IDENTIFICA."], size=132, cps=60, type_from=0.0, cursor=False, hit_shake=1, seed=11))
    t3 = t2 + BEAT * 1.33
    nb = solve.frame_of("notebook")
    row = solve.rect("rule_row")
    check = solve.rect("check")
    rule_t = (solve.frame_of("rule_row") - (nb - 8)) / FPS
    check_t = (solve.frame_of("check") - (nb - 8)) / FPS
    add(TakeShot(t3, 3.4, solve, nb - 8,
                 keys([(0.0, view_of(name, 0.9)), (0.25, (1040.0, 200.0, 2.0)), (rule_t - 0.5, (1040.0, 470.0, 2.2)),
                       (rule_t, view_of(row, 0.9)), (check_t, view_of((row[0], row[1], 360, row[3]), 0.85)),
                       (3.4, view_of((row[0], row[1], 360, row[3]), 0.95))]), seed=12))
    t4 = t3 + 3.4
    add(Card(t4, BEAT, ["RESPONDE."], size=132, cps=60, type_from=0.0, cursor=False, hit_shake=1, seed=13))
    t5 = t4 + BEAT
    answer = solve.rect("answer")
    reaction = solve.rect("reaction")
    answer_f = solve.frame_of("answer")
    add(TakeShot(t5, 2 * BEAT, solve, answer_f - 14,
                 keys([(0.0, view_of(answer, 0.9)), (0.55, view_of(answer, 0.9)), (0.8, view_of(reaction, 0.95))]),
                 seed=14))
    t6 = t5 + 2 * BEAT
    hurt = wrong.rect("reaction")
    damage = (96.0, 272.0, 276.0, 22.0)  # el aviso "Gonzalo recibió daño: 2/3", bajo la reacción (medido en la toma)
    add(TakeShot(t6, 4 * BEAT, wrong, wrong.frame_of("reaction") + 2,
                 keys([(0.0, view_of(hurt, 0.95)), (1.3, view_of(hurt, 0.95)), (1.45, view_of(damage, 0.9))]),
                 shake=2.5, seed=15), whoosh=False)
    t7 = t6 + 4 * BEAT
    add(Card(t7, 2 * BEAT, ["Si uno muere,", "se acaba la noche."], color=BONE, size=99, cps=45, type_from=0.0,
             glitch_out=2, seed=16))
    t8 = t7 + 2 * BEAT
    static_view = sync.rect("static_message")
    add(TakeShot(t8, 1.4, sync, sync.frame_of("static_message") + 10,
                 keys([(0.0, view_of(static_view, 0.95)), (0.7, view_of(static_view, 0.95)),
                       (0.95, view_of((240, 380, 200, 60), 0.9))]), caption="La señal se cae.", seed=17))
    taps = sync.marks_named("tap")
    mixer = sync.rect("mixer")
    tap_from = taps[0]["frame"] - 12
    add(TakeShot(t8 + 1.4, 2.8, sync, tap_from,
                 keys([(0.0, view_of((mixer[0], mixer[1], mixer[2], mixer[3] * 0.62), 0.95)),
                       (2.8, view_of((mixer[0] + 60, mixer[1] + 20, mixer[2] - 120, mixer[3] * 0.45), 0.95))]),
                 caption="Sincronízala en el mixer.", seed=18))
    t9 = t8 + 4.2
    hold = download.rect("download")
    hold_f = download.frame_of("hold")
    received_f = download.frame_of("received")
    speed = (received_f - hold_f) / (1.0 * FPS)
    add(TakeShot(t9, 1.2, download, hold_f, fixed(view_of((hold[0], hold[1] - 40, hold[2], hold[3] + 60), 0.95)),
                 speed=speed, freeze_after=None, caption="Descarga sus videos.", seed=19))
    t10 = t9 + 1.2
    add(Card(t10, 2 * BEAT, ["Y no estás solo."], color=RED, size=110, cps=40, type_from=0.1, glitch_out=3, seed=20))
    t11 = t10 + 2 * BEAT  # 35,4

    # --- Acto 3: el cuarto (35,4–46 s) ---------------------------------------------------------------------------------
    creature_f = window.frame_of("creature")
    win = (392.0, 240.0, 2.2)
    add(TakeShot(t11, 2.4, window, creature_f - 20, move((400.0, 300.0, 1.5), (392.0, 236.0, 3.0)), audio_db=3.0,
                 seed=21))
    add(TakeShot(t11 + 2.4, 0.9, window, window.frame_of("curtains_closed") - 6, fixed((420.0, 330.0, 1.5), drift=0.05),
                 audio_db=3.0, seed=22))
    add(TakeShot(t11 + 3.3, 0.9, window, window.frame_of("curtains_open") + 2,
                 crash((420.0, 330.0, 1.5), win, frames=5), audio_db=3.0, shake=1.0, seed=23), whoosh=True)
    t12 = t11 + 4.2
    hand_f = hand.frame_of("hand")
    add(TakeShot(t12, 1.6, hand, hand_f + 104, fixed((900.0, 150.0, 2.6), drift=0.15), audio_db=4.0, seed=24))
    flash_f = hand.frame_of("flash")
    add(TakeShot(t12 + 1.6, 1.4, hand, flash_f - 14, fixed((900.0, 300.0, 1.45), drift=0.06),
                 flash=((14 / FPS, 0.85, 8),), audio_db=2.0, seed=25))
    t13 = t12 + 3.0
    phone_f = phone.frame_of("sanity_low")
    screen = view_of(phone.rect("phone"), 0.92)
    add(TakeShot(t13, 1.0, phone, phone_f - 50, fixed(screen, drift=0.06), audio_db=-2.0, seed=26))
    add(TakeShot(t13 + 1.0, 0.8, phone, phone_f + 72, fixed(screen, drift=0.12), glitch_in=4, audio_db=-2.0,
                 shake=1.0, seed=126))
    t14 = t13 + 1.8
    add(TakeShot(t14, CLIMAX - t14, meters, meters.frame_of("connection") - 4, fixed((640.0, 34.0, 3.6), drift=0.05),
                 speed=2.7, caption="Si una llega a 0, pierdes.", seed=27))

    # --- Acto 4: el clímax (46–54,5 s) ---------------------------------------------------------------------------------
    t = CLIMAX
    notebook_view = (1040.0, 330.0, 1.6)
    add(TakeShot(t, 0.6, chaos, chaos.frame_of("ink") - 1, crash((1040.0, 360.0, 1.2), notebook_view, frames=3),
                 shake=2.0, seed=28), whoosh=True)
    add(Card(t + 0.6, 0.6, ["5 NOCHES."], size=132, cps=80, type_from=0.0, cursor=False, hit_shake=1.5, seed=29))
    add(TakeShot(t + 1.2, 0.5, chaos, chaos.frame_of("slam") - 5, fixed((1040.0, 360.0, 1.3)), shake=4.0, shake_from=0.15,
                 seed=30))
    add(TakeShot(t + 1.7, 0.5, chaos, chaos.frame_of("lights") + 2, fixed((640.0, 360.0, 1.1)), seed=31))
    add(Card(t + 2.2, 0.9, ["7 CRIATURAS", "DEL FOLCLORE CHILENO."], size=110, cps=90, type_from=0.0, cursor=False,
             hit_shake=1.5, seed=32))
    add(TakeShot(t + 3.1, 0.5, chaos, chaos.frame_of("jam") + 4, fixed((235.0, 300.0, 1.9)), shake=1.5, seed=33))
    # ¡AYUDA! ¡AYUDA! ¡AYUDA!: cada vez más rápido.
    montage = [("help_0", 0.7), ("help_1", 0.6), ("help_2", 0.55), ("help_3", 0.45), ("eyes", 0.15), ("help_4", 0.4),
               ("hand", 0.15), ("help_5", 0.35), ("bars", 0.15), ("entries", 0.4), ("help_caps", 0.9), ("eyes2", 0.1)]
    at = t + 3.6
    for index, (what, length) in enumerate(montage):
        seed = 40 + index
        if what.startswith("help"):
            rect = help_.rect(what)
            if what == "help_caps":
                # "MATI, MANDA AYUDA POR FAVOR!!": la cuarta línea del mensaje, que se escribe durante el tramo.
                src = help_.frame_of(what) + 44
                target = view_of((40.0, rect[1] + 70.0, 260.0, 26.0), 0.92)
            else:
                # El saludo ("¡Mati, ayuda!!"), que se escribe en los primeros cuadros.
                src = help_.frame_of(what) - 2
                target = view_of((rect[0], rect[1], 300.0, 28.0), 0.95)
            add(TakeShot(at, length, help_, src, crash((target[0], target[1] + 40, target[2] * 0.6), target, frames=3),
                         shake=1.5 + index * 0.25, audio_db=-2.0, seed=seed), whoosh=index < 4 or what == "help_caps")
        elif what == "eyes":
            add(TakeShot(at, length, window, creature_f + 30, fixed((392.0, 229.0, 4.5)), audio=False, seed=seed))
        elif what == "eyes2":
            add(TakeShot(at, length, window, creature_f + 60, fixed((392.0, 229.0, 7.0)), audio=False, glitch_in=3,
                         seed=seed))
        elif what == "hand":
            add(TakeShot(at, length, hand, hand_f + 160, fixed((905.0, 150.0, 3.4)), audio=False, seed=seed))
        elif what == "bars":
            add(TakeShot(at, length, meters, meters.frames - 10, fixed((640.0, 34.0, 4.0)), audio=False, seed=seed))
        elif what == "entries":
            add(TakeShot(at, length, help_, help_.frame_of("entries") + 6, fixed(view_of(help_.rect("entries"), 0.8)),
                         shake=2.0, audio_db=0.0, seed=seed))
        at += length
    assert abs(at - CUT) < 0.05, at

    # --- Final ---------------------------------------------------------------------------------------------------------
    add(Black(CUT, TITLE - CUT))
    add(Title(TITLE, LENGTH - TITLE, menu, menu.frame_of("start") + 10, glitches=(0.0, 2.2)))

    # --- Sonido --------------------------------------------------------------------------------------------------------
    music = [lambda buffer: _choir(buffer), lambda buffer: _soundscape(buffer)]
    effects = []

    def at_time(name, time, gain=0.0, pan=0.0):
        effects.append(lambda buffer, n=name, tm=time, g=gain, p=pan: ta.place(buffer, ta.stereo(_sound(n), p), tm, g))

    # El pulso del acto 2 (hasta "Y no estás solo") y el del clímax, al doble y más fuerte.
    beat_time = ACT2
    while beat_time < t10 - 0.01:
        at_time("heartbeat", beat_time, -12.0)
        at_time("tick", beat_time + BEAT / 2, -24.0, 0.3)
        beat_time += BEAT
    beat_time = CLIMAX
    while beat_time < CUT - 0.05:
        progress = (beat_time - CLIMAX) / (CUT - CLIMAX)
        at_time("heartbeat", beat_time, -11.0 + 5.0 * progress)
        beat_time += BEAT / 2
    # En el cuarto, un latido lento que se acelera hacia el clímax.
    beat_time, gap = 40.2, 1.2
    while beat_time < CLIMAX - 0.3:
        at_time("heartbeat", beat_time, -15.0 + 4.0 * (beat_time - 40.2) / (CLIMAX - 40.2))
        beat_time += gap
        gap = max(0.45, gap * 0.86)
    # El viento de afuera (el del juego), bajo el comienzo y bajo el cuarto.
    effects.append(lambda buffer: ta.place(buffer, ta.fades(_wind(0.0, 12.6), 1.5, 1.0), 0.6, -17.0))
    effects.append(lambda buffer: ta.place(buffer, ta.fades(_wind(1.0, 11.6), 1.0, 0.3), 35.4, -21.0))
    # Golpes en las tarjetas.
    for shot in shots:
        if isinstance(shot, Card):
            big = shot.start >= ACT2
            at_time("glitch_burst", shot.start, -22.0)
            if shot.start in (t10,):
                at_time("wave_stinger", shot.start, -2.0)
            elif big:
                at_time("braam", shot.start, -6.0 if shot.start < CLIMAX else -4.0)
    at_time("braam_low", 3.0, -10.0)
    at_time("braam_low", 8.4, -11.0)
    at_time("hit", 12.6, -6.0)
    for start in whooshes:
        at_time("whoosh", start - 0.12, -16.0)
    for name_, start in sfx:
        at_time(name_, start, -16.0)
    # Los clics del cursor que se ven.
    for shot in shots:
        if isinstance(shot, TakeShot):
            for mark in shot.take.marks_named("click"):
                local = (mark["frame"] - shot.src) / FPS / shot.speed
                if 0 <= local < shot.length:
                    at_time("click", shot.start + local, -20.0)
    # Las alarmas de los amigos en el montaje, y las 3 juntas.
    for index, (friend, delay) in enumerate((("leon", 0.0), ("gonzalo", 0.7), ("agustin", 1.3))):
        at_time(f"alarm_{friend}", t + 3.6 + delay, -6.0, (-0.4, 0.0, 0.4)[index])
    entries_at = t + 3.6 + sum(length for _, length in montage[:9])
    for friend, pan in (("leon", -0.5), ("gonzalo", 0.0), ("agustin", 0.5)):
        at_time(f"alarm_{friend}", entries_at, -5.0, pan)
    # El riser del clímax y el corte, el golpe del título y sus glitches.
    at_time("riser", CLIMAX - 0.5, -8.0)
    at_time("boom", TITLE, -2.0)
    at_time("vhs_clip", TITLE, -10.0)
    at_time("glitch_long", TITLE + 2.2, -16.0)
    at_time("download_done", t9 + 1.0, -14.0)

    return {"shots": shots, "music": music, "sfx": effects, "length": LENGTH, "mute": [(CUT, TITLE)]}


# --- Música ------------------------------------------------------------------------------------------------------------

def _choir(buffer):
    """El coro de Benja, reordenado por sus frases (corta en las respiraciones: 2,5, 16,25 a 18 y 32,5 a 34,25 s), con su
    crecida más fuerte en el clímax y un corte seco antes del título."""
    source = ta.load_stereo(CHOIR)
    track = ta.arrange(source, [
        (0.0, 0.0, 16.25, 0.0),
        (16.25, 18.0, 14.5, 0.0),
        (30.75, 2.5, 14.0, 0.0),
        (44.75, 33.75, CUT - 44.75, 0.0),
    ], LENGTH + 1, crossfade=0.45)
    t10 = 34.2
    track = ta.track_with_envelope(track, [
        (0.0, -3.0), (13.0, -3.0), (13.6, -8.0), (t10 - 0.1, -8.0), (t10, -40.0), (35.4, -40.0), (36.4, -11.0),
        (CLIMAX - 0.5, -11.0), (CLIMAX + 1.0, -5.0), (CUT - 1.0, 1.0), (CUT - 0.02, 1.0), (CUT, -90.0),
        (LENGTH + 1, -90.0)])
    track[int(CUT * ta.RATE):] = 0.0
    tail = ta.load_stereo(CHOIR, 46.0, 53.0)
    tail = ta.fades(tail, 0.05, 2.0)
    ta.place(track, tail, TITLE + 0.2, 6.0)
    buffer += track[:len(buffer)]


def _soundscape(buffer):
    """El soundscape, solo en sus graves, debajo del comienzo y del cuarto."""
    source = ta.load_stereo(SOUNDSCAPE)
    low = np.stack([ta.sl.lowpass(source[:, 0], 420), ta.sl.lowpass(source[:, 1], 420)], axis=1)
    ta.place(buffer, ta.fades(low[:int(13.2 * ta.RATE)], 0.5, 0.6), 0.0, -9.0)
    ta.place(buffer, ta.fades(low[int(20 * ta.RATE):int(30.6 * ta.RATE)], 1.0, 0.8), 35.4, -10.0)


def _wind(start, end):
    return ta.load_stereo(SFX / "dragon-studio-cemetery-wind-467488.mp3", start, end)


# --- Sonidos -----------------------------------------------------------------------------------------------------------

_CACHE = {}


def _sound(name):
    if name in _CACHE:
        return _CACHE[name]
    makers = {
        "heartbeat": lambda: ta.heartbeat(),
        "tick": lambda: ta.tick(),
        "braam": lambda: ta.braam(2.4, 55.0, 3),
        "braam_low": lambda: ta.braam(3.0, 41.2, 5),
        "hit": lambda: ta.braam(1.4, 49.0, 9),
        "boom": lambda: ta.boom(4.0, 2),
        "whoosh": lambda: ta.whoosh(0.32, True, 4),
        "riser": lambda: ta.riser(CUT - CLIMAX + 0.5, 6),
        "click": lambda: ta.click(8),
        "glitch_burst": lambda: ta.glitch_burst(0.25, 10),
        "wave_stinger": lambda: ta.sl.read(SFX / "wave_stinger.wav"),
        "alarm_leon": lambda: ta.sl.read(SFX / "alarm_leon.wav"),
        "alarm_gonzalo": lambda: ta.sl.read(SFX / "alarm_gonzalo.wav"),
        "alarm_agustin": lambda: ta.sl.read(SFX / "alarm_agustin.wav"),
        "download_done": lambda: ta.sl.read(SFX / "request_correct.wav"),
        "vhs_clip": lambda: ta.sl.load(SFX / "freesound_community-vhs-glitch-84951.mp3", 1.0, 1.27),
        "glitch_long": lambda: ta.sl.load(SFX / "soundreality-glitch-effect-3-530928.mp3", 0.0, 1.72),
    }
    sound = makers[name]()
    if sound.ndim == 2:
        sound = sound.mean(axis=1)
    _CACHE[name] = sound
    return sound
