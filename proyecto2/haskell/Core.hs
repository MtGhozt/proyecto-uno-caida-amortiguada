{-# LANGUAGE BangPatterns #-}

-- | Nucleo puro: fisica, RK4, integracion y biseccion. Sin IO ni mutacion.
module Core
  ( pesoTotal
  , fVelocidad
  , pasoRk4
  , integrarCaida
  , betaHi
  , buscarBeta
  , vAnalitica
  , xAnalitica
  , resolverCaida
  ) where

import Constants
import Formato (formatearReal)
import Types

-- | W = (mp + mi) * g [N].
pesoTotal :: Double -> Double -> Double -> Double
pesoTotal mp mi g = (mp + mi) * g

-- | dv/dt = g - (beta*g/W) * v (EDO autonoma: no depende de t).
-- Argumentos: v g beta w.
fVelocidad :: Double -> Double -> Double -> Double -> Double
fVelocidad v g beta w = g - (beta * g / w) * v

-- | Un paso RK4 acoplado de v' = f(v), x' = v. Devuelve (vSig, xSig).
-- Argumentos: h v x g beta w.
pasoRk4 :: Double -> Double -> Double -> Double -> Double -> Double -> (Double, Double)
pasoRk4 h v x g beta w = (vSig, xSig)
  where
    f u = fVelocidad u g beta w
    k1v = h * f v
    k1x = h * v
    k2v = h * f (v + k1v / 2)
    k2x = h * (v + k1v / 2)
    k3v = h * f (v + k2v / 2)
    k3x = h * (v + k2v / 2)
    k4v = h * f (v + k3v)
    k4x = h * (v + k3v)
    vSig = v + (k1v + 2 * k2v + 2 * k3v + k4v) / 6
    xSig = x + (k1x + 2 * k2x + 2 * k3x + k4x) / 6

-- | Integra hasta x >= altura; el ultimo paso se recorta a h*frac.
-- La tabla se construye siempre: fila inicial, cada 'imprimirCada' pasos y el aterrizaje.
-- Solo es aterrizaje si el estado final tiene v >= 0: con un beta fuera de la zona
-- estable de RK4 la velocidad diverge y el recorte daria un "suelo" falso.
-- Argumentos: w beta altura g h.
integrarCaida :: Double -> Double -> Double -> Double -> Double -> ResultadoCaida
integrarCaida w beta alt g h = avanzar 0 0 0 0 [Fila 0 0 0]
  where
    avanzar :: Double -> Double -> Double -> Int -> [Fila] -> ResultadoCaida
    avanzar !t !v !x !i acum
      | i >= maxPasos = ResultadoCaida False t v x i (reverse acum)
      | xPleno >= alt = aterrizar
      | otherwise = avanzar tSig vPleno xPleno iSig acumSig
      where
        (vPleno, xPleno) = pasoRk4 h v x g beta w
        tSig = t + h
        iSig = i + 1
        acumSig
          | iSig `rem` imprimirCada == 0 = Fila tSig vPleno xPleno : acum
          | otherwise = acum
        -- recorte del ultimo paso: se rehace con h*frac desde el mismo (v, x)
        frac = (alt - x) / (xPleno - x)
        paso = h * frac
        (vFin, xFin) = pasoRk4 paso v x g beta w
        tFin = t + paso
        aterrizar = ResultadoCaida (vFin >= 0) tFin vFin xFin iSig (reverse (Fila tFin vFin xFin : acum))

-- | Extremo superior estable de la biseccion: |h*lambda| = zEstable < 2.785.
-- Argumentos: w g h.
betaHi :: Double -> Double -> Double -> Double
betaHi w g h = zEstable * w / (g * h)

-- | Biseccion pura de beta tal que |v_suelo(beta) - vObjetivo| <= tol.
-- Mas beta => menor v_suelo. Argumentos: w altura g h vObjetivo tol.
buscarBeta :: Double -> Double -> Double -> Double -> Double -> Double -> BusquedaBeta
buscarBeta w alt g h vObjetivo tol
  | hayBracket = biseccion betaLo hi0 0
  | otherwise = SinBracket
  where
    vEn beta = vSuelo (integrarCaida w beta alt g h)
    hi0 = betaHi w g h
    hayBracket = (vEn betaLo - vObjetivo) * (vEn hi0 - vObjetivo) <= 0

    biseccion :: Double -> Double -> Int -> BusquedaBeta
    biseccion lo hi iter
      | abs (v - vObjetivo) <= tol = BetaEncontrada beta
      | iter + 1 >= maxIterBeta = BetaAproximada beta
      | v > vObjetivo = biseccion beta hi (iter + 1)
      | otherwise = biseccion lo beta (iter + 1)
      where
        beta = (lo + hi) / 2
        v = vEn beta

-- | v(t) = (W/beta) (1 - exp(-beta g t / W)). Argumentos: t w beta g.
vAnalitica :: Double -> Double -> Double -> Double -> Double
vAnalitica t w beta g = (w / beta) * (1 - exp (negate beta * g * t / w))

-- | x(t) = (W/beta) (t + (W/(beta g)) exp(-beta g t / W) - W/(beta g)).
-- Forma del enunciado oficial (el factor W/beta multiplica todo el parentesis).
-- Argumentos: t w beta g.
xAnalitica :: Double -> Double -> Double -> Double -> Double
xAnalitica t w beta g = (w / beta) * ((t + tau * exp (negate beta * g * t / w)) - tau)
  where
    tau = w / (beta * g)

dosDecimales :: Double -> String
dosDecimales x = formatearReal x 2

mensajeBetaInestable :: Double -> String
mensajeBetaInestable hi =
  "Valor invalido: beta debe ser <= beta_hi = " ++ dosDecimales hi
    ++ " N*s/m (limite de estabilidad de RK4)"

mensajeSinBracket :: Double -> String
mensajeSinBracket hi =
  "Sin solucion: ningun beta en [" ++ dosDecimales betaLo ++ ", " ++ dosDecimales hi
    ++ "] alcanza la velocidad meta"

-- | Compone W, beta (dado o buscado) y la integracion final para la tabla.
-- Un beta dado por encima de beta_hi o una busqueda sin bracket no tienen
-- resultado valido: se devuelven como 'Left' con el mensaje.
resolverCaida :: Entrada -> Either String Simulacion
resolverCaida e = case modo e of
  Simular b
    | b > hi -> Left (mensajeBetaInestable hi)
    | otherwise -> Right (conBeta b BetaDada)
  BuscarBeta -> case buscarBeta w (altura e) gravedad hPaso vMeta tolV of
    BetaEncontrada b -> Right (conBeta b BetaEncontrado)
    BetaAproximada b -> Right (conBeta b BetaAproximado)
    SinBracket -> Left (mensajeSinBracket hi)
  where
    w = pesoTotal (masaParacaidista e) (masaImpedimenta e) gravedad
    hi = betaHi w gravedad hPaso
    conBeta beta ajuste = Simulacion w beta ajuste (integrarCaida w beta (altura e) gravedad hPaso)
