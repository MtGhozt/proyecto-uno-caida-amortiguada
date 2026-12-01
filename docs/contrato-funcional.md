# Contrato funcional (Proyecto 2: Haskell y Scheme/Racket)

Contrato compartido por `src/haskell/` y `src/scheme/` (Racket). Resuelve el **mismo problema**
que el Proyecto 1 (ver `modelo-matematico.md` y `algoritmo.md`), pero con el paradigma
**funcional**: núcleo puro e inmutable, y la E/S confinada a un borde delgado.
Enunciado oficial: `Proyectos_Proyecto_2026-2-1.pdf` (Haskell y Scheme). La función matemática
que describen los programas está en `funcion-matematica.md`.

## Principios

- **Núcleo puro**: física, RK4, integración y bisección no hacen E/S ni mutación observable.
- **Datos inmutables**: `data` en Haskell, `struct` sin campos mutables en Racket.
- **Sin banderas de control** (`verbose`): `integrarCaida` siempre construye la tabla.
- **Solo acoplamiento de datos**: todo entra y sale por argumentos y valores de retorno.
- **Errores como valores**: la validación devuelve `Either String a` (Haskell) o
  `valido`/`invalido` (Racket), nunca lanza excepciones.
- **Borde impuro**: `leerEntrada`, `mostrarTabla`, `mostrarSalida` y `main`. Los textos se
  construyen con funciones puras (`formatearTabla`, `formatearSalida`) y el borde solo los imprime.
- El bucle de integración es **recursión de cola** (`go` en Haskell, `let` con nombre en Racket),
  con acumulador local de filas que se entrega ya terminado; no es una traducción de C.

## Constantes congeladas (iguales a `algoritmo.md`)

| Haskell | Racket | Valor | Notas |
|---|---|---|---|
| `gravedad` | `gravedad` | `9.81` | m/s² |
| `hPaso` | `h-paso` | `0.1` | s, paso RK4 |
| `vMeta` | `v-meta` | `20/9` | m/s (8 km/h) |
| `tolV` | `tol-v` | `0.05` | m/s |
| `betaLo` | `beta-lo` | `1.0` | N·s/m |
| `zEstable` | `z-estable` | `2.0` | `beta_hi = zEstable * W / (g * h)` |
| `maxIterBeta` | `max-iter-beta` | `60` | |
| `imprimirCada` | `imprimir-cada` | `50` | |
| `maxPasos` | `max-pasos` | `200000` | |
| `kmhPorMs` | `kmh-por-ms` | `3.6` | conversión m/s a km/h |

`beta_hi` **no** es constante: `betaHi w g h = zEstable * w / (g * h)` (2600.0 para W = 1275.3).

## Tipos

| Tipo | Campos |
|---|---|
| `Modo` | `Simular beta` (modo 1, con `beta > 0`) o `BuscarBeta` (modo 2). Haskell: `data Modo`. Racket: `(simular beta)` o el símbolo `'buscar`. |
| `Entrada` | `masaParacaidista`, `masaImpedimenta`, `altura`, `modo` |
| `Fila` | `t`, `v`, `x` |
| `ResultadoCaida` | `aterrizo`, `tSuelo`, `vSuelo`, `xSuelo`, `pasos`, `filas` (lista) |
| `BusquedaBeta` | `beta`, `encontrado` |
| `Simulacion` | `w`, `beta`, `encontrado`, `resultado` |

Como `Modo` lleva `beta` solo en modo 1, no existe el estado ilegal "beta en modo 2".

## Funciones del núcleo (puras)

| Haskell | Racket | Firma (Haskell) | Responsabilidad |
|---|---|---|---|
| `pesoTotal` | `peso-total` | `Double -> Double -> Double -> Double` (`mp mi g`) | W = (mp + mi)·g |
| `fVelocidad` | `f-velocidad` | `Double -> Double -> Double -> Double -> Double` (`v g beta w`) | dv/dt = g − (beta·g/W)·v |
| `pasoRk4` | `paso-rk4` | `Double -> Double -> Double -> Double -> Double -> Double -> (Double, Double)` (`h v x g beta w`) | Un paso RK4 acoplado, devuelve `(vSig, xSig)` |
| `integrarCaida` | `integrar-caida` | `Double -> Double -> Double -> Double -> Double -> ResultadoCaida` (`w beta altura g h`) | Integra hasta x ≥ H, recorta el último paso, construye la tabla |
| `betaHi` | `beta-hi` | `Double -> Double -> Double -> Double` (`w g h`) | Extremo superior estable de la bisección |
| `buscarBeta` | `buscar-beta` | `Double -> Double -> Double -> Double -> Double -> Double -> BusquedaBeta` (`w altura g h vMeta tolV`) | Bisección pura de beta |
| `vAnalitica` | `v-analitica` | `Double -> Double -> Double -> Double -> Double` (`t w beta g`) | v(t) cerrada |
| `xAnalitica` | `x-analitica` | igual | x(t) cerrada |
| `resolverCaida` | `resolver-caida` | `Entrada -> Simulacion` | Compone W, beta (dado o buscado) e integración final |

Reglas numéricas (idénticas a P1, salvo la fórmula analítica de `x`):

- `xAnalitica t w beta g = (w/beta) * (t + tau * exp(-beta*g*t/w) - tau)` con `tau = w/(beta*g)`,
  la forma del enunciado oficial (cumple dx/dt = v). El P1 usa una variante a la que le falta el
  factor `w/beta` en los dos últimos términos; es solo la columna analítica, no afecta a RK4.

- `pasoRk4`: `k1v = h f(v)`, `k1x = h v`, `k2v = h f(v + k1v/2)`, `k2x = h (v + k1v/2)`,
  `k3v = h f(v + k2v/2)`, `k3x = h (v + k2v/2)`, `k4v = h f(v + k3v)`, `k4x = h (v + k3v)`;
  `vSig = v + (k1v + 2 k2v + 2 k3v + k4v)/6`, `xSig = x + (k1x + 2 k2x + 2 k3x + k4x)/6`.
- `integrarCaida`: fila inicial `(0, 0, 0)`; mientras no aterrice y `i < maxPasos`: paso completo;
  si `xSig >= altura`, `frac = (altura − x)/(xSig − x)` y se **rehace** el paso con `h·frac` desde
  el mismo `(v, x)`, sumando `h·frac` al tiempo; se registra fila si aterrizó o `i mod imprimirCada == 0`
  (con `i` ya incrementado). `pasos` cuenta también el paso recortado.
- `buscarBeta`: `lo = betaLo`, `hi = betaHi`; se evalúa `vSuelo` en `lo` y `hi`; solo si
  `(vLo − vMeta)(vHi − vMeta) <= 0` se bisecta (máx. `maxIterBeta`); se acepta si
  `|vSuelo − vMeta| <= tolV`; si `vSuelo > vMeta` sube `lo`, si no baja `hi`. Si no hay
  bracket o no converge, `encontrado = False` y `beta` es el último punto medio evaluado.
- `resolverCaida`: modo 2 busca beta y luego **vuelve a integrar** con esa beta para la tabla.

## Validación (pura)

| Haskell | Racket | Regla |
|---|---|---|
| `parsearNumero` | `parsear-numero` | texto a real finito; si no, error |
| `validarModo` | `validar-modo` | solo `1` o `2` |
| `validarMasaParacaidista` | `validar-masa-paracaidista` | número > 0 |
| `validarMasaImpedimenta` | `validar-masa-impedimenta` | número ≥ 0 |
| `validarAltura` | `validar-altura` | número > 0 |
| `validarBeta` | `validar-beta` | número > 0 (solo modo 1) |

Mensaje de error: `Valor invalido: <campo>` (campo: `modo`, `masa del paracaidista`,
`masa de la impedimenta`, `altura`, `beta`), igual que P1.

## Borde impuro

| Haskell | Racket | Responsabilidad |
|---|---|---|
| `leerEntrada :: IO (Either String Entrada)` | `leer-entrada` | Pedir y validar campo por campo (una línea por dato) |
| `formatearTabla`, `formatearSalida` | `formatear-tabla`, `formatear-salida` | **Puras**: construyen el texto |
| `mostrarTabla`, `mostrarSalida` | `mostrar-tabla`, `mostrar-salida` | Imprimir ese texto |
| `main` | `main` | Orquestar; código de salida 0 o 1 |

Orden de entrada (una línea por dato): `modo`, `masa paracaidista`, `masa impedimenta`, `altura`,
y `beta` solo si el modo es 1. Caso de referencia: `2`, `80`, `50`, `1500`.

Formato de salida idéntico a `src/c/main.c`: tabla con `%10.2f %12.6f %12.6f %12.6f %12.6f` y marca
`   [suelo]` en la última fila; resumen con `=== Resultado ===`, masas, `W`, `H`, beta,
`t_suelo`, `x_suelo`, `v_suelo` (m/s y km/h) y `pasos RK4`. Si no aterriza: mensaje en stderr,
código 1, sin tabla.

## Mapa de módulos

| Haskell (`src/haskell/`) | Racket (`src/scheme/`) | Contenido |
|---|---|---|
| `Constants.hs` | `constantes.rkt` | constantes |
| `Types.hs` | `tipos.rkt` | tipos |
| `Core.hs` | `nucleo.rkt` | núcleo puro |
| `Validation.hs` | `validacion.rkt` | validación pura |
| `Presentation.hs` | `presentacion.rkt` | formato y E/S de salida |
| `Input.hs` | `entrada.rkt` | `leerEntrada` |
| `Main.hs` | `main.rkt` | orquestación |
| `TestMain.hs` | `tests/scheme/*.rkt` | tests |

## Resultado de referencia (modo 2, 80 kg + 50 kg, 1500 m)

W = 1275.3 N; beta_hi = 2600.0; beta ≈ 569.53 N·s/m; v_suelo ≈ 2.2392 m/s ≈ 8.061 km/h;
t_suelo ≈ 670.11 s; 6702 pasos RK4 (`revision-grupo.md`).
