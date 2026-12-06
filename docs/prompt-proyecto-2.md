# Prompts del Proyecto 2

Secuencia de prompts suministrados al asistente. El enunciado del Proyecto 2 la exige: «La secuencia
de prompts suministrados, ya sea para programar o para corregir el resultado de la programación».

## Cómo se armó este archivo

- Los prompts están **textuales**, copiados de los registros de los chats con el asistente, sin
  corregir ortografía ni muletillas. Gran parte se dictó por voz, por eso suenan hablados.
- Fechas y horas en UTC-6 (Costa Rica).
- Los mensajes marcados **automático** no los escribió el autor: los genera el editor (botón
  «Build» de un plan, o aviso de que terminó una tarea). Se dejan para que la secuencia esté completa.
- Las respuestas del asistente no se incluyen, solo un renglón de **Resultado** por prompt.
- Cubre este chat y el chat anterior del repo, donde se pidió el prompt grande. Los prompts del
  Proyecto 1 están en [`prompts-proyecto-1.md`](prompts-proyecto-1.md).
- Los planes que se ejecutaron con «Implement the plan» (prompt 8 aquí y prompt 8 del P1) están
  copiados textuales en [`planes/`](planes/); el plan del P2 está en su estado final, con las
  tareas marcadas como completadas.
- Los prompts se agregan al cerrar cada turno, porque el editor guarda el registro del chat al
  terminar el turno. El último turno que falte en el registro se agrega en el siguiente.

## Índice

| # | Fecha | Tipo | Resumen |
|---|---|---|---|
| 1 | 17 nov, 11:10 | generar prompt | Pide un prompt con todo el contexto para otro chatbot |
| 2 | 17 nov, 11:11 | corregir | Debe hacerse en este mismo repo, no en otro |
| 3 | 17 nov, 11:13 | programar | Especificación completa del P2 (el prompt grande) |
| 4 | 30 nov, 21:44 | corregir | Llegó el enunciado oficial; revisar todo y decidir sobre repos |
| 5 | 30 nov, 21:45 | programar | Agregar un harness TDD como el de Ankar |
| 6 | 30 nov, 21:45 | decisión | Repetir las preguntas de decisión |
| 7 | 30 nov, 21:56 | automático | Aviso de tarea terminada |
| 8 | 30 nov, 22:01 | programar | Ejecutar el plan (botón Build) |
| 9 | 30 nov, 22:47 | consulta | Racket frente a Scheme |
| 10 | 30 nov, 22:49 | documentar | Cómo ver tokens y costo |
| 11 | 30 nov, 22:57 | documentar | CSV de uso para la nota técnica |
| 12 | 30 nov, 23:02 | documentar | Estimar solo este chat, por lo bajo |
| 13 | 30 nov, 23:05 | documentar | Tipo de cambio y plan para el costo en colones |
| 14 | 30 nov, 23:11 | operar | Commit, push, reporte al grupo, skills y revisión crítica |
| 15 | 30 nov, 23:15 | documentar | Recuperar todos los prompts y guardarlos |
| 16 | 30 nov, 23:21 | operar | Confirmación («si») para subir el commit |
| 17 | 30 nov, 23:21 | revisar | Revisión crítica de solo lectura, en otro chat |
| 18 | 30 nov, 23:36 | corregir | Informe de la revisión crítica, pegado completo |
| 19 | 30 nov, después de 23:36 | decidir | Respuestas del formulario (interfaz y orden) |
| 20 | 1 dic, 00:13 | documentar | Costo del plan, CSV nuevo, borrar el .docx, subir todo |
| 21 | 1 dic, 00:32 | verificar | Ejecutar el Proyecto 1, tipo de cambio y separar el uso de este chat |
| 22 | 4 dic | verificar | Verificación a fondo de P1 y P2 contra el enunciado, sin commits (Claude Code) |
| 23 | 4 dic | operar | Instalar los compiladores y correr el gate (Claude Code) |
| 24 | 4 dic | corregir | Comillas en `tests/paridad.ps1` para rutas con espacios (Claude Code) |
| 25 | 5 dic | corregir | Política de redondeo común en Haskell y Racket y bloque Markdown del prompt 18 (Claude Code) |
| 26 | 5 dic, 10:04 | documentar | Pull de Diego y completar el consumo de Cursor en la nota del P1 |

## Prompt 1 — 17 nov 2026, 11:10 — generar prompt

~~~text
Mira, ya tenemos el segundo proyecto. Pero es exactamente lo mismo que este. Pero aplicado al paradigma de funcional y hacerlo en dos lenguajes de programación, en este caso. Hay que hacerlo en Haskell. Y hay que hacerlo en Python. Pero no tenemos el enunciado todavía, entonces, lo que vamos a hacer es, haz un para poder usar otro chatbot. Entonces, em, además necesitamos entregar un prompt. Entonces eh, ocupamos, como en, además del código hay que entregar un prompt. El profe nos lo pidió. Entonces, dame como el prompt, para con todo el contexto y todo, para ponérselo en el otro chatbot, que entienda el proyecto, que entienda el cómo se hace, cómo debe hacerlo, bajo qué estándares de calidad debe, debe hacerlo, en qué debe fijarse, los test que deben pasar, y todo eso. Para mandárselo a otro y que lo hagan. Eh, también, ya que estamos, di. Eh, no, eso, creo que solo es eso. Creo que solo es eso. Y en cuyo caso, cuando nos manden la especificación, lo envío a ver si necesitamos cambiar algo, que creo que no. Pero en cuyo caso sí, y ahí lo vemos.
~~~

Resultado: el asistente entregó un prompt para pegar en otro chatbot, pensado para un proyecto
aparte. Se corrigió en el prompt 2.

## Prompt 2 — 17 nov 2026, 11:11 — corregir

~~~text
Ok, no, no, no. Eh, la idea es hacerlo en este mismo proyecto, no es hacerlo en otro. Al menos yo no lo haría en otro, al menos el código y eso, yo lo haría todo en este, entonces creo que estás cometiendo ese error.
~~~

Resultado: el asistente entregó el prompt corregido, para extender este repo y no crear otro.
Es el prompt 3.

## Prompt 3 — 17 nov 2026, 11:13 — programar (especificación original)

~~~text
## Rol
Eres un ingeniero de software / programador científico experto en:
- paradigma **funcional** (puro o predominantemente funcional),
- Haskell moderno,
- Python idiomático funcional (sin OOP innecesaria),
- métodos numéricos (RK4, bisección),
- diseño con alta cohesión y bajo acoplamiento.
Debes implementar el **Proyecto 2** **dentro de este mismo repositorio** (el del Proyecto 1: caída amortiguada en C/Pascal/Fortran).  
NO crees otro repo. NO armes un proyecto hermano aparte. Extiende esta base.
Aún puede faltar el enunciado oficial del Proyecto 2. Trabaja con esta especificación. Si más adelante llega un enunciado distinto, se te pedirá adaptar; por ahora **no inventes requisitos contradictorios**.
---
## 0. Regla de oro del repositorio
Este repo YA tiene el Proyecto 1 (imperativo/estructurado). Tu trabajo es agregar el Proyecto 2 (funcional) **sin romper** lo existente.
### Conservar (no borrar / no reescribir innecesariamente)
- `src/c/`, `src/pascal/`, `src/fortran/`
- `docs/enunciado.md`, `docs/modelo-matematico.md`, `docs/algoritmo.md`
- `docs/nassi-schneiderman/` (diagramas del paradigma estructurado)
- `docs/equipo.md`, `CONTRIBUTING.md` (actualizar solo si hace falta)
### Agregar
- `src/haskell/` — implementación funcional
- `src/python/` — implementación funcional
- `docs/contrato-funcional.md` — contrato compartido Haskell/Python
- `docs/prompt-proyecto-2.md` — este prompt (entregable)
- tests (p.ej. `tests/python/`, y/o tests Haskell)
- actualizar `README.md` con sección Proyecto 2 (build/run Haskell y Python)
Estructura objetivo (ilustrativa):
proyecto-uno-caida-amortiguada/ README.md docs/ enunciado.md # P1 modelo-matematico.md # compartido algoritmo.md # contrato estructurado P1 contrato-funcional.md # NUEVO: contrato funcional P2 prompt-proyecto-2.md # NUEVO: prompt usado nassi-schneiderman/ # P1 revision-grupo.md src/ c/ # P1 pascal/ # P1 fortran/ # P1 haskell/ # NUEVO P2 python/ # NUEVO P2 tests/ # NUEVO (recomendado)

---
## 1. Contexto del problema (igual que Proyecto 1)
Un paracaidista cae desde el reposo con resistencia del aire \(R = \beta v\).
Tratar los “pesos” del enunciado como **masas** en kg:
- \(m = m_p + m_i\)
- \(W = m g\) (newtons)
- \(g = 9.81\)
EDO (positiva hacia abajo):
\[
\frac{dv}{dt} = g - \frac{\beta g}{W} v, \quad v(0)=0
\]
Distancia:
\[
\frac{dx}{dt} = v, \quad x(0)=0
\]
Soluciones analíticas (verificación):
\[
v(t)=\frac{W}{\beta}\left(1-e^{-\beta g t/W}\right)
\]
\[
x(t)=\frac{W}{\beta}t+\frac{W}{\beta g}e^{-\beta g t/W}-\frac{W}{\beta g}
\]
Velocidad límite: \(v_\infty = W/\beta\).
Integrar con **RK4 acoplado** del sistema \((v,x)\) hasta \(x \ge H\).  
Al cruzar el suelo, recortar el último paso:
\(\mathrm{frac}=(H-x)/(x_{sig}-x)\) y rehacer con \(h\cdot\mathrm{frac}\).
### Pregunta de investigación
Hallar \(\beta\) tal que:
- \(H = 1500\) m
- \(m_p = 80\) kg, \(m_i = 50\) kg
- \(v_{\mathrm{suelo}} \approx 8\) km/h \(= 20/9 \approx 2.2222\) m/s
Reutiliza `docs/modelo-matematico.md` como fuente matemática compartida.
---
## 2. Constantes congeladas (mismas en Haskell y Python)
Alinearlas con el contrato actual del repo (`docs/algoritmo.md`):
| Constante | Valor | Notas |
|-----------|-------|-------|
| `g` | `9.81` | m/s² |
| `h` | `0.1` | s, paso RK4 |
| `v_meta` | `20/9` | m/s (8 km/h) |
| `tol_v` | `0.05` | m/s |
| `beta_lo` | `1.0` | N·s/m |
| `z_estable` | `2.0` | `beta_hi = z_estable * W / (g * h)` |
| `max_iter_beta` | `60` | |
| `imprimir_cada` | `50` | |
| `max_pasos` | `200000` | |
**Importante:** NO uses `beta_hi = 5000` fijo. Usa:
`beta_hi = 2 * W / (g * h)`.
---
## 3. Entrada / salida
### Entrada
- `modo`: 1 = simular con beta dado; 2 = buscar beta
- `masa_paracaidista` > 0
- `masa_impedimenta` >= 0
- `altura` > 0
- si modo 1: `beta` > 0
### Salida
1. Tabla `t, v, x` (+ `v_anal, x_anal`)
2. Resumen: masas, W, H, beta, t_suelo, x_suelo, v_suelo (m/s y km/h), pasos, h
3. Modo 2: beta encontrado y si cumplió tolerancia
### Resultado de referencia (modo 2, 80/50/1500)
Debe alinearse con el Proyecto 1 ya corregido en este repo:
| Magnitud | Valor esperado |
|----------|----------------|
| W | 1275.3 N |
| beta_hi | 2600.0 |
| beta | ≈ 569.5 N·s/m |
| v_suelo | ≈ 2.239 m/s ≈ 8.06 km/h |
| t_suelo | ≈ 670 s |
| \|v_suelo - v_meta\| | ≤ 0.05 |
Haskell y Python deben coincidir entre sí y aproximarse a C/Pascal/Fortran del mismo repo.
---
## 4. Paradigma: FUNCIONAL (crítico)
NO traduzcas literalmente C/Pascal/Fortran a Python/Haskell.  
NO uses estilo estructurado/procedimental disfrazado.
### Debe cumplir
- Núcleo numérico con funciones **puras** (sin I/O, sin mutación observable).
- Datos inmutables (en Python: `frozen` dataclasses / namedtuples; mutación mínima solo en borde I/O).
- Composición, pattern matching (Haskell), orden superior donde aporte claridad.
- Separación:
  - **núcleo puro**: física + RK4 + integración + bisección
  - **borde impure**: stdin/stdout
- Haskell: `IO` solo en `main` y presentación.
- Python: sin arquitectura OOP; `main` delgado solo para I/O.
### Módulos / funciones (contrato funcional compartido)
Misma responsabilidad conceptual que P1, pero puro/composable:
- `pesoTotal`
- `fVelocidad`
- `pasoRk4`
- `integrarCaida`   -- retorna Resultado con tabla; sin I/O
- `buscarBeta`      -- bisección pura
- `vAnalitica` / `xAnalitica`
- `leerEntrada`     -- I/O
- `mostrarTabla` / `mostrarSalida` -- I/O
- `main`
Reglas:
- Solo acoplamiento de datos.
- Ninguna función de cálculo hace I/O.
- No banderas de control tipo `verbose` dentro del cálculo; la tabla se construye siempre.
Documenta todo en `docs/contrato-funcional.md`.
---
## 5. Estándares de calidad
- Correctness numérica (RK4, recorte, bisección estable).
- Estilo funcional real (no “C en Python”).
- Tipos explícitos en Haskell; type hints útiles en Python.
- Funciones pequeñas, una responsabilidad.
- Constantes nombradas (nada mágico).
- Validación de entrada y mensajes claros de fallo.
---
## 6. Tests que DEBEN pasar
### Test A — analítica vs RK4
Con caso de referencia, errores numéricos vs analítica acotados.
### Test B — investigación (modo 2: 80/50/1500)
- `abs(v_suelo - 20/9) <= 0.05`
- `beta` razonable (~500..650)
- `abs(x_suelo - 1500)` muy pequeño
- `t_suelo` ≈ 670 s
### Test C — estabilidad de beta_hi
- `beta_hi ≈ 2600` para W=1275.3
- integración con `beta_hi` no diverge
### Test D — paridad Haskell ↔ Python
Mismos resultados clave a tolerancia acordada.
### Test E — validación de entrada
Rechaza datos inválidos.
### Test F (bonus recomendado) — paridad con Proyecto 1
Comparar beta/v_suelo/t_suelo contra la referencia documentada de C/Pascal/Fortran en este mismo repo.
---
## 7. Cómo ejecutar (actualizar README del repo actual)
Python (ejemplo):
```bash
python -m src.python.main
pytest
Haskell (ejemplo):

cd src/haskell
ghc -O2 -o caida Main.hs
./caida
Misma secuencia de entrada que P1:

2
80
50
1500
8. Proceso de trabajo
Leer docs/modelo-matematico.md y docs/algoritmo.md (no romper P1).
Escribir docs/contrato-funcional.md.
Implementar núcleo puro (Python primero recomendado) + tests.
Portar a Haskell con el mismo contrato.
Actualizar README.md del repo con sección Proyecto 2.
Guardar este prompt en docs/prompt-proyecto-2.md.
NO tocar innecesariamente implementaciones C/Pascal/Fortran.
9. Qué NO hacer
No crear otro repositorio ni carpeta-proyecto separada “proyecto-dos-...”.
No borrar ni “reemplazar” el Proyecto 1.
No OOP como arquitectura principal.
No monolitos.
No globals mutables.
No beta_hi fijo inestable.
No traducir C línea por línea con estado mutable.
No cambiar la física del modelo.
10. Definition of done
docs/contrato-funcional.md existe
src/haskell/ ejecutable
src/python/ ejecutable
Paradigma funcional real en ambos
Tests A–E pasan
Caso 80/50/1500 modo 2 reproduce la referencia del repo
README del repo actualizado (P1 + P2)
docs/prompt-proyecto-2.md guardado
Código P1 intacto / no roto
11. Empieza ahora
Propón docs/contrato-funcional.md (firmas/tipos).
Implementa Python + tests en este repo.
Porta a Haskell.
Reporta resultados del caso de referencia y evidencia de tests.
Lista cualquier archivo P1 que hayas tocado y por qué.
Si el enunciado oficial futuro contradice esto, DETENTE y lista diferencias antes de cambiar el diseño.
~~~

Resultado: el asistente leyó el contrato y la referencia numérica del P1 y armó un plan (modo plan).
Se esperó al enunciado oficial, como pedía la última línea del prompt.

## Prompt 4 — 30 nov 2026, 21:44 — corregir (llegada del enunciado oficial)

~~~text
Ok, mira, acabo de meter el proyecto, está en docs, se llama como proyecto, em, 2026 2 1 o 1 2. Em, revísalo y ya con eso, eh, usas exactamente el mismo prompt que te mandé para eso, ¿va? Para el proyecto, revísalo y hay que ver que absolutamente todo esté bien. Son dos proyectos, lo que no sé, bueno, quizás valga la pena hacer como dos repos, eh, haz uno, bueno, revisa y fíjate si ahí dice algo, si no dice nada, em, dile, cambiamos, hacemos otro repo o no sé, ahí revisa lo que, lo que dice. Primero léelo todo para entender cómo funciona y eso.
~~~

Resultado: el PDF oficial (`docs/Proyectos_Proyecto_2026-2-1.pdf`) pide **Haskell y Scheme**, no
Python; no dice nada sobre separar repositorios; exige nota técnica de IA, secuencia de prompts y la
función matemática en notación de libro. El asistente se detuvo y listó las diferencias, como pedía
el prompt 3.

## Prompt 5 — 30 nov 2026, 21:45 — programar (harness TDD)

~~~text
Además agarra el harness. O un harness parecido, un TDD parecido. Al que tiene Ankar. O al de mi harness personal.https://github.com/MtGhozt/Ankar Em, un TDD, idealmente, para agarrar de cómo funciona eso, y, em, hacer un TDD para eso, para que todo funcione y eso, ¿va?
~~~

Resultado: se tomó de Ankar el esquema `AGENTS.md` + `docs/harness/` (gate, bucle TDD, lecciones).

## Prompt 6 — 30 nov 2026, 21:45 — decisión

~~~text
Joder, vuelve a hacer las preguntas, las esquipeé, lo siento. Eh, pero cuando termines.
~~~

Respuestas al formulario de preguntas del asistente (no son texto libre, vienen de opciones):

- Lenguajes: reemplazar Python por Scheme, quedando Haskell y Scheme.
- Implementación de Scheme: Racket.
- Repositorio: uno solo con el Proyecto 1 y el Proyecto 2.
- Documentación extra: sí (nota técnica de IA, función matemática, prompts).
- Harness: ligero (`AGENTS.md`, `docs/harness/TESTING.md`, `docs/harness/LESSONS.md`).

## Prompt 7 — 30 nov 2026, 21:56 — automático

~~~text
Briefly inform the user about the task result and perform any follow-up actions (if needed).
~~~

Resultado: el asistente informó el resultado de la tarea en segundo plano.

## Prompt 8 — 30 nov 2026, 22:01 — programar (automático al pulsar Build)

~~~text
Proyecto 2 — Caída amortiguada (funcional), mismo repo, TDD

Implement the plan as specified, it is attached for your reference. Do NOT edit the plan file itself.

To-do's from the plan have already been created. Do not create them again. Mark them as in_progress as you work, starting with the first one. Don't stop until you have completed all the to-dos.
~~~

El plan que se ejecutó, textual: [`planes/p2-plan-proyecto-2-funcional.md`](planes/p2-plan-proyecto-2-funcional.md).

Resultado: implementación completa con TDD en Haskell y Racket. Los tests A, B, C, E y F y la
paridad (Test D) pasaron; el Proyecto 1 quedó intacto.

## Prompt 9 — 30 nov 2026, 22:47 — consulta

~~~text
Pregunta, ¿por qué en racquet no es en skin, o es otra forma de decir la scheme?
~~~

Resultado: Racket es un dialecto de Scheme; el código usa partes propias de Racket, así que un
Scheme R7RS estricto necesitaría un port.

## Prompt 10 — 30 nov 2026, 22:49 — documentar

~~~text
Hola curso pregunta, ¿cómo veo los tokens de entrada y salida, caché, el costo en dólares? Entiendo que el tipo de cambio está porque a mí me lo dan en colones, así ya me están llamando, el costo. ¿Dónde veo todo eso? ¿En el green, en navy, las últimas? ¿Cómo yo sé cuáles son tú?
~~~

Resultado: explicación de dónde ver el uso en Cursor y cómo separar este chat de los demás.

## Prompt 11 — 30 nov 2026, 22:57 — documentar

~~~text
C:\Users\Matias\Downloads\personal-unified-usage-2026-12-01.csv Quizás fue un problema usar, bueno, hacer más de un proyecto a la vez, o tocar más de un código a la vez. Quizás. Ayúdame, no sé quién eres tú, no sé quién eres tú, no sé, no sé, no sé quién eres tú. Lo bueno es que tenemos el cachet y los tokens usados, el problema no viene, ni los de salida, o sea, no viene la diferencia de salida de entrada. Luego, no viene, em. No viene el, costo, en ningún lado, creo. Quizás sería como buscar cuánto valen tus tokens, eso, lo único que se me ocurre.
~~~

Resultado: del CSV se sacaron tokens de entrada, de caché y de salida; el costo se estimó con los
precios de lista de los modelos.

## Prompt 12 — 30 nov 2026, 23:02 — documentar

~~~text
Sí, sí, sí, reporta este chat, que es lo que importa. El problema es que van a, o sea, y hice como tres proyectos que creo que tú nunca usaste el, Hi, creo. Creo que tú nunca usaste Hi. Fast, ni mucho menos, no sé, te mien, te mentiría. Pero, joder. No creo haber gastado ni de chiste 40 dólares en este chat. Hombre, puede ser que sí, pero no lo creo. Em, di, no sé. Un, un aproximado, tira por lo bajo, yo diría, porque di, ten, o sea, porque trabajé en Ankar, que era la terminal, en el Harness, y en Capri, casi que al mismo tiempo contigo. Así que tira por lo bajo, porque muy posiblemente muchos vayan, hayan sido de. De eso. Por ejemplo, el Grokbot, no lo usé contigo. Grokbot, no lo he usado contigo. Solo he usado Auto contigo y Composer, creo, ni siquiera he usado. Bueno, Maybe usaste el Medium, el Hi Fast, no creo, porque prácticamente que tengo puesto que nunca se usa. Pero. Dale. Más o menos saqué unos aproximados ahí de cada uno.
~~~

Resultado: estimación conservadora solo de este chat, en la ventana de este trabajo.

## Prompt 13 — 30 nov 2026, 23:05 — documentar

~~~text
Ok, ya te digo, ya te digo, ya te digo, ya te digo. Es, em, el tipo de cambio, di cuánto es el tipo de cambio, no sé. El tipo de cambio está en 4 4 4 0 5 colones. Y di, ponele que use. Costo, cota alta. Cota alta es como el máximo, ¿no? Más, ah no, okey. Cota alta, okey, no, entonces el 5.18. Ponle son 15. No, es 5, porque puse 15. 2319. 2300, no, 2300.19 colones. Luego, el tipo de cambio es ese que te dije y el plan de suscripción es, creo que se llama cursor premium. Es que lo acaban de cambiar, como ahora te llamas Grok Build, eh, pero premium, cursor premium.
~~~

Resultado: `docs/nota-tecnica-ia.md` con tipo de cambio 444.05, plan y costo en colones.

## Prompt 14 — 30 nov 2026, 23:11 — operar

~~~text
Sí, perfecto, eh, hagámosle comí. Y push, y mandémosle a un ligero reporte al grupo. Cosas que tengan que revisar ellos a mano o que manden ellos a revisar honestamente, es lo que van a hacer. Eh, pero sí eso principalmente como que, no sé, lancen los peque y fíjense que todo esté funcionando en sus máquinas. Pero dice, igual usa la Ok, antes, tráete las skills a este proyecto. Eh, usamos ponytail, usamos las de commit. Usamos Fijémonos qué otras skills pueden usarse. No me acuerdo cuál era el comando. A ver. . En P X Auto Skills. Uh, soy genial. No, de verdad no hay ninguna, no hay ninguna, cabrón. De verdad. Ok. Em, esto va como para otro chat. Em, joder, ¿por qué me dejaste escuchar? No lo sé. Esto va por, como para otro chat, que haga como una visión crítica, que critique todo el proyecto basado en la spec, que vea qué está bien, qué está mal, dónde se puede mejorar, dónde no, dónde el código está mal, en el sentido como que la program, o sea, el cod, no es, no cumple con estándares de clean, clean code, entre comillas, o no cumple como con los buenos estándares de programación, documentación, em, y ese tipo de cosas.
~~~

Resultado: cuatro commits en `main` y push a `origin`; borrador de reporte al grupo; prompt para
un chat de revisión crítica. No se copiaron skills al repo porque el autor no encontró ninguna.

## Prompt 15 — 30 nov 2026, 23:15 — documentar

~~~text
En el proyecto, ah, también hay como, joder, no, espérate. Es que creo que todo este tipo de cosas, porque no decía algo como que hay que meter los prompts. Me suena que el profe me ha dicho algo, revisa eso. Porque si sí, hay que estar guardando todos estos prompts. No sé si puedes hacer eso. Como, recuperar como todos los prompts que yo te he mandado... y meterlos ahí, quizás. Mándale eso también a, a, a, al prompt este grande, por favor. Gracias.
~~~

Resultado: el enunciado sí lo exige (secuencia de prompts, para P1 y P2). Se recuperaron los
prompts de los chats guardados y se escribieron este archivo y `prompts-proyecto-1.md`.

## Prompt 16 — 30 nov 2026, 23:21 — operar

~~~text
si
~~~

Resultado: el commit `c175465` (secuencia de prompts) se subió a `origin/main`.

## Prompt 17 — 30 nov 2026, 23:21 — revisar (chat de revisión crítica)

Se envió en un chat aparte, con el asistente en modo de solo lectura. Es el prompt de la revisión
crítica pedida en el prompt 14.

~~~text
Haz una revisión crítica y de solo lectura del Proyecto 2 de este repo (NO edites ni commitees
nada). Lee primero AGENTS.md, docs/harness/LESSONS.md y docs/contrato-funcional.md.

Contrato contra el cual evaluar: docs/Proyectos_Proyecto_2026-2-1.pdf (sección PROYECTO 2):
Haskell y Scheme, tres parámetros (peso del paracaidista, de la impedimenta, altura), nota técnica
de IA, secuencia de prompts y la función matemática "como en un libro de texto". Revisión: lunes 7
de diciembre. La documentación vale el 25 %.

Evalúa:
1. Cumplimiento del enunciado: qué falta o sobra. ¿Racket es aceptable como Scheme?
2. Paradigma funcional real: núcleo puro, inmutabilidad, E/S solo en el borde, sin banderas de
   control, sin "C disfrazado".
3. Calidad de código (src/haskell, src/scheme): clean code, funciones pequeñas con una sola
   responsabilidad, nombres, números mágicos, duplicación entre módulos, acoplamiento y cohesión.
4. Tests (tests/, TestMain.hs): ¿prueban lo importante, hay huecos, hay tests frágiles o redundantes?
5. Documentación: contrato, función matemática, nota técnica, README. ¿Coincide con el código?
6. Cosas que debes comprobar ejecutando, con el gate de AGENTS.md. No afirmes nada que no hayas
   corrido.
7. Secuencia de prompts (docs/prompt-proyecto-2.md y docs/prompts-proyecto-1.md): ¿cumple lo que
   pide el enunciado (prompts textuales, para programar y para corregir, P1 y P2)? ¿Falta algo,
   hay prompts resumidos en vez de textuales, o hay incoherencias con el historial de git?
8. Nota técnica de IA (docs/nota-tecnica-ia.md): ¿cumple lo exigido (nombre del asistente,
   suscripción, desglose de tokens, costo en colones, justificación si hay más de un asistente)?
   ¿Las cifras son coherentes y la metodología está bien explicada?

Importante para el punto 7: tu propio chat también genera prompts que deben quedar registrados.
Al terminar, agrega al final de docs/prompt-proyecto-2.md los prompts que recibiste (si el autor
lo autoriza; por defecto solo propón el texto y no edites).

Puntos ya conocidos que debes confirmar o refutar: tests/paridad.ps1 tiene rutas de Matias como
respaldo; la x(t) analítica del P1 no cumple dx/dt = v; el modo 1/2 es una extensión mía que no está
en el enunciado; el formato de salida de Haskell y Racket puede diferir en el último decimal; el
P1 no tiene nota técnica propia.

Entrega: hallazgos ordenados por gravedad (crítico, importante, menor), cada uno con archivo y línea,
y una lista corta de lo que está bien. Sé específico y no suavices.
~~~

Resultado: el gate pasó completo y la revisión encontró un bug crítico (el modo con beta dado
aceptaba un beta inestable y reportaba un aterrizaje falso) y varios huecos: la interfaz pedía más
de tres datos, riesgo de Racket como Scheme, diferencias entre el contrato y el código, planes no
incluidos en los prompts, huecos en tests y en la nota técnica. Las correcciones están en el
commit `68b2e35` y en `docs/harness/LESSONS.md`.

## Prompt 18 — 30 nov 2026, 23:36 — corregir (informe de la revisión crítica)

~~~~text
Hice la revisión sin editar ni commitear nada. El gate de AGENTS.md pasa completo, pero encontré un bug crítico y varios huecos importantes, sobre todo en el modo 1, en los tests y en la documentación de costos y prompts.

Gate (ejecutado):

raco test tests/scheme: 362 tests pasan.
TestMain.hs: 363/363.
tests/paridad.ps1: 9/9.
git diff --stat del P1: sin salida, así que el P1 está intacto.
Recompilé Haskell con -fforce-recomp -Wall y no hubo advertencias.
No pude compilar C ni Fortran (el gcc de FPC no tiene cc1 y a gfortran le faltan las bibliotecas). Todo lo que diga del P1 ejecutándose queda no verificado.
Puntos que pediste confirmar
Rutas de Matias en tests/paridad.ps1: confirmado, en las líneas 20 a 26. El script las antepone siempre que existen, no solo «si faltan» como dicen el comentario de la línea 19 y la línea 11 de TESTING.md. En las máquinas del grupo no hace daño. Además TESTING.md línea 7 tiene la misma ruta fija, y el test solo corre en Windows PowerShell.
La x(t) analítica del P1 no cumple dx/dt = v: confirmado en src/c/main.c línea 270. Su derivada en t = 0 da W/β − 1 (≈ 1.24 m/s con β = 569.53), cuando debería dar 0. El P2 usa la fórmula correcta del PDF y la protege con el test A. Ojo: el prompt 3 (docs/prompt-proyecto-2.md, líneas 106 y 107) arrastraba la fórmula mala.
El modo 1/2 es una extensión tuya: es cierto que no está en el enunciado, pero no lo introdujo el P2. Viene del contrato del P1 (docs/algoritmo.md línea 13 y src/c/main.c línea 70).
El último decimal puede diferir entre Haskell y Racket: confirmado con un caso concreto. Con masa 80.125, Haskell imprime 80.12 y Racket 80.13. Solo pasa en empates exactos. En otras nueve entradas la salida es idéntica byte a byte, salvo el nombre del lenguaje y los finales de línea (Haskell escribe CRLF en Windows y Racket LF).
El P1 no tiene nota técnica propia: confirmado. No existe ninguna, y el enunciado del P1 la exige igual que el del P2.
Crítico
1. El modo 1 acepta una beta inestable y reporta un aterrizaje falso con código de salida 0. Lo ejecuté con la entrada 1, 80, 50, 1500, 5000 y ambos programas imprimieron:

      0.84 -6572.416867   171.098103 ...   [suelo]
x_suelo: 171.098103 m        (H = 1500)
v_suelo: -6572.416867 m/s
Causa: la validación solo exige beta > 0 (Validation.hs líneas 82 y 83, validacion.rkt líneas 46 y 47).
Por qué pasa: integrarCaida interpola el último paso desde un estado ya divergente sin comprobar que el resultado tenga x = H y v ≥ 0 (Core.hs líneas 64 a 68, nucleo.rkt líneas 38 a 44).
Lo peor: el test C (TestMain.hs línea 111, test-beta-hi.rkt líneas 28 a 31) documenta esta inestabilidad como algo esperado, pero el programa sigue aceptando ese valor.
Arreglo posible: rechazar beta > 2.785·W/(g·h) (o > betaHi), o tratar como «sin aterrizaje» todo resultado con v < 0 o con x_suelo ≠ H.
Importante
2. El programa pide más datos de los tres que exige el enunciado (el PDF dice: «peso del paracaidista, peso de la impedimenta, y altura de salto»). Primero pide el modo, y en modo 1 también beta. Si el profesor escribe 80 como primer dato, el programa sale con «Valor invalido: modo». Lo más simple sería que el modo 2 sea el comportamiento por defecto, o que el modo 1 sea un argumento opcional, y documentar la decisión.

3. Racket como Scheme es un riesgo que hay que confirmar con el profesor esta semana. Racket desciende de Scheme (antes se llamaba PLT Scheme) y se acepta en muchos cursos. Pero el código usa #lang racket/base con cosas propias de Racket: struct, ~r, for/list, in-naturals, regex #px, racket/string y module+. Ese código no corre en un Scheme RnRS (MIT, Chez, Guile). Si el profesor exige Scheme estándar, hay que portarlo.

4. Paradigma: el código es puro, pero la estructura es el bucle del P1 traducido.

Lo que cumple: no hay E/S ni mutación en Core ni en nucleo (lo verifiqué con búsqueda), los errores son valores y no hay banderas tipo verbose.
Lo que no: avanzar (Core.hs líneas 51 a 68) es el while del P1 hecho recursión de cola, con cinco acumuladores, un contador i y rem para decidir qué filas guardar.
El contrato exagera: dice «no es una traducción de C» (contrato-funcional.md línea 20).
Hay banderas booleanas en los tipos (aterrizo, encontrado en Types.hs líneas 37 y 49) que permiten estados sin sentido, a pesar de que el contrato presume lo contrario en la línea 50.
El orden de los argumentos impide la aplicación parcial: fVelocidad v g beta w pone el estado primero, y por eso pasoRk4 necesita una lambda local (Core.hs línea 32).
Una versión más funcional usaría iterate, takeWhile/span, zip [0..] para muestrear filas, y un tipo suma Aterrizo … | SinAterrizaje. Es una pregunta probable en la defensa.
5. Nota técnica (docs/nota-tecnica-ia.md). Las cifras se reproducen exactamente desde el CSV: 160 peticiones (151 de Auto y 9 de Composer 2.5), los mismos tokens, US$5.1823 y ₡2,301.20. Esos US$5.18 salen con tarifas de 0.50 / 0.20 / 2.50 dólares por millón de tokens. Los problemas son de método:

Tarifa de Auto: las 151 peticiones de Auto se cobraron con la tarifa supuesta de Composer. Hay que comprobar si Auto tiene tarifa propia publicada (no verificado).
Ventana de tiempo: solo cuenta desde las 21:44 del 30 de noviembre. Quedan fuera los prompts 1 a 3 del 17 de noviembre, lo posterior a las 04:54 UTC (este chat incluido) y todo el P1.
Costo real: el enunciado pide «el costo que representó». La nota da un precio de lista estimado, pero no el precio del plan en colones ni su prorrateo.
Reproducibilidad: no hay desglose del costo por categoría, el tipo de cambio 444.05 no tiene fuente ni fecha, y el CSV y el filtro usado no están en el repo.
Texto viejo: las líneas 3 y 4 hablan de campos «[completar]» que ya no existen.
6. Prompts: son textuales, pero faltan piezas. Comparé los 27 mensajes de usuario de los dos registros de chat contra los documentos y todos coinciden al pie de la letra, incluido el prompt 3 de 205 líneas. Lo que falta:

Los dos planes que se ejecutaron. El prompt 8 de cada documento dice «Implement the plan as specified, it is attached» (prompt-proyecto-2.md líneas 312 a 318, prompts-proyecto-1.md líneas 90 a 97), pero el contenido del plan no está. Es la instrucción real. Existen localmente: C:\Users\Matias\.cursor\plans\proyecto_2_funcional_96457ec3.plan.md y diseno_y_c_referencia_25338b2d.plan.md.
El «si» de las 23:21 del chat anterior.
Este chat.
Parte del P1: prompts-proyecto-1.md cubre un solo chat. No están el scaffold e5b23e2 del 7 de noviembre ni el trabajo de DiegoBS07 (d9a45ff, 679ea5c), por ejemplo los diagramas en Structorizer y el código comentado.
7. Huecos en los tests.

Ningún test cubre beta inestable en modo 1, el tope de maxPasos, la bisección que no converge, el muestreo cada 50 pasos (solo se pide «más de 100 filas»), ni números negativos en la tabla.
En Racket nunca se ejercita la rama que rechaza infinitos: +inf.0 y +nan.0 ya los rechaza la regex (test-validacion.rkt líneas 13 a 15). Falta "1e999", que sí está en Haskell. Tampoco hay "-5" ni "1.".
La paridad compara solo algunos campos y con tolerancia (paridad.ps1 líneas 84 a 98). No mira las líneas de masas, W, v_meta ni las filas intermedias. Como la salida es idéntica byte a byte (normalizando CRLF y el nombre del lenguaje), una comparación de texto completo sería mucho más fuerte y habría detectado el bug del punto 8.
Menor
Racket formatea mal los negativos en la tabla: imprime - 6572.416867, con un espacio después del signo (presentacion.rkt líneas 17 y 18, por ~r con #:min-width). Hoy solo aparece por el bug crítico, pero rompe el «formato idéntico a C», y la regex de la paridad no lo reconoce.
Mensaje engañoso cuando no hay bracket. Con 2, 80, 50, 0.2 el programa avisa «se usa la mejor aproximacion» y dice beta encontrado: 1300.5 con v_suelo = 0.93 m/s. En realidad es el punto medio del intervalo, que nunca se evaluó (Core.hs línea 80, nucleo.rkt línea 72), y beta = 1 queda más cerca de la meta. Además el contrato (líneas 81 y 82) dice «último punto medio evaluado», lo cual es falso en ese caso.
Clean code:
Listas largas de Double posicionales: pasoRk4 recibe 6, buscarBeta 6 y formatearSalida 6. Es fácil intercambiar w y beta sin que el compilador lo note; no hay records ni newtype.
Inyección de constantes inconsistente: g y h entran como parámetros, pero maxPasos, imprimirCada, betaLo y maxIterBeta se usan como globales.
Presentation importa Core para calcular las columnas analíticas (Presentation.hs línea 15), así que la capa de formato hace cálculo.
validarModo devuelve un Int y luego Input.hs línea 26 y entrada.rkt línea 30 vuelven a comparar == 1.
entrada.rkt (líneas 21 a 35) anida 12 lambdas y tiene un espacio sobrante al final de la línea 35.
El reportar de Haskell imprime y además termina el programa (Main.hs líneas 18 a 26), mientras que el de Racket devuelve el código de salida.
formaNumerica es un parser hecho a mano cuando Text.Read.readMaybe (que viene en base) más una comprobación de finitud bastaría. El comentario de la línea 54 es vago.
Tests frágiles o redundantes:
Los tests B y F se solapan casi por completo.
276 de los 363 tests de Haskell son la comprobación por fila del test A, lo que infla el conteo.
Las pruebas de presentación usan !! (TestMain.hs líneas 179 a 184): si faltan líneas, lanzan una excepción en vez de reportar un FALLO.
El test F se llama «paridad con P1», pero compara contra números documentados, no contra el P1 ejecutándose.
Documentación:
README.md línea 139 todavía dice «(completar tokens y costo)».
La línea 113 afirma que la salida es idéntica a la del P1, pero eso no se verificó ejecutando el P1.
La línea 133 dice que se hizo con TDD, y el historial no lo muestra: los cuatro commits del P2 tienen la misma hora (23:12:04) y meten tests y código juntos.
En funcion-matematica.md, τ es la tolerancia (línea 99), mientras que en el código tau es W/(βg) (Core.hs línea 106). Choca al comparar documento y código.
La sección 6 no da dominio ni codominio de 𝒫, no dice que es una función parcial (falla si no hay bracket) y no dice que el modo 1 solo vale con β estable.
Repo: en el árbol de trabajo está borrado, sin commitear, Proyecto_2026-2-1_(versión_sin_criterios_de_evaluación).docx. Hay que decidir si se commitea el borrado o se restaura.
Lo que está bien
El núcleo es realmente puro, los datos son inmutables, la E/S está solo en Input/entrada, mostrar* y main, y los errores son valores (Either en Haskell, valido/invalido en Racket).
beta_hi se calcula a partir de W y su estabilidad está argumentada y probada. La x(t) es la del PDF, con un test de dx/dt = v.
Haskell y Racket dan la misma salida byte a byte en el caso de referencia y en otras ocho entradas, salvo empates de redondeo y finales de línea. El caso de referencia reproduce β ≈ 569.53, v_suelo ≈ 2.2392, t_suelo ≈ 670.11 y 6702 pasos.
Las constantes tienen nombre y son idénticas 1:1 en ambos lenguajes.
funcion-matematica.md está bien planteada en notación de libro (Φ_h, S(β), V(β) y la bisección).
Los prompts son textuales y verificables, y las cifras de la nota técnica se reproducen exactamente.
Texto propuesto para el final de docs/prompt-proyecto-2.md (no lo agregué)
Hay que añadir dos filas al índice y quitar la línea 18 («Pendiente: …»):

| 16 | 30 nov, 23:21 | operar | Confirmación («si») |
| 17 | 30 nov, 23:21 | revisar | Revisión crítica de solo lectura del P2 |
Y estas dos entradas:

## Prompt 16 — 30 nov 2026, 23:21 — operar

~~~text
si
~~~

Resultado: probablemente autorizó el push; `origin/main` quedó en `c175465`.

## Prompt 17 — 30 nov 2026, 23:21 — revisar (chat de revisión crítica)

~~~text
Haz una revisión crítica y de solo lectura del Proyecto 2 de este repo (NO edites ni commitees
nada). Lee primero AGENTS.md, docs/harness/LESSONS.md y docs/contrato-funcional.md.

Contrato contra el cual evaluar: docs/Proyectos_Proyecto_2026-2-1.pdf (sección PROYECTO 2):
Haskell y Scheme, tres parámetros (peso del paracaidista, de la impedimenta, altura), nota técnica
de IA, secuencia de prompts y la función matemática "como en un libro de texto". Revisión: lunes 7
de diciembre. La documentación vale el 25 %.

Evalúa:
1. Cumplimiento del enunciado: qué falta o sobra. ¿Racket es aceptable como Scheme?
2. Paradigma funcional real: núcleo puro, inmutabilidad, E/S solo en el borde, sin banderas de
   control, sin "C disfrazado".
3. Calidad de código (src/haskell, src/scheme): clean code, funciones pequeñas con una sola
   responsabilidad, nombres, números mágicos, duplicación entre módulos, acoplamiento y cohesión.
4. Tests (tests/, TestMain.hs): ¿prueban lo importante, hay huecos, hay tests frágiles o redundantes?
5. Documentación: contrato, función matemática, nota técnica, README. ¿Coincide con el código?
6. Cosas que debes comprobar ejecutando, con el gate de AGENTS.md. No afirmes nada que no hayas
   corrido.
7. Secuencia de prompts (docs/prompt-proyecto-2.md y docs/prompts-proyecto-1.md): ¿cumple lo que
   pide el enunciado (prompts textuales, para programar y para corregir, P1 y P2)? ¿Falta algo,
   hay prompts resumidos en vez de textuales, o hay incoherencias con el historial de git?
8. Nota técnica de IA (docs/nota-tecnica-ia.md): ¿cumple lo exigido (nombre del asistente,
   suscripción, desglose de tokens, costo en colones, justificación si hay más de un asistente)?
   ¿Las cifras son coherentes y la metodología está bien explicada?

Importante para el punto 7: tu propio chat también genera prompts que deben quedar registrados.
Al terminar, agrega al final de docs/prompt-proyecto-2.md los prompts que recibiste (si el autor
lo autoriza; por defecto solo propón el texto y no edites).

Puntos ya conocidos que debes confirmar o refutar: tests/paridad.ps1 tiene rutas de Matias como
respaldo; la x(t) analítica del P1 no cumple dx/dt = v; el modo 1/2 es una extensión mía que no está
en el enunciado; el formato de salida de Haskell y Racket puede diferir en el último decimal; el
P1 no tiene nota técnica propia.

Entrega: hallazgos ordenados por gravedad (crítico, importante, menor), cada uno con archivo y línea,
y una lista corta de lo que está bien. Sé específico y no suavices.
~~~

Resultado: revisión de solo lectura; gate verde. Hallazgo crítico: el modo 1 acepta beta inestable y
reporta aterrizaje falso. Además: interfaz de más de tres parámetros, riesgo de Racket como Scheme,
planes no incluidos en los prompts y huecos en los tests y en la nota técnica.
Si autorizas, agrego ese texto tal cual. 
Que dices?
~~~~

Resultado: el asistente no editó nada hasta que Matias eligió las opciones del prompt 19. Luego
corrigió el bug crítico (primero el test que lo reproduce), cambió la interfaz a tres datos y
amplió tests y documentación. Commit `68b2e35` (código) y `a9f4102` (documentación).

## Prompt 19 — 30 nov 2026, después de 23:36 — decidir (respuestas del formulario)

Son opciones elegidas en un formulario, no texto escrito a mano.

~~~text
Interfaz: modo2_defecto (pedir solo los tres datos y buscar beta siempre; con beta dado, pasarlo
con `--beta`)
Orden: todo
~~~

Resultado: se hizo la interfaz de tres datos y todo el orden propuesto.

## Prompt 20 — 1 dic 2026, 00:13 — documentar (costo del plan, CSV nuevo y cierre)

~~~text
Ok, el precio de mi plan en Colones, joder, ¿la fuente a qué te refieres? Ok, mi plan me costó 30 dólares, en Colones di que son 15 mil más o menos, un CCB del nuevo uso. Joder, está bien, ya te repaso. Eh. Es que también el problema es que he usado, he hecho varias cosas. Entonces no sé. Sí. Di, funcionará. Ajá. Descargado, abrir. Date el ladrillo. Ok, aquí está. Aquí está. Ok, aquí está el nuevo cosito. @C:\Users\Matias\Downloads\personal-unified-usage-2026-12-01 (1).csv Luego, eh, borra el doc, o sea, es que creo que no nos va a servir. El profe no, no me ha dicho nada, eh, lo vemos, di, no sé, ahí lo harán mis compas o algo así, me imagino. Eh, los prompts, di, sí hay que aportarlo al grupo. Y listo, con eso creo que ya podemos subirlo todo, sí.
~~~

Resultado: nota técnica con el CSV nuevo (ventana hasta las 06:10:57 UTC), plan a US\$30 (≈ ₡15 000),
se borró el `.docx` obsoleto y se subió todo a `origin/main`.

## Prompt 21 — 1 dic 2026, 00:32 — verificar (ejecutar el Proyecto 1 y cerrar el costo)

~~~text
Ok, hay que probar la ejecución del proyecto uno. Instala lo que tengas que instalar. Según yo ya lo habíamos hecho, ya en esta máquina lo habíamos hecho, no pasa nada. Em, deja el 13000 esa madre, qué bajo que está. Es que no me acuerdo, o sea, lo pagué hace poquito, así que sí, déjalo así. Em... Sí, mete todo eso, mete todo eso. Y no, solo hay que, di lo que pa, lo que... Agarra ciertos que tiene pinta como que tú los usaste, porque tengo como tres proyectos trabajando, entonces, honestamente no tengo ni puta idea de cuál eres tú. Em... Y ya, eso.
~~~

Resultado: los tres programas del Proyecto 1 compilaron y corrieron (el caso del enunciado da
beta 569.531250, t_suelo 670.1074 s, v_suelo 2.239210 m/s en C, Fortran, Pascal, Haskell y Racket).
La nota técnica quedó con el plan a US\$30 (₡13 321.50) y el costo atribuido solo a este chat.

## Prompt 22 — 4 dic 2026 — verificar (otro asistente: Claude Code)

Se envió a Claude Code (aplicación de escritorio), no a Cursor, desde la cuenta de DiegoBS07.

~~~text
A partir del enunciado del proyecto en `\Proyecto01\EnunciadoProyecto.md` (y los criterios de revisión en `Programacion\Proyecto01\CriteriosDeRevision\EnunciadoProyectos.md`), realiza una verificación a fondo del estado actual del proyecto ubicado en `\proyecto-uno-caida-amortiguada`.

Revisa y reporta:
1. Qué falta por finalizar o completar.
2. Si el diseño y la implementación del código cumplen con lo solicitado y con los criterios de revisión.
3. Si los documentos de documentación solicitados están completos, correctos y alineados con el enunciado.

Restricción: **No hagas commits**. Yo me encargaré de hacerlos para verificar las implementaciones o cambios realizados.
~~~

Resultado: revisión estática de P1 y P2 contra el enunciado, más un port independiente del
algoritmo en Node para comprobar los números. No se ejecutó el gate: en esa máquina no hay gcc,
gfortran, fpc, Racket ni GHC. Sin commits.

## Prompt 23 — 4 dic 2026 — operar (Claude Code)

~~~text
Sí, instálalos
~~~

Resultado: se instalaron Racket 9.3 y GHC 9.8.2 (verificados con el SHA256 publicado), MSYS2 con
gcc/gfortran 16.2.0 y Free Pascal 3.2.2. Gate: Racket 536 tests, Haskell 392/392, P1 intacto; el
Test D falló en los 14 casos porque el script no pone comillas a rutas con espacios (ver LESSONS);
con esa corrección en una copia, los 14 pasan. Los tres programas del P1 compilan y dan el mismo
texto en el caso del enunciado. Sin commits.

## Prompt 24 — 4 dic 2026 — corregir (Claude Code)

~~~text
Sí, arréglalo
~~~

Resultado: `tests/paridad.ps1` pone comillas a los argumentos con espacios. Gate completo en verde
en una carpeta con espacios: Racket 536 tests, Haskell 392/392, Test D 14/14, P1 intacto. Sin
commits.

## Prompt 25 — 5 dic 2026 — corregir (Claude Code)

~~~~text
# Corrección de errores de formato numérico y Markdown en el P2

## Objetivo

Corrige y verifica los problemas de formato numérico y de Markdown descritos abajo. Mantén la paridad de salida entre Haskell y Racket, el comportamiento funcional existente y el contenido histórico de los prompts.

El código del P2 está en `proyecto2/haskell/` y `proyecto2/scheme/`.

> No hagas commits. Deja los cambios disponibles para revisión y aplicación manual.

## Problemas, ubicaciones y posibles soluciones

### 1. Diferencias al formatear números

Según los casos reportados, Haskell y Racket no siempre producen el mismo texto que el P1:

| Entrada de impedimenta | Haskell | Racket/P1 esperado |
|---|---:|---:|
| `80.675` | `80.68` | `80.67` |
| `1.015` | `1.02` | `1.01` |
| `-0` | `-0.00` | `0.00` |

El Test D actual cubre un empate como `80.125`, pero no estos casos. Un gate verde de 14/14 no demuestra paridad para valores que no están en las pruebas.

**Zonas relacionadas:**

- `proyecto2/haskell/Presentation.hs`: formato de filas y resumen mediante `printf`.
- `proyecto2/haskell/Core.hs`: helper `dosDecimales`, usado para formatear valores.
- `proyecto2/haskell/TestMain.hs`: pruebas unitarias de presentación.
- `proyecto2/scheme/presentacion.rkt`: helper `num` y formato de filas/resumen.
- `tests/scheme/test-presentacion.rkt`: pruebas unitarias del formato Racket.
- `tests/paridad.ps1`: Test D, que compara la salida completa y códigos de salida de Haskell y Racket.

**Posibles soluciones:**

- Define una única política observable para los dos lenguajes: redondear el valor binario al más cercano, resolver empates exactos al par y mostrar cero sin signo negativo.
- Evita confiar sin pruebas en las funciones genéricas de redondeo o formato de cada lenguaje (`printf`, `real->decimal-string`, `round` u otras): los casos reportados muestran diferencias entre ellas.
- Como alternativa, se puede escoger una de las implementaciones existentes como referencia, pero debe documentarse la política elegida y aplicarse de forma idéntica en Haskell y Racket. No conviertas una entrada válida `-0` en error solo para ocultar el signo.

### 2. Bloque de código Markdown mal delimitado en el historial de prompts

En `docs/prompt-proyecto-2.md`, el bloque exterior del **Prompt 18** usa tres tildes (`~~~text`) y contiene dentro texto con otros delimitadores `~~~`. Uno de esos delimitadores cierra el bloque exterior antes de tiempo. Como resultado, los encabezados de Prompt 16 y Prompt 17 parecen duplicarse y Prompt 19 puede quedar mostrado como código.

## Verificación requerida

1. Reproduce los casos de formato antes de cambiar la implementación o confirma mediante pruebas que los nuevos casos detectan las diferencias.
2. Ejecuta las pruebas unitarias de Haskell y Racket y el Test D, usando las rutas reales de la estructura actual. Actualiza el script de pruebas solo si una ruta obsoleta impide ejecutarlo y el cambio es necesario para esta tarea.
3. Confirma que `80.675`, `1.015`, `-0` y `80.125` produzcan texto idéntico en ambas implementaciones y acorde con la política definida.
4. Verifica que la salida general conserve su formato y que los tests existentes sigan pasando; informa los comandos ejecutados, resultados y cualquier limitación.
5. Revisa la representación Markdown alrededor de Prompt 18 y confirma que Prompt 19 se renderice fuera del bloque de código.

6. Al finalizar el proceso de solucion de errores, realiza una nueva verificacion al estado del proyecto 2.
~~~~

Resultado: rutas `src/` de `tests/scheme` y `tests/paridad.ps1` reparadas. Nuevos `Formato.hs` y
`formato.rkt` con la misma política (valor binario exacto como racional, empate al par, cero
negativo sin signo); `Presentation`/`Core` y `presentacion`/`nucleo` los usan. Racket también escribía
`-0.00` con `-0.0`. Test D con 4 casos nuevos y texto esperado: 18/18; Racket 551, Haskell 407/407;
coinciden con `printf` de C en 100 063 valores. Bloque del prompt 18 cerrado con `~~~~`. Sin commits.

## Prompt 26 — 5 dic 2026, 10:04 — documentar (consumo de Cursor del P1)

~~~text
[12:05 a. m., 5/12/2026] Diego Bonilla: @-Matias-, ya termine la revision del proyecto1, me falta el del 2 hice unos fixes y los documentos que faltaban segun las nuevas instrucciones en los cambios de Jorge ocupo que apenas podas agregues esto al doc nota-tecnica-ia-p1 que esta en la carpeta docs/nota-tecnica
[12:06 a. m., 5/12/2026] Diego Bonilla: ### Cursor (Matias)

*Pendiente.* Se obtiene igual que en la nota del P2: Matias exporta el uso de Cursor (CSV) de los
días 7, 9 y 10 de noviembre de 2026 y se separan las peticiones de los chats del P1. Hasta entonces, el
único costo conocido es el del plan (₡13 321.50 al mes), compartido con el P2 y con otros proyectos de
la misma cuenta.
[12:06 a. m., 5/12/2026] Diego Bonilla: esa parte del documento
[12:07 a. m., 5/12/2026] -Matias-: ### Cursor (Matias)

*Pendiente.* Se obtiene igual que en la nota del P2: Matias exporta el uso de Cursor (CSV) de los
días 7, 9 y 10 de noviembre de 2026 y se separan las peticiones de los chats del P1. Hasta entonces, el
único costo conocido es el del plan (₡13 321.50 al mes), compartido con el P2 y con otros proyectos de
la misma cuenta.
Lo del uso de la IA.....
[12:07 a. m., 5/12/2026] -Matias-: No tengo idea mae
[12:07 a. m., 5/12/2026] -Matias-: Jajajajajaa
[12:07 a. m., 5/12/2026] -Matias-: Osea
[12:07 a. m., 5/12/2026] -Matias-: Ni se de cuándo sera
[12:07 a. m., 5/12/2026] -Matias-: Ahí veo que lo que
[12:27 a. m., 5/12/2026] Diego Bonilla: dale
[12:27 a. m., 5/12/2026] Diego Bonilla: Del P1 solo quedan los dos datos pendientes de la nota técnica: el consumo de Cursor que tiene que exportar Matias y la fuente del tipo de cambio.
[12:27 a. m., 5/12/2026] Diego Bonilla: solo falta eso del P1
[12:29 a. m., 5/12/2026] Diego Bonilla: Ahora voy con el proyecto 2
[1:05 a. m., 5/12/2026] Diego Bonilla: Listo, ya arreglé lo único que me salía que estaba mal de los 2 proyectos, solo faltaría eso que te dije en el primero y creo que la ficha técnica del segundo

Mira, em, revisa pull, revisa, em, si hay que hacer pull, obviamente hay que hacer pull, trae las actualizaciones de eso, y hagamos esto.
~~~

Resultado: pull de los 10 commits de Diego; se completó la sección Cursor de
`docs/nota-tecnica/nota-tecnica-ia-p1.md` con el CSV de noviembre (183 peticiones, ₡2,050.27 de cota
baja) y la fuente del tipo de cambio (BCCR, 30 nov 2026) en las dos notas.

## Enmiendas del enunciado oficial al prompt 3

| Prompt 3 | Enunciado oficial / decisión |
|---|---|
| Haskell y Scheme | **Haskell y Scheme (Racket)** |
| `src/haskell/`, `tests/haskell/`, `ghc` | `src/scheme/`, `tests/scheme/`, `raco test` |
| Test D: paridad Haskell y Python | Paridad Haskell y Racket (`tests/paridad.ps1`) |
| Documentación: contrato y prompt | Además nota técnica de IA y función matemática |
| Un solo repo | Confirmado: el enunciado no pide repos separados |
| Sin harness | Harness ligero tomado de Ankar |

Todo lo demás (física, constantes congeladas, `beta_hi = 2W/(g h)`, núcleo puro, tests A, B, C, E, F,
referencia 80/50/1500) se mantiene sin cambios.
