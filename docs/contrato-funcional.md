# Contrato funcional (Proyecto 2: Haskell, Racket Scheme y Scheme R7RS)

Contrato compartido por `proyecto2/haskell/`, `proyecto2/racket-scheme/` (Racket Scheme) y
`proyecto2/scheme/` (Scheme estándar R7RS: solo bibliotecas `(scheme ...)`, sin nada propio de
Racket). Las dos versiones de Scheme usan los mismos nombres de funciones. Resuelve el **mismo problema**
que el Proyecto 1 (ver `modelo-matematico.md` y `algoritmo.md`), pero con el paradigma
**funcional**: núcleo puro e inmutable, y la E/S confinada a un borde delgado.
Enunciado oficial: `Proyectos_Proyecto_2026-2-1.pdf` (Haskell y Scheme). La función matemática
que describen los programas está en `funcion-matematica.md`.

## Principios

- **Núcleo puro**: física, RK4, integración y bisección no hacen E/S ni mutación observable.
- **Datos inmutables**: `data` en Haskell, `struct` sin campos mutables en Racket Scheme y
  `define-record-type` sin modificadores en Scheme R7RS.
- **Sin banderas de control** (`verbose`): `integrarCaida` siempre construye la tabla.
- **Solo acoplamiento de datos**: todo entra y sale por argumentos y valores de retorno.
- **Errores como valores**: la validación devuelve `Either String a` (Haskell) o
  `valido`/`invalido` (los dos Scheme), nunca lanza excepciones.
- **Borde impuro**: `leerEntrada`, `mostrarTabla`, `mostrarSalida` y `main`. Los textos se
  construyen con funciones puras (`formatearTabla`, `formatearSalida`) y el borde solo los imprime.
- El bucle de integración es **recursión de cola** (`avanzar` en Haskell, `let` con nombre en
  los dos Scheme) con un acumulador local de filas. Es la misma lógica numérica del `while` del P1
  expresada sin variables mutables; lo funcional del diseño está en la pureza, la inmutabilidad y
  los errores como valores, no en haber cambiado el algoritmo. Una versión con `iterate` y
  `takeWhile` es posible; no se usó para mantener el mismo recorte del último paso y el mismo
  muestreo de filas que el P1.

## Constantes congeladas (iguales a `algoritmo.md`)

| Haskell | Racket Scheme y Scheme R7RS | Valor | Notas |
|---|---|---|---|
| `gravedad` | `gravedad` | `9.81` | m/s² |
| `hPaso` | `h-paso` | `0.1` | s, paso RK4 |
| `vMeta` | `v-meta` | `20/9` | m/s (8 km/h) |
| `tolV` | `tol-v` | `0.05` | m/s |
| `betaLo` | `beta-lo` | `1.0` | N·s/m |
| `zEstable` | `z-estable` | `2.0` | $\beta_{hi} = z_{\mathrm{Estable}} \cdot W / (g \cdot h)$ |
| `maxIterBeta` | `max-iter-beta` | `60` | |
| `imprimirCada` | `imprimir-cada` | `50` | |
| `maxPasos` | `max-pasos` | `200000` | |
| `kmhPorMs` | `kmh-por-ms` | `3.6` | conversión m/s a km/h |

$\beta_{hi}$ **no** es constante: `betaHi w g h` implementa $\beta_{hi} = z_{\mathrm{Estable}} \cdot W / (g \cdot h)$ (2600.0 para $W = 1275.3$).

## Tipos

| Tipo | Campos |
|---|---|
| `Modo` | `Simular beta` (con $0 < \beta \le \beta_{hi}$) o `BuscarBeta`. Haskell: `data Modo`. Scheme: `(simular beta)` o el símbolo `'buscar`. |
| `Entrada` | `masaParacaidista`, `masaImpedimenta`, `altura`, `modo` |
| `Fila` | `t`, `v`, `x` |
| `ResultadoCaida` | `aterrizo`, `tSuelo`, `vSuelo`, `xSuelo`, `pasos`, `filas` (lista) |
| `BusquedaBeta` | tipo suma: `BetaEncontrada beta`, `BetaAproximada beta` o `SinBracket`. Scheme: registros `beta-encontrada`, `beta-aproximada`, `sin-bracket`. |
| `Ajuste` | `BetaDada`, `BetaEncontrado` o `BetaAproximado`. Scheme: los símbolos `'dado`, `'encontrado`, `'aproximado`. |
| `Simulacion` | `w`, `beta`, `ajuste`, `resultado` |

Decisiones de tipos:

- `Modo` lleva `beta` solo cuando se simula: no existe el estado ilegal "beta en modo buscar".
- `BusquedaBeta` es un tipo suma, así que no existe "beta no encontrado con un beta que nunca se
  evaluó": sin bracket no hay beta.
- `ResultadoCaida` conserva el `Bool` `aterrizo`. En los dos casos `tSuelo`, `vSuelo` y `xSuelo`
  son el último estado calculado y tienen sentido; `aterrizo` es `True` solo si se llegó a
  $x = H$ con $v \ge 0$. Una caída que diverge (beta inestable) o que agota `maxPasos` no aterriza.

## Funciones del núcleo (puras)

| Haskell | Racket Scheme y Scheme R7RS | Firma (Haskell) | Responsabilidad |
|---|---|---|---|
| `pesoTotal` | `peso-total` | `Double -> Double -> Double -> Double` (`mp mi g`) | $W = (m_p + m_i)\cdot g$ |
| `fVelocidad` | `f-velocidad` | `Double -> Double -> Double -> Double -> Double` (`v g beta w`) | $dv/dt = g - (\beta\cdot g/W)\cdot v$ |
| `pasoRk4` | `paso-rk4` | `Double -> Double -> Double -> Double -> Double -> Double -> (Double, Double)` (`h v x g beta w`) | Un paso RK4 acoplado, devuelve `(vSig, xSig)` |
| `integrarCaida` | `integrar-caida` | `Double -> Double -> Double -> Double -> Double -> ResultadoCaida` (`w beta altura g h`) | Integra hasta $x \ge H$, recorta el último paso, construye la tabla |
| `betaHi` | `beta-hi` | `Double -> Double -> Double -> Double` (`w g h`) | Extremo superior estable de la bisección |
| `buscarBeta` | `buscar-beta` | `Double -> Double -> Double -> Double -> Double -> Double -> BusquedaBeta` (`w altura g h vMeta tolV`) | Bisección pura de beta |
| `vAnalitica` | `v-analitica` | `Double -> Double -> Double -> Double -> Double` (`t w beta g`) | $v(t)$ cerrada |
| `xAnalitica` | `x-analitica` | igual | $x(t)$ cerrada |
| `resolverCaida` | `resolver-caida` | `Entrada -> Either String Simulacion` | Compone W, beta (dado o buscado) e integración final; error si `beta > beta_hi` o no hay bracket |

Reglas numéricas (idénticas a P1):

- $x_{\mathrm{Analitica}}(t) = \frac{w}{\beta}\left(t + \tau e^{-\beta g t/w} - \tau\right)$, con
  $\tau = w/(\beta g)$, es la forma del enunciado oficial (cumple $dx/dt = v$).

- `pasoRk4`: $k_1^v = hf(v)$, $k_1^x = hv$, $k_2^v = hf(v + k_1^v/2)$,
  $k_2^x = h(v + k_1^v/2)$, $k_3^v = hf(v + k_2^v/2)$, $k_3^x = h(v + k_2^v/2)$,
  $k_4^v = hf(v + k_3^v)$, $k_4^x = h(v + k_3^v)$;
  $v_{\mathrm{sig}} = v + (k_1^v + 2k_2^v + 2k_3^v + k_4^v)/6$,
  $x_{\mathrm{sig}} = x + (k_1^x + 2k_2^x + 2k_3^x + k_4^x)/6$.
- `integrarCaida`: fila inicial $(0, 0, 0)$; mientras no aterrice y `i < maxPasos`: paso completo;
  si $x_{\mathrm{sig}} \ge H$, $\mathrm{frac} = (H - x)/(x_{\mathrm{sig}} - x)$ y se **rehace** el paso con $h\cdot\mathrm{frac}$ desde
  el mismo `(v, x)`, sumando `h·frac` al tiempo; se registra fila si aterrizó o `i mod imprimirCada == 0`
  (con `i` ya incrementado). `pasos` cuenta también el paso recortado. El resultado solo cuenta
  como aterrizaje si el estado recortado tiene $v \ge 0$: con un beta fuera de la zona estable de
  RK4 la velocidad diverge y el recorte daría un suelo falso (beta = 5000 daba `v = −6572 m/s`).
- `buscarBeta`: `lo = betaLo`, `hi = betaHi`; se evalúa `vSuelo` en `lo` y `hi`; solo si
  $(v_{lo} - v_{\mathrm{meta}})(v_{hi} - v_{\mathrm{meta}}) \le 0$ se bisecta (máx. `maxIterBeta`); se acepta si
  $|v_{\mathrm{suelo}} - v_{\mathrm{meta}}| \le \mathrm{tol}_v$; si $v_{\mathrm{suelo}} > v_{\mathrm{meta}}$ sube `lo`, si no baja `hi`. Resultado:
  `BetaEncontrada beta` si cumple la tolerancia; `BetaAproximada beta` si se agotan las
  iteraciones (`beta` es el último punto medio evaluado); `SinBracket` si no hay bracket.
- `resolverCaida`: con `Simular beta` rechaza `beta > beta_hi` (`Left`); con `BuscarBeta` busca
  beta, **vuelve a integrar** con esa beta para la tabla y devuelve `Left` si no hay bracket.
  Mensajes: `Valor invalido: beta debe ser <= beta_hi = 2600.00 N*s/m (limite de estabilidad de RK4)`
  y `Sin solucion: ningun beta en [1.00, 2600.00] alcanza la velocidad meta`.

## Validación (pura)

| Haskell | Racket Scheme y Scheme R7RS | Regla |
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

| Haskell | Racket Scheme y Scheme R7RS | Responsabilidad |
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
`formatear-real` (módulos `Formato.hs`, `formato.rkt` y `caida/formato.sld`), que redondea el **valor binario exacto**
al más cercano, lleva los empates exactos al dígito **par**, siempre escribe el cero antes del punto
y escribe el **cero negativo sin signo**. Así 80.675 da `80.67` (se guarda como 80.67499…), 1.015
da `1.01`, 80.125 da `80.12` y `-0` o `-0.0` dan `0.00`; un negativo que redondea a cero conserva el
signo (`-0.001` da `-0.00`), como `printf` de C. Las tres implementaciones convierten el `Double` a
un racional exacto (`toRational`, `inexact->exact` y `flotante->exacto`) y redondean con `round`,
que en los tres lleva los empates al par. No se usan `printf` de Haskell (redondea los dígitos
decimales más cortos: 80.675 daba `80.68`), `real->decimal-string` de Racket (escribe `-0.00`) ni
`exact` de R7RS sobre un flotante con decimales (el estándar permite que devuelva un racional
cercano: Gauche da `3227/40` para 80.675); `flotante->exacto` multiplica o divide por 2, que es
exacto, y solo aplica `exact` a enteros menores que $2^{53}$. Haskell y Racket coinciden entre sí
y con `printf` de C en 100 063 valores; la versión R7RS coincide con las otras dos en el Test D.

## Mapa de módulos

| Haskell (`proyecto2/haskell/`) | Racket Scheme (`proyecto2/racket-scheme/`) | Scheme R7RS (`proyecto2/scheme/`) | Contenido |
|---|---|---|---|
| `Constants.hs` | `constantes.rkt` | `caida/constantes.sld` | constantes |
| `Types.hs` | `tipos.rkt` | `caida/tipos.sld` | tipos |
| `Core.hs` | `nucleo.rkt` | `caida/nucleo.sld` | núcleo puro |
| `Validation.hs` | `validacion.rkt` | `caida/validacion.sld` | validación pura |
| `Formato.hs` | `formato.rkt` | `caida/formato.sld` | política de redondeo común (`formatearReal`) |
| `Presentation.hs` | `presentacion.rkt` | `caida/presentacion.sld` | formato y E/S de salida |
| `Input.hs` | `entrada.rkt` | `caida/entrada.sld` | `leerEntrada` |
| `Main.hs` | `main.rkt` | `main.scm` | orquestación |
| `TestMain.hs` | `tests/racket-scheme/*.rkt` | `tests/scheme/pruebas.scm` | tests |

Qué cambia entre las dos versiones de Scheme (el algoritmo y los nombres son los mismos):

| Racket Scheme | Scheme R7RS |
|---|---|
| `#lang racket/base`, `require`, `provide` | `define-library`, `import`, `export` |
| `struct ... #:transparent` | `define-record-type` |
| `~a` con `#:min-width`, `string-join`, `for/list` | funciones propias (`texto`, `unir`) y recursión |
| expresión regular `#px"..."` en `parsear-numero` | reconocedor a mano del mismo formato |
| `string-trim`, `read-line` con `'any` | `recortar` propio, `read-line` estándar |
| `eprintf`, `displayln`, `current-command-line-arguments` | `display` sobre `current-error-port`, `newline`, `command-line` |
| `inexact->exact` y `quotient/remainder` en `formatear-real` | `flotante->exacto`, `quotient` y `remainder` |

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

$W = 1275.3$ N; $\beta_{hi} = 2600.0$; $\beta \approx 569.53$ N·s/m;
$v_{\mathrm{suelo}} \approx 2.2392$ m/s $\approx 8.061$ km/h; $t_{\mathrm{suelo}} \approx 670.11$ s;
6702 pasos RK4, igual que el P1 con la misma entrada.
