# Velox

Aplicación de Flutter para aprender y practicar cálculo mental. Reúne 25 métodos
(Arthur Benjamin, matemáticas védicas, Trachtenberg, los trucos más difundidos en
YouTube y un módulo de porcentajes y proporciones para el día a día), cada uno
con su lección, dos ejemplos guiados paso a paso y tres niveles de práctica, y
los mantiene frescos con repasos espaciados, rondas contrarreloj y un
recordatorio diario opcional. Está en español y en inglés.

## Ejecutarla

```bash
flutter pub get
flutter run                 # elige iOS, Android, macOS o Chrome
flutter test                # 257 tests: generadores en los dos idiomas, estado, flujos y pantallas
```

Para obtener capturas de todas las pantallas (claro, oscuro, móvil pequeño e
inglés):

```bash
SHOTS_DIR=/ruta/a/carpeta flutter test test/screenshots_test.dart
```

## Qué contiene

| Módulo | Técnicas |
|---|---|
| 1 · Sumar y restar | De izquierda a derecha · Redondear y compensar · Restar compensando · Complementos a 100 y a 1000 · Restar con complementos |
| 2 · Multiplicar con atajos | Por partes · Por 11 · Por 5, 25 y 50 · Por 9 y por 99 |
| 3 · Cuadrados y parejas | Cuadrados que acaban en 5 · Misma decena con unidades que suman 10 · Números de la misma decena · Cuadrado de cualquier número de dos cifras |
| 4 · Multiplicación avanzada | En cruz (vertical y en cruz) · Método de la base (Nikhilam) |
| 5 · Dividir y comprobar | De izquierda a derecha · Entre 5 y entre 25 · Prueba del nueve |
| 6 · Porcentajes y proporciones | El 10 % y sus combinaciones · Darle la vuelta · Fracciones y porcentajes · ¿Qué porcentaje es? · Descuentos, IVA y propinas · El precio antes del descuento · Regla de tres |

**Lección.** Cada técnica se cuenta en páginas breves: la idea con un ejemplo, la
regla en tres pasos, dos ejemplos guiados, por qué funciona (el álgebra que hay
detrás) y un consejo. Los ejemplos se resuelven en una pizarra que muestra un
paso cada vez, en grande y con su explicación; se puede retroceder o saltar a
cualquier paso, y al final aparece el resumen completo. Las páginas avanzan con
los botones, de modo que ningún paso se salta por accidente.

**Práctica.** Diez ejercicios por nivel con un teclado numérico propio. La
respuesta se valida sola al teclearla; la pista revela el método paso a paso y,
si fallas, aparece la solución completa del ejercicio concreto. Un nivel se supera
con ocho aciertos sin pistas, y cada nivel superado vale una estrella.

**Repaso inteligente.** Cada técnica practicada entra en un sistema Leitner y
vuelve a los 1, 2, 4, 7, 15 y 30 días si se resuelve bien; si cuesta, regresa al
principio. Los repasos mezclan técnicas para obligar a reconocer cuál conviene.

**Prueba de nivel.** Una pregunta de nivel 2 por cada técnica aún no superada,
sin pistas. Si la respuesta es correcta y llega en menos de vez y media el ritmo
fluido de la técnica, esta se da por sabida: deja de proponerse como siguiente
lección, empieza en el nivel 2 y entra en los repasos. Hay un botón «No lo sé»,
y tras dos fallos seguidos en un módulo la prueba pasa al siguiente. Se ofrece
en «Hoy» a quien empieza y siempre está disponible en «Lecciones».

**Contrarreloj.** Uno, dos o tres minutos de dos tipos. «Cuentas»: suma, resta,
multiplicación, división, cuadrados y porcentajes en tres dificultades.
«Técnicas»: ejercicios de las técnicas practicadas o de un módulo concreto, cada
una en el nivel que ya se domina. Hay récord por configuración y, al terminar,
una lista con los ejercicios pasados y los más lentos, resueltos y con sus pasos.

**Recordatorio diario.** Opcional y a la hora que se elija. Se programa para las
dos semanas siguientes y se salta el día en que ya se ha practicado; cada sesión
y cada apertura de la app lo vuelven a programar, así que deja de sonar si la app
no se usa en dos semanas.

**Idiomas.** Español e inglés, según el idioma del dispositivo o el que se elija
en Ajustes. La interfaz se traduce con los ARB de `lib/l10n/`; el contenido de
las lecciones y las soluciones generadas llevan las dos versiones juntas (`T` y
`tr()` en `lib/l10n/lang.dart`). Los números siguen las convenciones de cada
idioma: 4582, 13 225, 46,8 y 15 % en español; 4,582, 46.8, 15% y €6.43 en
inglés.

**Progreso.** Racha, aciertos, precisión, tiempo medio, calendario de actividad
de 16 semanas, evolución de las rondas contrarreloj y el estado de cada técnica con su
próximo repaso.

## Cómo se planteó

El temario sale de 17 transcripciones de vídeos y de la lectura de libros,
artículos y materiales didácticos. `docs/investigacion/FUENTES.md` detalla qué
fuente respalda cada técnica y cómo se comprobó. Las transcripciones de los
vídeos se guardaron en `docs/investigacion/transcripciones/` solo como material
de trabajo: no son nuestras y están excluidas del control de versiones.

- **Brain Station, Mental Math #1** (el vídeo de partida): multiplicar por 11,
  cuadrados acabados en 5 y parejas con la misma decena cuyas unidades suman 10.
  La serie añade la división entre 5, el redondeo en sumas, porcentajes
  intercambiables, la multiplicación en cruz, los cuadrados en tres columnas y el
  método de la base.
- **Arthur Benjamin** (curso *Secrets of Mental Math* y charlas TED): operar de
  izquierda a derecha, complementos a 100 y 1000, convertir restas difíciles en
  sumas fáciles, cuadrados por redondeo y el truco de la cifra que falta, que
  inspira la prueba del nueve.
- **Matemáticas con Juan, Profe Nicolos, alfonsoeducador**: versiones en español
  de los mismos métodos y el esquema 100 + 10(a + b) + ab para los números del
  11 al 19.
- **Matemáticas védicas y Trachtenberg**: Nikhilam, vertical y en cruz, y la regla
  de vecinos para multiplicar por 11.
- **Porcentajes y proporciones**: el método de piezas del 10 % y el 1 % de la
  Open University, las equivalencias entre fracciones y porcentajes (OpenLearn,
  OpenStax), los multiplicadores y el método unitario para porcentajes inversos
  (Maths at Home), las fórmulas del IVA de Banco Santander, el truco viral de
  darle la vuelta al porcentaje (Brain Station, ScienceAlert) y, para la regla
  de tres, el valor unitario y el factor constante de la SEP mexicana junto con
  el análisis didáctico de Obando Zapata (2018).
- **Atajos verificados** en *Fast Arithmetic Tips* (A. Bogomolny, cut-the-knot)
  para × 5, × 25, × 9, × 11 y los cuadrados acabados en 5, y el método de
  cocientes parciales («chunking») para dividir.
- **Investigación educativa** (Rohrer y Hartwig): la práctica espaciada e
  intercalada retiene mejor que la práctica por bloques, de ahí el diseño del
  repaso.

Quedaron fuera el ábaco con los dedos y las raíces cúbicas (piden memorizar tablas
y encajan mejor en otra app) y el cálculo del día de la semana, demasiado
especializado para un primer temario.

Todas las soluciones paso a paso se generan con el propio método y se comprueban
contra el cálculo directo: los tests generan 1500 ejercicios por técnica y nivel
y vuelven a calcular cada resultado a partir del enunciado.

## Estructura

```
lib/
  core/format.dart            números según el idioma (13 225 y 46,8; 13,225 y 46.8)
  l10n/                       ARB de la interfaz (es, en) y textos bilingües
  data/
    models.dart               Technique, Problem, SolutionStep
    curriculum.dart           los seis módulos
    sprint.dart               generador del contrarreloj
    techniques/               una función por método: genera el ejercicio y su
                              solución paso a paso, y verifica ambas
  state/
    app_state.dart            progreso, repetición espaciada, rachas, ajustes
    reminders.dart            planificación y notificaciones locales
    session*.dart             sesiones de práctica y su construcción intercalada
  screens/                    hoy, lecciones, lección, práctica, resultados,
                              contrarreloj, práctica libre, prueba de nivel,
                              progreso, ajustes
  widgets/                    teclado, texto matemático, pasos, gráficos, base
test/                         generadores, estado, flujos completos y capturas
tool/make_icon.py             genera el logo y el icono de notificación
```

## Diseño

- Paleta cálida tipo papel en claro y casi negra en oscuro, con un único acento
  índigo y un tono discreto por módulo.
- Pocas cajas: las listas son filas con separadores finos, las cifras van sueltas
  sobre el fondo y solo se reserva un panel para lo principal de cada pantalla
  (la siguiente lección, la pizarra del ejemplo, la solución).
- Toda la tipografía es Inter, con cifras tabulares en los números. Se distribuye
  con su licencia (SIL Open Font License), visible en Ajustes → Licencias.
- El logo es un signo de multiplicar con tres líneas de velocidad sobre un
  degradado índigo. Se descartó un «×» dentro de un círculo porque se lee como
  el botón de cerrar.
- La rampa del calendario de actividad es de un solo tono y se ha validado
  (claridad monótona y contraste) en ambos temas.
- Pocas dependencias: `shared_preferences` para guardar el progreso y
  `flutter_local_notifications` con `timezone` y `flutter_timezone` para el
  recordatorio. Nada sale del dispositivo.

## Añadir una técnica

1. Escribe en `lib/data/techniques/` una función que reciba los operandos y
   devuelva un `Problem` con su solución paso a paso, con los textos en
   `tr('…', '…')`; llama a `check()` para confirmar que el método llega al
   resultado correcto.
2. Declara la `Technique` con su lección en `T('…', '…')` y su generador de tres
   niveles.
3. Añádela a un módulo en `curriculum.dart`. Los tests la cubren automáticamente.

## Licencia

El código y el contenido de las lecciones se publican con la licencia MIT
(`LICENSE`). La tipografía Inter tiene su propia licencia, la SIL Open Font
License 1.1 (`assets/fonts/OFL.txt`), que la app muestra en Ajustes → Licencias.

Los métodos de cálculo que enseña la app no son de nadie: son ideas y
procedimientos matemáticos. Cada lección cita de dónde se ha tomado, y
`docs/investigacion/FUENTES.md` recoge todas las fuentes.
