-- | Constantes congeladas (iguales a docs/algoritmo.md y al Proyecto 1).
-- beta_hi NO es constante: se calcula con 'Core.betaHi'.
module Constants
  ( gravedad
  , hPaso
  , vMeta
  , tolV
  , betaLo
  , zEstable
  , maxIterBeta
  , imprimirCada
  , maxPasos
  , kmhPorMs
  ) where

-- | Gravedad [m/s^2].
gravedad :: Double
gravedad = 9.81

-- | Paso RK4 [s].
hPaso :: Double
hPaso = 0.1

-- | Velocidad meta al suelo: 8 km/h en m/s.
vMeta :: Double
vMeta = 20 / 9

-- | Tolerancia de v_suelo en la busqueda [m/s].
tolV :: Double
tolV = 0.05

-- | Extremo inferior de la biseccion [N*s/m].
betaLo :: Double
betaLo = 1.0

-- | Factor de estabilidad: beta_hi = zEstable * W / (g * h).
zEstable :: Double
zEstable = 2.0

-- | Iteraciones maximas de biseccion.
maxIterBeta :: Int
maxIterBeta = 60

-- | Una fila de tabla cada tantos pasos.
imprimirCada :: Int
imprimirCada = 50

-- | Pasos RK4 maximos por simulacion.
maxPasos :: Int
maxPasos = 200000

-- | Conversion de m/s a km/h.
kmhPorMs :: Double
kmhPorMs = 3.6
