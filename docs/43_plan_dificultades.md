# Plan 9.14 — Las dificultades, reguladas (S22, 3-dic)

Benja sintió que Difícil y Extremo estaban algo elevados y pidió regularlos de modo que el aumento de un modo al siguiente tenga sentido y sea claro. Propuso 2 cosas: que la noche 5 no tenga las 2 rondas de Audio Sync, y más tiempo para responder en Difícil y Extremo. Se escribió y se ejecutó en S22 (3-dic), después de que Benja lo aprobara; lo medido está en "Resultado", al final.

## Lo que decidió Benja (3-dic)

1. **Audio Sync de 2 rondas:** en las 5 noches de Extremo y en las noches 4 y 5 de Difícil. Todas las demás noches tienen **1 ronda**, así que la noche 5 de Normal pasa a 1 ronda.
2. **Normal no cambia**, salvo esa ronda de la noche 5.
3. **Extremo baja a 9, 10, 11, 12 y 12 consultas** (hoy, 11, 13, 13, 15 y 15).
4. No hay otras notas de los testers sobre la dificultad.

## 1. Lo que se midió

Con el modelo de equilibrio (`test/balance_model.gd`) se buscó, en cada noche, **cuántos segundos por consulta aguanta**: se sube de a 1 s lo que el jugador dedica a cada consulta hasta que la noche ya no se gana. La noche deja de ganarse si alguna tarea vence, si Trust baja de 30 o si la holgura baja de 1 (no queda tiempo para sincronizar). Ese tope es cuánto le perdona la noche a un jugador más lento.

**El modelo nunca se equivoca** y sincroniza en cuanto tiene tiempo libre. Una persona necesita más margen, así que estos números sirven para comparar las noches, no como tiempos reales.

### Hoy

| Segundos por consulta que aguanta | N1 | N2 | N3 | N4 | N5 |
| --- | --- | --- | --- | --- | --- |
| Normal | 30 | 30 | 29 | 20 | 19 |
| Difícil | 24 | 20 | 17 | 16 | 14 |
| Extremo | 13 | 12 | 13 | 12 | 12 |

- **Extremo no tiene curva:** su noche 1 es tan dura como la 5, y más que Difícil 5. Sus noches 4 y 5 terminan a las 07:20 y 07:34 (unos 9 minutos) y piden 99 y 100 % de batería.
- **Difícil 5 deja 14 s por consulta,** sin nada resaltado. Se pierde en la ola final: 45 s para responder, con Trust en 80, son unos 41 s para 3 pedidos a la vez.
- **De Normal a Difícil el tiempo baja 2 veces:** Difícil quita lo resaltado, que ya obliga a tardar más, y además da menos segundos.

## 2. La regla

Cada modo agrega algo que se puede nombrar, y en cada eje la diferencia entre modos es fija:

| | Normal | Difícil | Extremo |
| --- | --- | --- | --- |
| Lo que agrega | Guiado: resaltado, pista y lugar más seguido | **Sin ayudas:** se lee y se busca en el índice | **Castigos** (Trust ×1,5, un amigo herido), **olas seguidas** y **Audio Sync de 2 rondas** |
| Tiempo para responder | 90, 80, 70, 65, 60 | **Normal − 5** | **Normal − 15** |
| Golpes por minuto de Audio Sync | 90, 95, 105, 115, 125 | **Normal + 5** | **Normal + 10** |
| Rondas de Audio Sync | 1 | 1, y 2 en las noches 4 y 5 | 2 |
| Interferencias | 1, 2, 2, 3, 4 | **Normal + 1** | **Normal + 2** |

Así se explica en una línea: **"Difícil te quita las ayudas y 5 segundos; Extremo te quita 15 segundos y castiga cada error"**.

Más tiempo para responder no regala la noche: pasados 30 s, cada pedido abierto sigue bajando Trust (0,25 por segundo, igual que hoy). Lo que se gana es margen en la ola final de 3 a la vez, que es donde se pierde.

## 3. Los valores

Lo que no está en la tabla no cambia: las consultas de Normal y Difícil, los señuelos, la pista, el lugar, las Manos, la criatura, los screamers, la cuota, las calmas y los castigos de Extremo.

| | N1 | N2 | N3 | N4 | N5 |
| --- | --- | --- | --- | --- | --- |
| **Normal** · rondas de Audio Sync | 1 | 1 | 1 | 1 | 2 → **1** |
| **Difícil** · tiempo para responder | 80 → **85** | 65 → **75** | 55 → **65** | 50 → **60** | 45 → **55** |
| **Difícil** · golpes por minuto | 90 → **95** | 100 | 115 → **110** | 130 → **120** | 145 → **130** |
| **Difícil** · rondas | 1 | 1 | 1 | 2 | 2 |
| **Difícil** · interferencias | 1 → **2** | 3 | 3 | 4 | 6 → **5** |
| **Extremo** · consultas | 11 → **9** | 13 → **10** | 13 → **11** | 15 → **12** | 15 → **12** |
| **Extremo** · tiempo para responder | 45 → **75** | 42 → **65** | 41 → **55** | 40 → **50** | 38 → **45** |
| **Extremo** · golpes por minuto | 115 → **100** | 125 → **105** | 135 → **115** | 145 → **125** | 150 → **135** |
| **Extremo** · rondas | 2 | 2 | 2 | 2 | 2 |
| **Extremo** · interferencias | 4 → **3** | 5 → **4** | 6 → **4** | 7 → **5** | 8 → **6** |

La segunda ronda sigue un 15 % más rápida (`audio_sync_round_speedup`): la más rápida del juego pasa de 172 a 155 golpes por minuto (Extremo 5).

**Propuesta de Claude, que entra si Benja aprueba el plan:** la señal de la noche 1 de Difícil (4,2 a 8,4 s por punto) y de Extremo (3,75 a 7,5 s) baja más rápido que en las otras noches de su modo (4,5 a 9 s). Es un resto de un ajuste del Plan 9.8, cuando la noche 1 duraba hasta las 06:30. Se igualan a 4,5 a 9 s. La de Normal 1 (4,35 a 8,7 s) no se toca, porque Normal no cambia.

## 4. Cómo queda (medido con estos valores)

| Segundos por consulta que aguanta | N1 | N2 | N3 | N4 | N5 |
| --- | --- | --- | --- | --- | --- |
| Normal | 30 | 30 | 29 | 20 | 19 |
| Difícil | 25 | 23 | 20 | 18 | 17 |
| Extremo | 21 | 19 | 17 | 16 | 14 |

- **En cada noche, Normal ≥ Difícil ≥ Extremo,** y dentro de cada modo cada noche aprieta más que la anterior.
- **La noche 1 de un modo queda cerca de la noche 4 del anterior:** Difícil 1 (25) entre Normal 3 y Normal 4; Extremo 1 (21) entre Difícil 3 y Difícil 4.
- **Extremo sigue pidiendo un experto al final** (14 s, lo mismo que hoy pide Difícil 5), pero empieza más amable y crece.

Con la atención de la prueba de equilibrio (12 s por consulta en Normal, 14 en Difícil y 11 en Extremo) y 20 semillas, ninguna tarea vence y Trust no baja de 84. **Difícil 5 sigue siendo la referencia:** holgura de 1,26, igual que hoy.

| | Holgura | Batería | Termina a más tardar |
| --- | --- | --- | --- |
| Difícil 1 a 5 | 3,77 · 2,95 · 2,51 · 1,73 · 1,26 | 10 · 27 · 54 · 60 · 94 % | 04:38 · 05:19 · 05:31 · 05:56 · 06:42 |
| Extremo 1 a 5 | 1,76 · 1,48 · 1,61 · 1,80 · 1,29 | 32 · 57 · 57 · 93 · 95 % | 04:53 · 05:25 · 05:26 · 06:33 · 06:46 |

Las noches de Extremo duran casi una hora del reloj menos, y la batería de sus noches 4 y 5 deja de estar justo en el límite.

## 5. Las tareas

1. **Los datos:** cambiar los 11 `.tres` de la tabla del §3 (`data/nights/hard/` y `extreme/`, más la noche 5 de Normal), y la señal de Difícil 1 y Extremo 1 si se aprueba.
2. **Las pruebas que fijan los valores** (`test/test_balance.gd`):
   - `test_identificacion_por_preguntas` (los tiempos de Difícil);
   - `test_mantenimiento_de_cada_noche` (las interferencias y los golpes por minuto de Difícil);
   - `test_valores_de_normal` (la ronda de la noche 5);
   - `test_valores_de_extremo` (las consultas, los tiempos, las interferencias y los golpes por minuto).

   `test_extremo_es_mas_duro_que_dificil` sigue valiendo con los valores nuevos.
3. **Una prueba nueva de la regla** (`test_balance.gd`): en cada noche, Difícil tiene 5 s menos que Normal y Extremo 15 s menos; los golpes por minuto, +5 y +10; las interferencias, +1 y +2; y las rondas, 1 en Normal, 2 en Difícil 4 y 5 y 2 en todo Extremo. Así, un ajuste futuro tiene que cambiar la regla a propósito.
4. **Una prueba de lo que aguanta cada modo:** todas las noches de Normal se ganan con 19 s por consulta, las de Difícil con 17 y las de Extremo con 14 (sin tareas vencidas, con Trust sobre 30 y con holgura). Es el piso de la tabla del §4.
5. **Una herramienta para medir la tabla del §4:** `test/dump_tolerance.gd` (no es una prueba), para volver a calibrar después.
6. **Correr** `run_tests.gd`, `test_balance.gd` (también en inglés) y la prueba al azar (`tools/play_random.sh 400 12 1`).

## 6. Documentos al cerrar

- **`CLAUDE.md`:** la decisión y la línea de Equilibrio (la nueva prueba y la herramienta).
- **El diseño v2:** la tabla de las noches y la de Extremo.
- **`docs/02` §6:** las tablas de Difícil y Normal.
- **`docs/04`:** un paso nuevo para probar Difícil y Extremo.
- **`resumen.md` y `docs/00_log.md`.**

## 7. Lo que queda para Benja

- Probar Difícil 4 y 5 y Extremo 1 y 5, y decir si el salto entre modos se nota y se siente justo.
- Si los testers siguen perdiendo en la ola final de Difícil, el siguiente ajuste es bajar el descuento de Difícil a 0 s (el mismo tiempo que Normal). Así la única diferencia queda en las ayudas.

## Resultado (ejecutado en S22, 3-dic)

Benja aprobó el plan entero, también la señal de la noche 1 de Difícil y de Extremo.

**Los datos:** 11 noches cambiadas, con los valores del §3 (`data/nights/normal/night_5.tres`, las 5 de `hard/` y las 5 de `extreme/`).

**Lo que aguanta cada noche, con 20 semillas** (`test/dump_tolerance.gd`). Con 8 semillas, como en el §4, salían 1 s más en Normal 3 y 5 y en Extremo 4:

| Segundos por consulta que aguanta | N1 | N2 | N3 | N4 | N5 |
| --- | --- | --- | --- | --- | --- |
| Normal | 30 | 30 | 28 | 20 | 18 |
| Difícil | 25 | 23 | 20 | 18 | 17 |
| Extremo | 21 | 19 | 17 | 15 | 14 |

**Con quien juega bien** (`test/dump_night_lengths.gd`, 20 semillas):

| | Termina en promedio | Holgura | Batería |
| --- | --- | --- | --- |
| Difícil 1 a 5 | 04:31 · 05:06 · 05:19 · 05:40 · 06:32 | 3,94 · 2,95 · 2,51 · 1,73 · 1,26 | 10 · 27 · 54 · 60 · 94 % |
| Extremo 1 a 5 | 04:48 · 05:15 · 05:20 · 06:22 · 06:40 | 1,94 · 1,48 · 1,61 · 1,80 · 1,29 | 32 · 57 · 57 · 93 · 95 % |
| Normal 5 | 06:05 | 1,92 (antes 1,36) | 67 % |

**Las pruebas:**

- En `test_balance.gd`, los valores nuevos de Difícil, Normal y Extremo.
- `test_la_regla_de_las_dificultades`: los 5 y 15 s, los +5 y +10 golpes por minuto, las +1 y +2 interferencias y las rondas.
- `test_lo_que_aguanta_cada_modo`: toda noche se sobrevive con 18 s por consulta en Normal, 17 en Difícil y 14 en Extremo.
- En `test/balance_model.gd`, `survives()` y `tolerance()`, que usan la prueba y la herramienta.

**Lo que se corrió:**

- `run_tests.gd`: 1023 pruebas OK.
- La prueba al azar: 400 noches sin fallas (62 ganadas), más 150 de Difícil (23 ganadas) y 150 de Extremo (12 ganadas), también sin fallas. Ganan pocas porque los estilos torpe, caótico, ausente y saboteador pierden a propósito.

**Los documentos:** `CLAUDE.md` (la decisión y lo que aguanta cada noche en la línea de Equilibrio), el diseño v2 (§5, §14 y el registro del 3 de diciembre), `docs/02` §6, `docs/04` (AP), `resumen.md` y `docs/00_log.md`.
