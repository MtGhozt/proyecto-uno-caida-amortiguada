# Contrato funcional (Proyecto 2: Haskell y Scheme/Racket)

Contrato compartido por `proyecto2/haskell/` y `proyecto2/scheme/` (Racket). Resuelve el **mismo problema**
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
- El bucle de integración es **recursión de cola** (`avanzar` en Haskell, `let` con nombre en
  Racket) con un acumulador local de filas. Es la misma lógica numérica del `while` del P1
  expresada sin variables mutables; lo funcional del diseño está en la pureza, la inmutabilidad y
  los errores como valores, no en haber cambiado el algoritmo. Una versión con `iterate` y
  `takeWhile` es posible; no se usó para mantener el mismo recorte del último paso y el mismo
  muestreo de filas que el P1.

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
| `Modo` | `Simular beta` (con `0 < beta <= beta_hi`) o `BuscarBeta`. Haskell: `data Modo`. Racket: `(simular beta)` o el símbolo `'buscar`. |
| `Entrada` | `masaParacaidista`, `masaImpedimenta`, `altura`, `modo` |
| `Fila` | `t`, `v`, `x` |
| `ResultadoCaida` | `aterrizo`, `tSuelo`, `vSuelo`, `xSuelo`, `pasos`, `filas` (lista) |
| `BusquedaBeta` | tipo suma: `BetaEncontrada beta`, `BetaAproximada beta` o `SinBracket`. Racket: structs `beta-encontrada`, `beta-aproximada`, `sin-bracket`. |
| `Ajuste` | `BetaDada`, `BetaEncontrado` o `BetaAproximado`. Racket: los símbolos `'dado`, `'encontrado`, `'aproximado`. |
| `Simulacion` | `w`, `beta`, `ajuste`, `resultado` |

Decisiones de tipos:

- `Modo` lleva `beta` solo cuando se simula: no existe el estado ilegal "beta en modo buscar".
- `BusquedaBeta` es un tipo suma, así que no existe "beta no encontrado con un beta que nunca se
  evaluó": sin bracket no hay beta.
- `ResultadoCaida` conserva el `Bool` `aterrizo`. En los dos casos `tSuelo`, `vSuelo` y `xSuelo`
  son el último estado calculado y tienen sentido; `aterrizo` es `True` solo si se llegó a
  `x = H` con `v >= 0`. Una caída que diverge (beta inestable) o que agota `maxPasos` no aterriza.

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
| `resolverCaida` | `resolver-caida` | `Entrada -> Either String Simulacion` | Compone W, beta (dado o buscado) e integración final; error si `beta > beta_hi` o no hay bracket |

Reglas numéricas (idénticas a P1):

- `xAnalitica t w beta g = (w/beta) * (t + tau * exp(-beta*g*t/w) - tau)` con `tau = w/(beta*g)`,
  la forma del enunciado oficial (cumple dx/dt = v).

- `pasoRk4`: `k1v = h f(v)`, `k1x = h v`, `k2v = h f(v + k1v/2)`, `k2x = h (v + k1v/2)`,
  `k3v = h f(v + k2v/2)`, `k3x = h (v + k2v/2)`, `k4v = h f(v + k3v)`, `k4x = h (v + k3v)`;
  `vSig = v + (k1v + 2 k2v + 2 k3v + k4v)/6`, `xSig = x + (k1x + 2 k2x + 2 k3x + k4x)/6`.
- `integrarCaida`: fila inicial `(0, 0, 0)`; mientras no aterrice y `i < maxPasos`: paso completo;
  si `xSig >= altura`, `frac = (altura − x)/(xSig − x)` y se **rehace** el paso con `h·frac` desde
  el mismo `(v, x)`, sumando `h·frac` al tiempo; se registra fila si aterrizó o `i mod imprimirCada == 0`
  (con `i` ya incrementado). `pasos` cuenta también el paso recortado. El resultado solo cuenta
  como aterrizaje si el estado recortado tiene `v >= 0`: con un beta fuera de la zona estable de
  RK4 la velocidad diverge y el recorte daría un suelo falso (beta = 5000 daba `v = −6572 m/s`).
- `buscarBeta`: `lo = betaLo`, `hi = betaHi`; se evalúa `vSuelo` en `lo` y `hi`; solo si
  `(vLo − vMeta)(vHi − vMeta) <= 0` se bisecta (máx. `maxIterBeta`); se acepta si
  `|vSuelo − vMeta| <= tolV`; si `vSuelo > vMeta` sube `lo`, si no baja `hi`. Resultado:
  `BetaEncontrada beta` si cumple la tolerancia; `BetaAproximada beta` si se agotan las
  iteraciones (`beta` es el último punto medio evaluado); `SinBracket` si no hay bracket.
- `resolverCaida`: con `Simular beta` rechaza `beta > beta_hi` (`Left`); con `BuscarBeta` busca
  beta, **vuelve a integrar** con esa beta para la tabla y devuelve `Left` si no hay bracket.
  Mensajes: `Valor invalido: beta debe ser <= beta_hi = 2600.00 N*s/m (limite de estabilidad de RK4)`
  y `Sin solucion: ningun beta en [1.00, 2600.00] alcanza la velocidad meta`.

## Validación (pura)

| Haskell | Racket | Regla |
|---|---|---|
| `parsearNumero` | `parsear-numero` | texto a real finito; si no, error |
| `validarMasaParacaidista` | `validar-masa-paracaidista` | número > 0 |
| `validarMasaImpedimenta` | `validar-masa-impedimenta` | número ≥ 0 |
| `validarAltura` | `validar-altura` | número > 0 |
| `validarBeta` | `validar-beta` | número > 0 (solo con `--beta`) |
| `parsearArgumentos` | `parsear-argumentos` | `[]` → buscar beta; `["--beta", x]` → simular con `x`; otra cosa → error |

`parsearNumero` acepta solo `-?[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?` y que sea finito. En Haskell es
un parser a mano porque `readMaybe` aceptaría también `0x10`, `- 5`, `(5)`, `NaN` e `Infinity`.

Mensaje de error: `Valor invalido: <campo>` (campo: `masa del paracaidista`,
`masa de la impedimenta`, `altura`, `beta`), igual que P1; y
`Argumentos invalidos: use sin argumentos o --beta <valor>`.

## Borde impuro

| Haskell | Racket | Responsabilidad |
|---|---|---|
| `leerEntrada :: Modo -> IO (Either String Entrada)` | `leer-entrada` | Pedir y validar campo por campo (una línea por dato) |
| `formatearReal :: Double -> Int -> String` (`x decimales`) | `formatear-real` | **Pura**: un número con la política de redondeo común (abajo) |
| `formatearTabla`, `formatearSalida` | `formatear-tabla`, `formatear-salida` | **Puras**: construyen el texto |
| `mostrarTabla`, `mostrarSalida` | `mostrar-tabla`, `mostrar-salida` | Imprimir ese texto |
| `main` | `main` | Orquestar; devuelve el código de salida 0 o 1 |

El enunciado pide tres datos: **peso del paracaidista, peso de la impedimenta y altura**. Se piden
en ese orden, una línea por dato. Caso de referencia: `80`, `50`, `1500`. Sin argumentos el
programa **busca beta**. El argumento opcional `--beta X` simula con ese beta (modo extra heredado
del contrato del P1 y útil para comprobar un beta concreto).

Formato de salida idéntico a `proyecto1/c/main.c`: tabla con columnas de 10 y 12 caracteres
(t con 2 decimales, el resto con 6) y marca `   [suelo]` en la última fila; resumen con
`=== Resultado ===`, masas, `W`, `H`, beta, `t_suelo`, `x_suelo`, `v_suelo` (m/s y km/h) y
`pasos RK4`. Si no aterriza: mensaje en stderr, código 1, sin tabla. Si la búsqueda agota las
iteraciones se avisa (`BetaAproximada`) y se imprime igual.

**Política de redondeo (común con el P1):** cada número se escribe con `formatearReal` /
`formatear-real` (módulos `Formato.hs` y `formato.rkt`), que redondea el **valor binario exacto**
al más cercano, lleva los empates exactos al dígito **par**, siempre escribe el cero antes del punto
y escribe el **cero negativo sin signo**. Así 80.675 da `80.67` (se guarda como 80.67499…), 1.015
da `1.01`, 80.125 da `80.12` y `-0` o `-0.0` dan `0.00`; un negativo que redondea a cero conserva el
signo (`-0.001` da `-0.00`), como `printf` de C. Ambas implementaciones convierten el `Double` a un
racional exacto (`toRational` / `inexact->exact`) y redondean con `round`, que en los dos lenguajes
lleva los empates al par. No se usan `printf` de Haskell (redondea los dígitos decimales más cortos:
80.675 daba `80.68`) ni `real->decimal-string` de Racket (escribe `-0.00`). En 100 063 valores
coinciden entre sí y con `printf` de C.

## Mapa de módulos

| Haskell (`proyecto2/haskell/`) | Racket (`proyecto2/scheme/`) | Contenido |
|---|---|---|
| `Constants.hs` | `constantes.rkt` | constantes |
| `Types.hs` | `tipos.rkt` | tipos |
| `Core.hs` | `nucleo.rkt` | núcleo puro |
| `Validation.hs` | `validacion.rkt` | validación pura |
| `Formato.hs` | `formato.rkt` | política de redondeo común (`formatearReal`) |
| `Presentation.hs` | `presentacion.rkt` | formato y E/S de salida |
| `Input.hs` | `entrada.rkt` | `leerEntrada` |
| `Main.hs` | `main.rkt` | orquestación |
| `TestMain.hs` | `tests/scheme/*.rkt` | tests |

## Límites conocidos del diseño

- Las firmas del núcleo son listas posicionales de `Double` (`pasoRk4` y `buscarBeta` reciben 6).
  Es fácil intercambiar `w` y `beta` sin que el compilador lo note; lo cubren los tests. Un
  `newtype` por magnitud o un registro de parámetros lo evitaría.
- `g` y `h` entran como argumentos, pero `maxPasos`, `imprimirCada`, `betaLo` y `maxIterBeta` se
  leen como constantes globales de `Constants`.
- `Presentation` importa `Core` solo para calcular las columnas analíticas de la tabla.
- `fVelocidad` pone el estado `v` primero, así que `pasoRk4` usa una función local en lugar de
  aplicación parcial.

## Resultado de referencia (buscar beta, 80 kg + 50 kg, 1500 m)

W = 1275.3 N; beta_hi = 2600.0; beta ≈ 569.53 N·s/m; v_suelo ≈ 2.2392 m/s ≈ 8.061 km/h;
t_suelo ≈ 670.11 s; 6702 pasos RK4 (`revision-grupo.md`).
