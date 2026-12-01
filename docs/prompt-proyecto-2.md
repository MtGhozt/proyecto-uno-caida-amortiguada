# Prompts del Proyecto 2

Secuencia de prompts suministrados al asistente (exigida por el enunciado del Proyecto 2).

## Prompt 1: especificación original (textual)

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

## Prompt 2: llegada del enunciado oficial

> Ok, mira, acabo de meter el proyecto, está en docs, se llama como proyecto 2026 2 1 o 1 2.
> Revísalo y ya con eso, usas exactamente el mismo prompt que te mandé para eso. Para el proyecto,
> revísalo y hay que ver que absolutamente todo esté bien. Son dos proyectos; quizás valga la pena
> hacer dos repos: revisa si el enunciado dice algo; si no dice nada, avísame y decidimos. Primero
> léelo todo para entender cómo funciona.

Resultado: el PDF oficial (`docs/Proyectos_Proyecto_2026-2-1.pdf`) pide **Haskell y Scheme**, no
Python; no dice nada sobre separar repositorios; exige nota técnica de IA, secuencia de prompts y la
función matemática en notación de libro. El asistente se detuvo y listó las diferencias, como pedía
el prompt 1.

## Prompt 3: harness TDD

> Además agarra el harness, o uno parecido, un TDD parecido al que tiene Ankar
> (https://github.com/MtGhozt/Ankar), el de mi harness personal. Hacer un TDD para que todo
> funcione.

Resultado: se tomó de Ankar el esquema `AGENTS.md` + `docs/harness/` (gate, bucle TDD, lecciones).

## Prompt 4: decisiones

Respuestas a las preguntas del asistente:

- Lenguajes: reemplazar Python por Scheme, quedando Haskell y Scheme.
- Implementación de Scheme: Racket.
- Repositorio: uno solo con el Proyecto 1 y el Proyecto 2.
- Documentación extra: sí (nota técnica de IA, función matemática, prompts).
- Harness: ligero (`AGENTS.md`, `docs/harness/TESTING.md`, `docs/harness/LESSONS.md`).

## Prompt 5: ejecución

> Implement the plan as specified (plan "Proyecto 2 funcional, mismo repo, TDD"). Mark the to-dos
> as in progress while working. Don't stop until all to-dos are completed.

## Enmiendas del enunciado oficial al prompt 1

| Prompt 1 | Enunciado oficial / decisión |
|---|---|
| Haskell y Python | **Haskell y Scheme (Racket)** |
| `src/python/`, `tests/python/`, `pytest` | `src/scheme/`, `tests/scheme/`, `raco test` |
| Test D: paridad Haskell y Python | Paridad Haskell y Racket (`tests/paridad.ps1`) |
| Documentación: contrato y prompt | Además nota técnica de IA y función matemática |
| Un solo repo | Confirmado: el enunciado no pide repos separados |
| Sin harness | Harness ligero tomado de Ankar |

Todo lo demás (física, constantes congeladas, `beta_hi = 2W/(g h)`, núcleo puro, tests A, B, C, E, F,
referencia 80/50/1500) se mantiene sin cambios.
