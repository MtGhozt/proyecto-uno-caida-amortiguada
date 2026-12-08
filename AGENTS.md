# Caída amortiguada: guía para agentes

Repositorio de los Proyectos programados 1 y 2 (IC4700 Lenguajes de Programación, Grupo 2).

- **Proyecto 1** (imperativo, programación estructurada): `proyecto1/c`, `proyecto1/pascal`,
  `proyecto1/fortran`.
- **Proyecto 2** (funcional): `proyecto2/haskell`, `proyecto2/racket-scheme` (Racket Scheme) y
  `proyecto2/scheme` (Scheme estándar R7RS). Enunciado oficial:
  `docs/instrucciones/Proyectos_Proyecto_2026-2-1.pdf`.

Harness ligero tomado de Ankar (MtGhozt/Ankar): leer, probar primero, gate, lecciones.

## Antes de empezar

1. Leer este archivo y `docs/harness/LESSONS.md` (errores que no se repiten).
2. Leer `docs/algoritmo.md` (contrato P1, constantes congeladas) y `docs/contrato-funcional.md` (P2).
3. Leer `docs/harness/TESTING.md`: el gate, tolerancias y qué no se puede probar.
4. `git status` y `git log --oneline -10`: saber qué rama y qué hay sin commit.

## Mapa del repo

| Ruta | Contenido |
|---|---|
| `proyecto1/c`, `proyecto1/pascal`, `proyecto1/fortran` | Proyecto 1. No se tocan. |
| `proyecto2/racket-scheme/` | P2 en Racket Scheme: `constantes.rkt`, `tipos.rkt`, `nucleo.rkt` (puro), `validacion.rkt` (puro), `formato.rkt` (puro), `presentacion.rkt`, `entrada.rkt`, `main.rkt` |
| `proyecto2/scheme/` | P2 en Scheme estándar R7RS (solo bibliotecas `(scheme ...)`): `caida/*.sld` con los mismos módulos y `main.scm` |
| `proyecto2/haskell/` | P2 en Haskell: `Constants`, `Types`, `Core` (puro), `Validation` (puro), `Formato` (puro), `Presentation`, `Input`, `Main`, `TestMain` |
| `tests/racket-scheme/` | Tests rackunit A, B, C, E, F y presentación (Racket Scheme) |
| `tests/scheme/pruebas.scm` | Los mismos tests en R7RS, sin rackunit (Scheme estándar) |
| `tests/paridad.ps1` | Test D: Haskell, Racket Scheme y Scheme R7RS con la misma entrada |
| `tests/proyecto1.ps1` | Prueba del P1: C, Pascal y Fortran con la misma entrada |
| `docs/contrato-funcional.md` | Tipos, firmas y reglas del P2 |
| `docs/funcion-matematica.md` | La función que describen los programas, en notación de libro |
| `docs/nota-tecnica/`, `docs/prompt-proyecto-2.md`, `docs/prompts-proyecto-1.md` | Documentación obligatoria: notas técnicas y prompts textuales (P1 y P2) |
| `docs/harness/` | Este harness |

## Reglas duras

- **No tocar el Proyecto 1** desde el trabajo del P2: `proyecto1/`, `docs/algoritmo.md`,
  `docs/modelo-matematico.md`, `docs/instrucciones/enunciado.md`, `docs/diagramas/`. Solo se
  actualizan `README.md` y `.gitignore`.
- La física no cambia: mismas constantes que `docs/algoritmo.md`; $\beta_{hi} = 2W/(gh)$,
  nunca un valor fijo (5000 diverge, ver LESSONS).
- Núcleo puro: ninguna función de cálculo hace E/S ni recibe banderas tipo `verbose`; la tabla se
  construye siempre. La E/S vive solo en `leerEntrada`, `mostrarTabla`, `mostrarSalida`, `main`.
- Datos inmutables, sin variables globales mutables, sin OOP como arquitectura.
- Solo acoplamiento de datos entre funciones; una responsabilidad por función; sin números
  mágicos (constantes con nombre).
- Haskell, Racket Scheme y Scheme R7RS deben dar exactamente la misma salida de texto (Test D).
- `proyecto2/scheme` solo usa R7RS: nada de Racket ni de extensiones de Gauche. No usar `exact`
  sobre flotantes con decimales (en Gauche da el racional más simple, no el valor binario; ver
  LESSONS): para eso está `flotante->exacto`.
- Solo los tres datos del enunciado (peso, impedimenta, altura); `--beta X` es opcional y se
  rechaza si $X > \beta_{hi}$. Un aterrizaje exige $v \ge 0$.
- Archivos UTF-8 sin BOM y LF. No escribirlos con `Set-Content`, `Out-File` ni `>` de PowerShell
  (escriben UTF-16 o BOM); usar las herramientas del editor.
- Nunca afirmar que algo funciona si no se ejecutó; lo no verificado se reporta como
  "no verificado".
- El trabajo queda en la rama local; push solo si Matias lo pide. `git add` solo de los archivos
  del paso, nunca `git add -A`.

## Gate (antes de cada commit)

Con Racket, GHC y Gauche (`gosh`) en el PATH (ver `docs/harness/TESTING.md`):

```powershell
raco test tests/racket-scheme
gosh -r7 -I proyecto2/scheme tests/scheme/pruebas.scm
cd proyecto2/haskell; ghc -O2 -Wall -o test-caida TestMain.hs; ./test-caida; cd ../..
powershell -ExecutionPolicy Bypass -File tests/paridad.ps1
git diff --stat -- proyecto1 docs/algoritmo.md docs/modelo-matematico.md
```

Todo verde, y el último comando sin salida (P1 intacto).

## Bucle TDD

1. Primero el test: escribirlo, correrlo y ver que **falla por la razón correcta** (no por un
   error de sintaxis o un módulo inexistente a medias).
2. Cambio mínimo para ponerlo en verde. Sin refactors de paso.
3. Gate completo.
4. Lógica en funciones puras que se prueban directo; la E/S queda delgada.
5. Lo que no se puede probar sin ejecutar a mano va al reporte como "no verificado".
6. Un bug nuevo empieza con un test que lo reproduce.

## Después de cada tarea

- Agregar los prompts nuevos del usuario, textuales, a `docs/prompt-proyecto-2.md` (o a
  `docs/prompts-proyecto-1.md` si es del P1). El enunciado exige la secuencia completa.
- Agregar a `docs/harness/LESSONS.md` toda equivocación que costó tiempo (síntoma, causa raíz,
  fix, guard).
- Actualizar `docs/contrato-funcional.md` si cambia una firma, y `docs/harness/TESTING.md` si
  aparece un patrón de test nuevo.
- Mantener cada archivo breve: reemplazar líneas viejas en vez de acumular.
