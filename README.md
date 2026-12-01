# Proyecto uno — Caída amortiguada

Repositorio de los **Proyectos programados 1 y 2** (IC4700 Lenguajes de Programación) sobre la caída amortiguada de un paracaidista con Runge-Kutta 4:

- **Proyecto 1** (paradigma imperativo, programación estructurada): **C**, **Pascal** y **Fortran**.
- **Proyecto 2** (paradigma funcional): **Haskell** y **Scheme** (Racket). Ver [Proyecto 2](#proyecto-2-paradigma-funcional).

Enunciado oficial de ambos: [`docs/Proyectos_Proyecto_2026-2-1.pdf`](docs/Proyectos_Proyecto_2026-2-1.pdf).

Equipo de **4 personas**. Repo privado: [MtGhozt/proyecto-uno-caida-amortiguada](https://github.com/MtGhozt/proyecto-uno-caida-amortiguada).

## De qué trata

Un paracaidista cae desde el reposo con resistencia del aire \(R = \beta v\). Hay que:

1. Modelar la EDO y conocer la solución analítica (verificación).
2. Resolver numéricamente con **RK4**.
3. Implementar el **mismo** algoritmo en **C, Pascal y Fortran**.
4. Hallar experimentalmente \(\beta\) para: altura **1500 m**, masas **80 kg + 50 kg**, velocidad al suelo ≈ **8 km/h**.
5. Entregar diagramas **Nassi-Shneiderman** (plantilla única) con buen coupling y cohesión.

Enunciado completo en Markdown: [`docs/enunciado.md`](docs/enunciado.md).

## Estructura

```
docs/
  enunciado.md              # enunciado en Markdown
  modelo-matematico.md      # EDO, analítica, RK4, unidades
  algoritmo.md              # contrato compartido (fuente de verdad)
  equipo.md                 # Persona 1–4
  nassi-schneiderman/       # diagramas NS
  assets/                   # figuras del enunciado
  original/                 # .docx original
src/
  c/                        # P1: implementación C
  pascal/                   # P1: implementación Pascal
  fortran/                  # P1: implementación Fortran
  haskell/                  # P2: implementación Haskell (funcional)
  scheme/                   # P2: implementación Racket (funcional)
tests/
  scheme/                   # P2: tests rackunit (A, B, C, E, F y presentación)
  paridad.ps1               # P2: Test D, Haskell contra Racket
AGENTS.md                   # P2: reglas, gate y bucle TDD
CONTRIBUTING.md
README.md
```

## Cómo empezar (equipo)

1. Leer [`docs/enunciado.md`](docs/enunciado.md) y [`docs/modelo-matematico.md`](docs/modelo-matematico.md).
2. Asignar nombres en [`docs/equipo.md`](docs/equipo.md).
3. Revisar y confirmar el paquete: [`docs/revision-grupo.md`](docs/revision-grupo.md) (contrato + NS + C/Pascal/Fortran).
4. Validar las tres versiones con la misma entrada y contra la solución analítica.
5. Exportar diagramas NS a PNG/SVG para la entrega.

## Roles sugeridos (Persona 1–4)

| Persona | Enfoque |
|---------|---------|
| 1 | Diagramas NS + contrato |
| 2 | C + verificación analítica |
| 3 | Pascal |
| 4 | Fortran + búsqueda de \(\beta\) |

## Compilación del Proyecto 1

```bash
# C
gcc -std=c11 -Wall -Wextra -O2 -o caida src/c/main.c -lm

# Pascal (Free Pascal)
fpc src/pascal/main.pas

# Fortran
gfortran -std=f2008 -Wall -O2 -o caida src/fortran/main.f90
```

## Proyecto 2 (paradigma funcional)

Resuelve **el mismo problema** que el Proyecto 1 (misma física, mismas constantes, mismo caso de
referencia), pero en **Haskell** y **Scheme (Racket)**, con un **núcleo puro e inmutable**
(`pesoTotal`, `fVelocidad`, `pasoRk4`, `integrarCaida`, `buscarBeta`, `vAnalitica`, `xAnalitica`)
y la E/S confinada a un borde delgado (`leerEntrada`, `mostrarTabla`, `mostrarSalida`, `main`).
Contrato: [`docs/contrato-funcional.md`](docs/contrato-funcional.md). La función matemática que
describen los programas: [`docs/funcion-matematica.md`](docs/funcion-matematica.md).

**Herramientas:** [Racket](https://racket-lang.org/) 9.x y [GHC](https://www.haskell.org/ghc/) 9.x
(ver [`docs/harness/TESTING.md`](docs/harness/TESTING.md) para el PATH en Windows).

### Ejecutar

Ambos programas leen una línea por dato: `modo`, `masa paracaidista`, `masa impedimenta`, `altura` y,
solo en modo 1, `beta`. Mismo caso de referencia que el P1 (investigación: modo 2, 80 kg + 50 kg, 1500 m):

```
2
80
50
1500
```

```powershell
# Scheme (Racket), desde la raiz del repo
racket src/scheme/main.rkt

# Haskell
cd src/haskell
ghc -O2 -o caida Main.hs
./caida
```

Con la entrada anterior (idéntica en los dos lenguajes y en el Proyecto 1): W = 1275.3 N,
beta_hi = 2600, beta ≈ 569.53 N·s/m, v_suelo ≈ 2.2392 m/s ≈ 8.061 km/h, t_suelo ≈ 670.11 s, 6702 pasos.

### Tests

```powershell
raco test tests/scheme                                          # A, B, C, E, F y presentación
cd src/haskell; ghc -O2 -o test-caida TestMain.hs; ./test-caida  # los mismos, en Haskell
powershell -ExecutionPolicy Bypass -File tests/paridad.ps1       # Test D: Haskell contra Racket
```

| Test | Qué comprueba |
|---|---|
| A | RK4 contra la solución analítica en cada fila de la tabla |
| B | Modo 2, 80/50/1500: `abs(v_suelo - 20/9) <= 0.05`, beta en 500..650, `t_suelo` ≈ 670 s |
| C | `beta_hi` ≈ 2600 para W = 1275.3 y la integración con `beta_hi` no diverge |
| D | Haskell y Racket dan los mismos beta, v_suelo, t_suelo y pasos (9 casos, incluidas entradas inválidas) |
| E | Validación de entrada (modo, masas, altura, beta, texto no numérico) |
| F | Paridad con la referencia documentada del Proyecto 1 (`docs/revision-grupo.md`) |

Se desarrolló con TDD (tests primero) siguiendo [`AGENTS.md`](AGENTS.md) y `docs/harness/`.

### Documentación del Proyecto 2

- [`docs/contrato-funcional.md`](docs/contrato-funcional.md): tipos, firmas y reglas.
- [`docs/funcion-matematica.md`](docs/funcion-matematica.md): la función matemática, en notación de libro.
- [`docs/nota-tecnica-ia.md`](docs/nota-tecnica-ia.md): asistente de IA usado (completar tokens y costo).
- [`docs/prompt-proyecto-2.md`](docs/prompt-proyecto-2.md): secuencia de prompts del Proyecto 2.
- [`docs/prompts-proyecto-1.md`](docs/prompts-proyecto-1.md): secuencia de prompts del Proyecto 1.
- [`docs/harness/`](docs/harness/): gate, tolerancias y lecciones aprendidas.

> **Nota:** la columna analítica `x_anal` del Proyecto 1 usa una fórmula de `x(t)` a la que le falta el
> factor `W/β` en los dos últimos términos (no cumple `dx/dt = v`). El Proyecto 2 usa la forma del enunciado
> oficial. No afecta a RK4, beta ni `t_suelo`. Detalle en [`docs/harness/LESSONS.md`](docs/harness/LESSONS.md).

## Documentación clave

- [`docs/enunciado.md`](docs/enunciado.md)
- [`docs/modelo-matematico.md`](docs/modelo-matematico.md)
- [`docs/algoritmo.md`](docs/algoritmo.md)
- [`docs/contrato-funcional.md`](docs/contrato-funcional.md) (P2)
- [`docs/equipo.md`](docs/equipo.md)
- [`CONTRIBUTING.md`](CONTRIBUTING.md)
