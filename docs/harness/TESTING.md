# Testing (Proyecto 2)

## Toolchain

Hacen falta Racket 9.x, GHC 9.x y Gauche 0.9.15 (`gosh`, intérprete de Scheme R7RS para
`proyecto2/scheme`) en el `PATH`. Se instalan por usuario, fuera del `PATH` global; en cada terminal,
con las rutas de cada instalación (ejemplo):

```powershell
$env:Path = "$env:USERPROFILE\ghc\ghc-9.8.2-x86_64-unknown-mingw32\bin;$env:USERPROFILE\Racket;$env:USERPROFILE\Gauche\Gauche\bin;" + $env:Path
```

Gauche para Windows: `Gauche-mingw-0.9.15-64bit.msi` de github.com/shirok/Gauche/releases (firmado
por Shiro Kawai). Se puede extraer sin instalar para todo el sistema:
`msiexec /a Gauche-mingw-0.9.15-64bit.msi /qn TARGETDIR=%USERPROFILE%\Gauche`.
`tests/paridad.ps1` solo prueba rutas de respaldo (las de Matias y `%USERPROFILE%\Gauche\Gauche\bin`)
si `ghc`, `racket`, `raco` o `gosh` no están en el `PATH`. Se usa Windows PowerShell 5.1
(`powershell`), no `pwsh`. El Test D solo corre en Windows.

## Gate

```powershell
raco test tests/racket-scheme
gosh -r7 -I proyecto2/scheme tests/scheme/pruebas.scm
cd proyecto2/haskell; ghc -O2 -Wall -o test-caida TestMain.hs; ./test-caida; cd ../..
powershell -ExecutionPolicy Bypass -File tests/paridad.ps1
git diff --stat -- proyecto1 docs/algoritmo.md docs/modelo-matematico.md
```

Todo verde (sin advertencias de `-Wall`) y el último comando sin salida (P1 intacto).
Estado actual: Racket Scheme 551 comprobaciones, Scheme R7RS 417, Haskell 407, paridad 18 casos con
los tres programas.

### Proyecto 1

```powershell
powershell -ExecutionPolicy Bypass -File tests/proyecto1.ps1
```

Compila C, Pascal y Fortran en una carpeta temporal con los comandos de sus README (`gcc` y
`gfortran` de MSYS2, `fpc` de Free Pascal; si no están en el `PATH` prueba `C:\msys64\ucrt64\bin`,
`C:\msys64\mingw64\bin` y `C:\FPC\3.2.2\bin\i386-win32`) y corre 16 casos. Estado: 16/16, texto
idéntico en los tres. El único aviso esperado es el de gfortran sobre el tamaño de `r` en
`buscar_beta`.

## Qué se prueba

| Test | Qué comprueba | Dónde |
|---|---|---|
| A | RK4 contra la solución analítica en las filas de la tabla; $dx/dt = v$ | `tests/racket-scheme/test-analitica.rkt`, `tests/scheme/pruebas.scm`, `TestMain.hs` |
| B | Buscar beta, 80/50/1500: beta en 500..650, `abs(v_suelo - 20/9) <= 0.05`, `abs(x_suelo - 1500)` mínimo, t_suelo ≈ 670; sin bracket, tolerancia imposible y sin solución | `test-investigacion.rkt`, `pruebas.scm`, `TestMain.hs` |
| C | $\beta_{hi} \approx 2600$, la integración con `beta_hi` no diverge, $\beta = 5000$ no aterriza y se rechaza en modo simular | `test-beta-hi.rkt`, `pruebas.scm`, `TestMain.hs` |
| D | Haskell, Racket Scheme y Scheme R7RS: **texto completo** de la salida y código de salida iguales en 18 casos (válidos, inválidos y redondeo: 80.125, 80.675, 1.015, `-0` y `-0.0`); en los de redondeo, además, el texto esperado (`Contiene`) | `tests/paridad.ps1` |
| E | Validación: masas, altura, beta, texto no numérico (`1e999`, `0x10`, `1.`, `.5`, `NaN`), argumentos de línea de comandos | `test-validacion.rkt`, `pruebas.scm`, `TestMain.hs` |
| F | Valores documentados del P1 (resultado de referencia en `docs/contrato-funcional.md`): beta ≈ 569.53, v_suelo ≈ 2.2392, t_suelo ≈ 670.11, 6702 pasos. Compara contra números documentados; no ejecuta el P1 | `test-paridad-p1.rkt`, `pruebas.scm`, `TestMain.hs` |
| Integración | Filas = 2 + ⌊(pasos − 1)/50⌋, separación de 5 s, recorte del último paso, tope de `maxPasos` | `test-integracion.rkt`, `pruebas.scm`, `TestMain.hs` |
| Entrada | Borde de entrada con puertos de cadena: tres datos, CRLF, EOF, primer error | `test-entrada.rkt`, `pruebas.scm` (no en Haskell) |
| Presentación | Formato exacto de tabla y resumen, números negativos y `formatearReal` directo: valor binario exacto (80.675, 1.015), empates al par (80.125, 2.5, 3.5), cero negativo sin signo; en R7RS, además, `flotante->exacto` da el valor binario exacto | `test-presentacion.rkt`, `pruebas.scm`, `TestMain.hs` |
| P1 | C, Pascal y Fortran: mismo texto, stderr y código de salida; `v_anal`/`x_anal` contra RK4 en cada fila; $\beta > \beta_{hi}$ y búsqueda sin bracket son errores; orden de entrada; ceros iniciales; redondeo de 80.125 y 80.675; entradas inválidas | `tests/proyecto1.ps1` |

El Test B y el F se solapan en la referencia 80/50/1500: B comprueba criterios del enunciado y F
valores concretos del P1. 276 de las 407 pruebas de Haskell son la comparación por fila del Test A.

Patrón: en un caso de paridad que prueba una política (redondeo), comprobar también el texto
esperado y no solo que los dos lenguajes coincidan: con `-0.0` ambos imprimían `-0.00`, iguales y mal.

## Tolerancias acordadas

- Analítica contra RK4 (A): error absoluto en `v` < 1e-4 m/s y en `x` < 1e-2 m en cada fila.
- Referencia P1 (F): beta ±0.05, v_suelo ±0.0005, t_suelo ±0.05 s, pasos exactos.
- Paridad Haskell, Racket Scheme y Scheme R7RS (D): **ninguna**. El texto debe ser idéntico (tras
  normalizar CRLF y el nombre del lenguaje en la primera línea).
- P1: la misma tolerancia que A para la tabla (no se aplica al caso H = 0.5 m, donde h/tau ≈ 0.38 y el
  error propio de RK4 es ~2e-4 m/s), y **ninguna** entre C, Pascal y Fortran.

## Patrones

- Lógica en funciones puras: se prueban llamándolas directo con valores.
- Validación (E): `validarAltura`, `parsearArgumentos`, etc. devuelven `Either String a` (Haskell) o
  `valido`/`invalido` (Racket Scheme y Scheme R7RS).
- Formato de salida: `formatearTabla` y `formatearSalida` son puras y se comparan contra el texto
  exacto esperado.
- El borde de entrada de los dos Scheme se prueba con `open-input-string`/`open-output-string`
  (`parameterize` de `current-input-port`). En Haskell (`isEOF`/`getLine` sobre `stdin`) se
  verifica con la paridad extremo a extremo.
- `tests/scheme/pruebas.scm` no usa `rackunit` (es de Racket): cada prueba devuelve
  `(nombre . ok?)` y el programa cuenta las fallidas y sale con código 1 si hay alguna.
- Los registros de `define-record-type` no se comparan con `equal?` por sus campos (en Racket, los
  `struct #:transparent` sí): las pruebas R7RS comparan campo por campo.
- Un test de "no converge" necesita una tolerancia **negativa**: con 0.0 o 1e-15 la bisección llega
  al límite del `Double` y sí cumple.
- `tests/paridad.ps1` pasa la entrada por archivos (`Start-Process -RedirectStandardInput`), no por
  `StandardInput`, que puede anteponer un BOM (ver LESSONS).
- Compilar y probar en una llamada posterior a las ediciones (ver LESSONS: carrera entre
  herramientas).

## Qué no se puede probar aquí

- El Test F compara el P2 contra números documentados del P1, no contra su salida; el P1 se prueba
  aparte con `tests/proyecto1.ps1` (necesita MSYS2 y Free Pascal; ver LESSONS sobre el `gcc` de FPC).
- El P1 en Linux o macOS y con otros compiladores (p. ej. MSVC): no verificado.
- Otras versiones de GHC o Racket, Linux y macOS: no verificado. El Test D es solo de Windows.
- La versión R7RS solo se ejecutó con Gauche 0.9.15. Usa únicamente bibliotecas `(scheme ...)` del
  estándar, pero en otros intérpretes R7RS (Chibi, Chicken con `r7rs`, Guile) no está verificada.
- Rendimiento (el caso 80/50/1500 son ~6700 pasos RK4 por integración, ~15 integraciones en la
  bisección) no tiene umbral de test.
