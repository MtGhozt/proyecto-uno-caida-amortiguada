# Testing (Proyecto 2)

## Toolchain (Windows)

Racket 9.3 y GHC 9.8.2 están instalados por usuario, fuera del PATH global. En cada terminal:

```powershell
$env:Path = "C:\Users\Matias\ghc\ghc-9.8.2-x86_64-unknown-mingw32\bin;C:\Users\Matias\Racket;" + $env:Path
```

`tests/paridad.ps1` agrega estas rutas por sí solo si `ghc` o `racket` no están en el PATH.
Se usa Windows PowerShell 5.1 (`powershell`), no `pwsh`.

## Gate

```powershell
raco test tests/scheme
cd src/haskell; ghc -O2 -o test-caida TestMain.hs; ./test-caida; cd ../..
powershell -ExecutionPolicy Bypass -File tests/paridad.ps1
git diff --stat -- src/c src/pascal src/fortran docs/algoritmo.md docs/modelo-matematico.md
```

## Qué se prueba

| Test | Qué comprueba | Dónde |
|---|---|---|
| A | RK4 contra la solución analítica en las filas de la tabla | `tests/scheme/test-analitica.rkt`, `TestMain.hs` |
| B | Modo 2, 80/50/1500: beta en 500..650, `abs(v_suelo - 20/9) <= 0.05`, `abs(x_suelo - 1500)` mínimo, t_suelo ≈ 670 | `test-investigacion.rkt`, `TestMain.hs` |
| C | `beta_hi ≈ 2600` para W = 1275.3 y la integración con `beta_hi` no diverge | `test-beta-hi.rkt`, `TestMain.hs` |
| D | Haskell y Racket: mismos beta, v_suelo, t_suelo, pasos (tolerancia 1e-6) | `tests/paridad.ps1` |
| E | Validación de entrada: modo, masas, altura, beta, texto no numérico | `test-validacion.rkt`, `TestMain.hs` |
| F | Paridad con P1: beta ≈ 569.53, v_suelo ≈ 2.2392, t_suelo ≈ 670.11, 6702 pasos (`docs/revision-grupo.md`) | `test-paridad-p1.rkt`, `TestMain.hs` |

## Tolerancias acordadas

- Analítica contra RK4 (A): error absoluto en `v` < 1e-4 m/s y en `x` < 1e-2 m en cada fila.
- Referencia P1 (F): beta ±0.05, v_suelo ±0.0005, t_suelo ±0.05 s, pasos exactos.
- Paridad Haskell y Racket (D): 1.5 unidades del último decimal impreso (1.5e-6 con 6 decimales,
  1.5e-4 para `t_suelo`, 1.5e-2 para el tiempo de la tabla); `pasos` y número de filas exactos.

## Patrones

- Lógica en funciones puras: se prueban llamándolas directo con valores.
- Validación (E): `validarModo`, `validarAltura`, etc. devuelven `Either String a` (Haskell) o
  `valido`/`invalido` (Racket); no se prueba leyendo stdin, solo estas funciones puras.
- Formato de salida: `formatearTabla` y `formatearSalida` son puras y se comparan contra el texto
  exacto esperado (mismos textos en `test-presentacion.rkt` y `TestMain.hs`).
- La E/S (`leerEntrada`, `mostrar*`, `main`) se verifica con la paridad extremo a extremo.
- `tests/paridad.ps1` pasa la entrada por archivos (`Start-Process -RedirectStandardInput`), no por
  `StandardInput`, que puede anteponer un BOM (ver LESSONS).

## Qué no se puede probar aquí

El formato exacto de impresión de Haskell y Racket puede diferir en el último decimal por el
redondeo de cada biblioteca; por eso D compara valores numéricos, no bytes.
Rendimiento (el caso 80/50/1500 son ~6700 pasos RK4 por integración, ~15 integraciones en la
bisección) no tiene umbral de test.
