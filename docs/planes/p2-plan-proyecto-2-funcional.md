---
name: Proyecto 2 funcional
overview: Agregar el Proyecto 2 oficial (Haskell + Scheme/Racket, núcleo puro + borde I/O) en este mismo repo, guiado por TDD con un harness ligero tomado de Ankar, más la documentación obligatoria del enunciado (nota técnica de IA, prompts, función matemática), sin tocar C/Pascal/Fortran.
todos:
  - id: toolchain
    content: Verificar/instalar toolchain (GHC y Racket vía winget/ghcup) y comprobar versiones; no continuar sin poder ejecutar tests
    status: completed
  - id: harness-ligero
    content: Crear AGENTS.md (reglas, gate, bucle TDD) + docs/harness/TESTING.md + docs/harness/LESSONS.md
    status: completed
  - id: docs-contrato
    content: Crear docs/contrato-funcional.md, docs/funcion-matematica.md, docs/nota-tecnica-ia.md, docs/prompt-proyecto-2.md
    status: completed
  - id: tdd-scheme
    content: "TDD Racket: tests rackunit A-C,E,F en rojo, luego src/scheme/ (nucleo puro + borde I/O) hasta verde"
    status: completed
  - id: tdd-haskell
    content: "TDD Haskell: TestMain.hs A-C,E,F en rojo, luego src/haskell/ con el mismo contrato hasta verde"
    status: completed
  - id: paridad-readme
    content: Test D (script de paridad Haskell vs Racket), README (P1 + P2), .gitignore, evidencia final y lista de archivos P1 tocados
    status: completed
isProject: false
---

# Proyecto 2 — Caída amortiguada (funcional), mismo repo, TDD

## Hallazgos de la revisión del enunciado oficial

Fuente: [docs/Proyectos_Proyecto_2026-2-1.pdf](docs/Proyectos_Proyecto_2026-2-1.pdf) (Proyectos 1 y 2 en un solo documento, Grupo 2).

Diferencias contra el prompt original y decisión tomada (confirmada por Matias):

- **Lenguajes**: oficial = Haskell y **Scheme** (no Python). Decisión: Haskell + **Racket** (dialecto de Scheme). Se elimina Python del alcance.
- **Un solo repo**: el PDF no dice nada de separar repos. Decisión: todo en este repo.
- **Documentación obligatoria extra** del P2: nota técnica de IA (nombre, versión libre/suscripción, tokens y costo en colones, justificación si hay varios asistentes), secuencia de prompts, y la **función matemática que describe los programas, escrita como en un libro de texto**.
- **Fecha de revisión**: lunes 7 de diciembre (el PDF dice "202", typo del año).
- Física, RK4, constantes y referencia 80/50/1500: sin cambios respecto al prompt (mismo problema que P1).
- Entrada: el PDF pide peso paracaidista, peso impedimenta y altura; el `modo` 1/2 se mantiene como extensión compatible con P1.

## Reglas del repo

- **No tocar**: `src/c/`, `src/pascal/`, `src/fortran/`, `docs/algoritmo.md`, `docs/modelo-matematico.md`, `docs/enunciado.md`, `docs/nassi-schneiderman/`.
- **Agregar**: `src/haskell/`, `src/scheme/`, `tests/`, `AGENTS.md`, `docs/harness/`, `docs/contrato-funcional.md`, `docs/funcion-matematica.md`, `docs/nota-tecnica-ia.md`, `docs/prompt-proyecto-2.md`.
- **Actualizar**: [README.md](README.md) y [.gitignore](.gitignore) (únicos archivos P1 tocados).
- Archivos UTF-8 sin BOM y LF; escribir con las herramientas del editor, no con `Set-Content`/`Out-File` de PowerShell (lección de Ankar).
- Constantes idénticas a [docs/algoritmo.md](docs/algoritmo.md): `g=9.81`, `h=0.1`, `v_meta=20/9`, `tol_v=0.05`, `beta_lo=1`, `z_estable=2`, `max_iter_beta=60`, `imprimir_cada=50`, `max_pasos=200000`, `beta_hi = 2*W/(g*h)` (nunca 5000 fijo).
- RK4 acoplado con `k4x = h*(v+k3v)`; recorte del último paso con `frac=(H-x)/(x_sig-x)` y segundo `paso_rk4(h*frac)` desde el mismo `(v,x)`; bisección con chequeo de bracket; en modo 2 se re-integra con la beta hallada para la tabla (igual que [src/c/main.c](src/c/main.c)).

## Harness ligero (tomado de Ankar, MtGhozt/Ankar)

Se replica lo esencial del harness, adaptado a Haskell/Racket:

- `AGENTS.md`: leer antes de empezar (este archivo, `docs/harness/LESSONS.md`, `docs/algoritmo.md`, `docs/contrato-funcional.md`); reglas duras (no tocar P1, núcleo sin I/O, sin `verbose`, sin globals mutables, sin `beta_hi` fijo); salida corta; un commit por paso si el repo es git y sin push salvo petición.
- **Gate** (todo verde antes de cada commit):
  1. `raco test tests/scheme`
  2. `ghc -O2 -o test-caida TestMain.hs` y `./test-caida` (desde `src/haskell`)
  3. `pwsh tests/paridad.ps1` (Test D)
  4. Comprobación de P1 intacto: `git diff --stat -- src/c src/pascal src/fortran docs/algoritmo.md` vacío (si hay git)
- **Bucle TDD**: (1) escribir primero el test y verlo fallar por la razón correcta; (2) cambio mínimo para ponerlo en verde; (3) gate completo; (4) lógica en funciones puras y borde I/O delgado; (5) lo no verificable se reporta como "no verificado".
- `docs/harness/TESTING.md`: gate, qué se testea y cómo, tolerancias, qué no se puede probar. `docs/harness/LESSONS.md`: entradas con síntoma, causa raíz, fix y guard (arranca con las lecciones del P1: `beta_hi=5000` divergía a v≈-6572 m/s).

## Arquitectura (puro vs borde)

```mermaid
flowchart TD
  mainIO[main I/O] --> leerEntrada
  mainIO --> pesoTotal
  mainIO --> buscarBeta
  buscarBeta --> integrarCaida
  mainIO --> integrarCaida
  integrarCaida --> pasoRk4
  pasoRk4 --> fVelocidad
  mainIO --> mostrarTabla
  mainIO --> mostrarSalida
  mostrarTabla --> vAnalitica
  mostrarTabla --> xAnalitica
```

Núcleo puro: `pesoTotal`, `fVelocidad`, `pasoRk4`, `integrarCaida`, `buscarBeta`, `vAnalitica`, `xAnalitica`. Borde impuro: `leerEntrada`, `mostrarTabla`, `mostrarSalida`, `main`. La tabla se construye siempre (sin `verbose`). Datos inmutables: `data`/records en Haskell, `struct` inmutables en Racket. Integración con bucle recursivo de cola (`go` / named `let`), no traducción línea a línea de C.

## Layout de archivos

```
AGENTS.md
docs/harness/{TESTING,LESSONS}.md
docs/{contrato-funcional,funcion-matematica,nota-tecnica-ia,prompt-proyecto-2}.md
src/scheme/   constantes.rkt  tipos.rkt  nucleo.rkt  presentacion.rkt  main.rkt
src/haskell/  Constants.hs  Types.hs  Core.hs  Presentation.hs  Main.hs  TestMain.hs
tests/scheme/ test-analitica.rkt  test-investigacion.rkt  test-beta-hi.rkt  test-validacion.rkt  test-paridad-p1.rkt
tests/paridad.ps1   # Test D: mismo stdin a ambos ejecutables, compara beta, v_suelo, t_suelo, pasos
```

Ejecución:

```powershell
racket src/scheme/main.rkt            # entrada: 2 80 50 1500
raco test tests/scheme
cd src/haskell; ghc -O2 -o caida Main.hs; ./caida
```

## Documentos

- [docs/contrato-funcional.md](docs/contrato-funcional.md): constantes, tipos (`Entrada`, `Fila`, `ResultadoCaida`, `BusquedaBeta`), firmas Haskell/Racket, reglas de acoplamiento, formato de salida idéntico a P1.
- [docs/funcion-matematica.md](docs/funcion-matematica.md): notación de libro de texto: v(t), x(t), sistema (v,x), paso RK4 como función \(\Phi_h\), tiempo/velocidad de aterrizaje como función de \(\beta\), \(\beta^* = \arg\{\,|v_{suelo}(\beta)-v_{meta}|\le tol\}\) por bisección, \(\beta_{hi}=2W/(gh)\).
- [docs/nota-tecnica-ia.md](docs/nota-tecnica-ia.md): plantilla con asistente usado (Cursor, modelo), tipo de plan, tokens y costo en colones, justificación; los datos de uso reales los llena Matias.
- [docs/prompt-proyecto-2.md](docs/prompt-proyecto-2.md): el prompt original **textual**, más una sección "Enmiendas por enunciado oficial" (Python → Scheme/Racket, harness TDD de Ankar, documentación extra) y la secuencia de prompts de seguimiento.

## Tests (TDD: se escriben primero)

- **A** analítica vs RK4 en filas de la tabla (error acotado).
- **B** modo 2 80/50/1500: `|v_suelo-20/9|<=0.05`, beta en 500..650, `|x_suelo-1500|` muy pequeño, `t_suelo≈670`.
- **C** `beta_hi≈2600` con `W=1275.3`; integración con `beta_hi` no diverge (`aterrizo`, `v_suelo>0`).
- **D** paridad Haskell ↔ Racket por `tests/paridad.ps1` (mismo stdin, comparar valores clave a tolerancia 1e-6).
- **E** validación: modo fuera de {1,2}, masa paracaidista <=0, impedimenta <0, altura <=0, beta <=0 en modo 1, entrada no numérica.
- **F** paridad con P1: beta≈569.53, v_suelo≈2.2392, t_suelo≈670.11 s, 6702 pasos (valores de [docs/revision-grupo.md](docs/revision-grupo.md)).

## Orden de ejecución

1. **Toolchain**: comprobar `ghc` y `racket` (hoy no están instalados); instalar con winget/ghcup y verificar versiones. Sin esto no se puede ejecutar el gate.
2. Harness ligero (AGENTS.md, TESTING.md, LESSONS.md).
3. Documentos de contrato y función matemática.
4. TDD Racket: tests en rojo, luego implementación hasta verde.
5. TDD Haskell: igual, con el mismo contrato.
6. Test D, README, `.gitignore`, `docs/nota-tecnica-ia.md` y `docs/prompt-proyecto-2.md`.
7. Reporte: salida modo 2 (W=1275.3, beta_hi=2600, beta≈569.5, v_suelo≈2.239, t_suelo≈670), evidencia de cada gate, archivos P1 tocados (solo README y .gitignore), y lo no verificado.

## Evidencia al cerrar

- `raco test`, `TestMain` de Haskell y `paridad.ps1` en verde.
- Corrida real del caso 80/50/1500 en modo 2 con ambos ejecutables.
