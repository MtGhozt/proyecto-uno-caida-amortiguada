# Proyecto uno — Caída amortiguada

Repositorio de los **Proyectos programados 1 y 2** (IC4700 Lenguajes de Programación) sobre la caída amortiguada de un paracaidista con Runge-Kutta 4:

## Estudiantes:

  - Diego Bonilla Solano - Carné: 2025083948 
  - Andrés Esteban Cordero Mata - Carné: 2025075733 
  - Matias Benavides Sandoval - Carné: 2025102376 
  - Mathias Viquez Leiva - Carné: 2025088534

**Proyecto 1** (paradigma imperativo, programación estructurada): **C**, **Pascal** y **Fortran**.
**Proyecto 2** (paradigma funcional): **Haskell** y **Scheme**, este en dos versiones: **Racket Scheme** y **Scheme estándar (R7RS)**. Ver [Proyecto 2](#proyecto-2-paradigma-funcional).

Enunciado oficial de ambos: [`docs/instrucciones/Proyectos_Proyecto_2026-2-1.pdf`](docs/instrucciones/Proyectos_Proyecto_2026-2-1.pdf).

Equipo de **4 personas**. Repo privado: [MtGhozt/proyecto-uno-caida-amortiguada](https://github.com/MtGhozt/proyecto-uno-caida-amortiguada).

## De qué trata

Un paracaidista cae desde el reposo con resistencia del aire $R = \beta v$. Hay que:

1. Modelar la EDO y conocer la solución analítica (verificación).
2. Resolver numéricamente con **RK4** (descripción del método en [`Rounge-Kutta-Orden4/`](Rounge-Kutta-Orden4/Metodo-Runge-Kutta-Orden4.md)).
3. Implementar el **mismo** algoritmo en **C, Pascal y Fortran**.
4. Hallar experimentalmente $\beta$ para: altura **1500 m**, masas **80 kg + 50 kg**, velocidad al suelo ≈ **8 km/h**.
5. Entregar diagramas **Nassi-Shneiderman** (plantilla única) con buen coupling y cohesión.

Enunciado del Proyecto 1 en Markdown: [`docs/instrucciones/enunciado.md`](docs/instrucciones/enunciado.md).

## Estructura

```
docs/
  instrucciones/            # enunciado oficial (PDF), enunciado del P1 en Markdown y sus figuras
  diagramas/                # diagramas NS del P1: <módulo>.png y diagramas-ns.pdf (para ver)
    markdown/               #   índice (README.md) y diagramas en texto ns-*.md
    structorizer/           #   código de Structorizer *.nsd (fuente de las imágenes)
  nota-tecnica/             # notas técnicas de IA del P1 y del P2
  planes/                   # planes y criterios de revisión ejecutados (textuales)
  harness/                  # gate, tolerancias y lecciones (P2)
  algoritmo.md              # contrato del P1 (fuente de verdad)
  modelo-matematico.md      # EDO, analítica, RK4, unidades
  contrato-funcional.md     # contrato del P2
  funcion-matematica.md     # función matemática del P2
  prompts-proyecto-1.md     # secuencia de prompts del P1
  prompt-proyecto-2.md      # secuencia de prompts del P2
proyecto1/
  c/                        # P1: implementación C
  pascal/                   # P1: implementación Pascal
  fortran/                  # P1: implementación Fortran
proyecto2/
  haskell/                  # P2: implementación Haskell (funcional)
  racket-scheme/            # P2: implementación Racket Scheme (funcional)
  scheme/                   # P2: implementación en Scheme estándar R7RS (funcional)
    caida/                  #   bibliotecas R7RS (*.sld), una por módulo
    main.scm                #   programa principal
Rounge-Kutta-Orden4/        # método numérico RK4: descripción y capturas de la fuente
  Metodo-Runge-Kutta-Orden4.md            # descripción del método en Markdown
  Capturas-Metodo-Runge-Kutta-Orden4.md   # imágenes de la fuente oficial del método
tests/
  proyecto1.ps1             # P1: C, Pascal y Fortran con la misma entrada (16 casos)
  racket-scheme/            # P2: tests rackunit de Racket Scheme (A, B, C, E, F y presentación)
  scheme/pruebas.scm        # P2: los mismos tests en Scheme R7RS
  paridad.ps1               # P2: Test D, Haskell, Racket Scheme y Scheme R7RS
AGENTS.md                   # P2: reglas, gate y bucle TDD
CONTRIBUTING.md
README.md
```

## Cómo empezar (equipo)

1. Leer [`docs/instrucciones/enunciado.md`](docs/instrucciones/enunciado.md) y [`docs/modelo-matematico.md`](docs/modelo-matematico.md).
2. Validar las tres versiones con la misma entrada y contra la solución analítica.
3. Revisar los diagramas NS en [`docs/diagramas/diagramas-ns.pdf`](docs/diagramas/diagramas-ns.pdf).

## Diseño del Proyecto 1: diagramas Nassi-Shneiderman

El algoritmo está diseñado sin especificar lenguaje, con **un diagrama por módulo** (15 en total);
C, Pascal y Fortran tienen un procedimiento o función por diagrama, con el mismo nombre y parámetros.
Los diagramas los diseñaron Diego, Matias, Andres y Mathias.

- **Todos juntos:** [`docs/diagramas/diagramas-ns.pdf`](docs/diagramas/diagramas-ns.pdf) (portada y un diagrama por página).
- **Uno por módulo:** imágenes `docs/diagramas/<módulo>.png`; el índice con los tres formatos de cada
  módulo (imagen, texto y Structorizer) está en [`docs/diagramas/markdown/README.md`](docs/diagramas/markdown/README.md).
- **Fuente editable:** [`docs/diagramas/structorizer/`](docs/diagramas/structorizer/) (archivos `.nsd` de Structorizer).

Programa principal (`main`):

![Diagrama Nassi-Shneiderman del programa principal](docs/diagramas/main.png)

## Compilación del Proyecto 1

```bash
# C
gcc -std=c11 -Wall -Wextra -O2 -o caida proyecto1/c/main.c -lm

# Pascal (Free Pascal)
fpc -O2 proyecto1/pascal/main.pas

# Fortran (2018 solo por "stop 1, quiet=.true.")
gfortran -std=f2018 -Wall -O2 -o caida proyecto1/fortran/main.f90
```

Los tres piden primero masa del paracaidista, masa de la impedimenta y altura, y después el modo
(`1` = beta dado, `2` = buscar beta). Caso del enunciado: `80`, `50`, `1500`, `2`. Prueba de las tres
versiones, con salida idéntica en 16 casos:

```powershell
powershell -ExecutionPolicy Bypass -File tests/proyecto1.ps1
```

## Proyecto 2 (paradigma funcional)

Resuelve **el mismo problema** que el Proyecto 1 (misma física, mismas constantes, mismo caso de
referencia), pero en **Haskell** y **Scheme**, con un **núcleo puro e inmutable**
(`pesoTotal`, `fVelocidad`, `pasoRk4`, `integrarCaida`, `buscarBeta`, `vAnalitica`, `xAnalitica`)
y la E/S confinada a un borde delgado (`leerEntrada`, `mostrarTabla`, `mostrarSalida`, `main`).
Contrato: [`docs/contrato-funcional.md`](docs/contrato-funcional.md). La función matemática que
describen los programas: [`docs/funcion-matematica.md`](docs/funcion-matematica.md).

Scheme está en dos versiones con el mismo algoritmo, los mismos módulos y los mismos nombres de
funciones (los de los diagramas Nassi-Shneiderman del P1):

- **Racket Scheme** ([`proyecto2/racket-scheme/`](proyecto2/racket-scheme/)): Racket, un dialecto
  de Scheme; usa comodidades propias de Racket (`struct`, módulos, formato y expresiones regulares).
- **Scheme estándar R7RS** ([`proyecto2/scheme/`](proyecto2/scheme/)): solo las bibliotecas
  `(scheme ...)` del estándar R7RS, sin nada de Racket. Se probó con
  [Gauche](https://practical-scheme.net/gauche/) 0.9.15. Las diferencias con la versión de Racket
  están en [`docs/contrato-funcional.md`](docs/contrato-funcional.md#mapa-de-módulos).

**Herramientas:** [GHC](https://www.haskell.org/ghc/) 9.x, [Racket](https://racket-lang.org/) 9.x
y Gauche 0.9.15 (`gosh`) (ver [`docs/harness/TESTING.md`](docs/harness/TESTING.md) para instalarlo
y para el PATH en Windows).

### Ejecutar

Los tres programas piden los **tres datos del enunciado**, una línea por dato: `peso del paracaidista`,
`peso de la impedimenta` y `altura`, y **buscan beta** con la bisección. Caso de la pregunta de
investigación (80 kg + 50 kg, 1500 m):

```
80
50
1500
```

```powershell
# Racket Scheme, desde la raiz del repo
racket proyecto2/racket-scheme/main.rkt

# Scheme estandar R7RS (Gauche), desde la raiz del repo
gosh -r7 -I proyecto2/scheme proyecto2/scheme/main.scm

# Haskell
cd proyecto2/haskell
ghc -O2 -o caida Main.hs
./caida
```

Opcional: `--beta X` simula con un beta dado en lugar de buscarlo (`racket proyecto2/racket-scheme/main.rkt --beta 569.53`
o `gosh -r7 -I proyecto2/scheme proyecto2/scheme/main.scm --beta 569.53`).
Se rechaza un $X$ mayor que $\beta_{hi} = 2W/(g\cdot h)$ (2600 para este caso), porque RK4 diverge y daría un
aterrizaje falso.

Con la entrada anterior: $W = 1275.3$ N, $\beta_{hi} = 2600$, $\beta \approx 569.53$ N·s/m,
$v_{\mathrm{suelo}} \approx 2.2392$ m/s $\approx 8.061$ km/h, $t_{\mathrm{suelo}} \approx 670.11$ s,
6702 pasos. Es el mismo resultado del P1: ejecutados los dos, la salida de Racket coincide línea por
línea con la de la versión en C del P1 (tabla y resumen; solo cambian el título y la línea donde el P1
pide el modo), también en los casos de redondeo 80.675, 1.015, `-0` y 80.125. Las tres versiones
del P2 dan el mismo texto (Test D).

### Tests

```powershell
raco test tests/racket-scheme                                   # Racket Scheme: A, B, C, E, F, integración, entrada y presentación
gosh -r7 -I proyecto2/scheme tests/scheme/pruebas.scm           # los mismos, en Scheme R7RS
cd proyecto2/haskell; ghc -O2 -Wall -o test-caida TestMain.hs; ./test-caida; cd ../..  # los mismos, en Haskell
powershell -ExecutionPolicy Bypass -File tests/paridad.ps1       # Test D: Haskell, Racket Scheme y Scheme R7RS
```

| Test | Qué comprueba |
|---|---|
| A | RK4 contra la solución analítica en cada fila de la tabla |
| B | Buscar beta, 80/50/1500: `abs(v_suelo - 20/9) <= 0.05`, beta en 500..650, `t_suelo` ≈ 670 s; sin bracket y sin convergencia |
| C | $\beta_{hi} \approx 2600$ para $W = 1275.3$, la integración con `beta_hi` no diverge y un beta mayor se rechaza |
| D | Haskell, Racket Scheme y Scheme R7RS dan el **texto completo idéntico** y el mismo código de salida (18 casos, incluidas entradas inválidas y el redondeo de 80.125, 80.675, 1.015, `-0` y `-0.0`) |
| E | Validación de entrada (masas, altura, beta, texto no numérico, argumentos) |
| F | Coincidencia con los valores documentados del Proyecto 1 (resultado de referencia en `docs/contrato-funcional.md`); no ejecuta el P1 |

El flujo de trabajo es el de [`AGENTS.md`](AGENTS.md) y `docs/harness/` (test primero, ver que falla,
cambio mínimo, gate). La versión inicial y las correcciones de Racket se hicieron así; las
correcciones de Haskell de la revisión crítica se escribieron junto con sus tests. La versión R7RS
se tradujo de la de Racket junto con sus pruebas, que son las de `tests/racket-scheme` llevadas a
R7RS, más las de `flotante->exacto`. El historial de git no muestra el orden: el trabajo se subió en
pocos commits.

### Documentación del Proyecto 2

- [`docs/contrato-funcional.md`](docs/contrato-funcional.md): tipos, firmas y reglas.
- [`docs/funcion-matematica.md`](docs/funcion-matematica.md): la función matemática, en notación de libro.
- [`docs/nota-tecnica/nota-tecnica-ia-p2.md`](docs/nota-tecnica/nota-tecnica-ia-p2.md): asistente de IA usado, tokens y costo en colones.
- [`docs/prompt-proyecto-2.md`](docs/prompt-proyecto-2.md): secuencia de prompts del Proyecto 2.
- [`docs/prompts-proyecto-1.md`](docs/prompts-proyecto-1.md): secuencia de prompts del Proyecto 1.
- [`docs/harness/`](docs/harness/): gate, tolerancias y lecciones aprendidas.

> **Nota:** el Proyecto 1 y el Proyecto 2 usan la misma $x(t)$ analítica, la forma del enunciado oficial
> (el factor $W/\beta$ multiplica todo el paréntesis, así $dx/dt = v$). Hasta el 4 de diciembre el P1 tenía
> una variante sin ese factor; detalle en [`docs/harness/LESSONS.md`](docs/harness/LESSONS.md).

## Documentación clave

- [`docs/instrucciones/enunciado.md`](docs/instrucciones/enunciado.md)
- [`docs/modelo-matematico.md`](docs/modelo-matematico.md)
- [`Rounge-Kutta-Orden4/Metodo-Runge-Kutta-Orden4.md`](Rounge-Kutta-Orden4/Metodo-Runge-Kutta-Orden4.md): descripción del método numérico de Runge-Kutta de orden 4 en Markdown.
- [`Rounge-Kutta-Orden4/Capturas-Metodo-Runge-Kutta-Orden4.md`](Rounge-Kutta-Orden4/Capturas-Metodo-Runge-Kutta-Orden4.md): capturas de la fuente oficial de donde se tomó el método numérico.
- [`docs/algoritmo.md`](docs/algoritmo.md)
- [`docs/diagramas/diagramas-ns.pdf`](docs/diagramas/diagramas-ns.pdf) e [índice de diagramas](docs/diagramas/markdown/README.md): diagramas NS, diseñados por los miembros del equipo.
- [`docs/nota-tecnica/nota-tecnica-ia-p1.md`](docs/nota-tecnica/nota-tecnica-ia-p1.md): asistentes de IA del P1 (Cursor y Claude Code), tokens y costo en colones
- [`docs/prompts-proyecto-1.md`](docs/prompts-proyecto-1.md): secuencia de prompts del P1
- [`docs/contrato-funcional.md`](docs/contrato-funcional.md) (P2)
- [`CONTRIBUTING.md`](CONTRIBUTING.md)
