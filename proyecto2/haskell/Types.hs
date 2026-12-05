-- | Tipos de datos del contrato funcional (docs/contrato-funcional.md).
-- Todos son inmutables.
module Types
  ( Modo (..)
  , Entrada (..)
  , Fila (..)
  , ResultadoCaida (..)
  , BusquedaBeta (..)
  , Ajuste (..)
  , Simulacion (..)
  ) where

-- | 'Simular' con un beta dado, o 'BuscarBeta' con la biseccion.
data Modo
  = Simular Double
  | BuscarBeta
  deriving (Eq, Show)

-- | Datos del usuario, ya validados.
data Entrada = Entrada
  { masaParacaidista :: Double -- ^ [kg]
  , masaImpedimenta  :: Double -- ^ [kg]
  , altura           :: Double -- ^ [m]
  , modo             :: Modo
  }
  deriving (Eq, Show)

-- | Una fila de la tabla: tiempo [s], velocidad [m/s], distancia [m].
data Fila = Fila
  { filaT :: Double
  , filaV :: Double
  , filaX :: Double
  }
  deriving (Eq, Show)

-- | Resultado de integrar la caida; la tabla se construye siempre.
-- 'tSuelo', 'vSuelo' y 'xSuelo' son el ultimo estado calculado. 'aterrizo' es
-- 'True' solo si se llego a x = H con v >= 0; si no, es el punto donde se detuvo.
data ResultadoCaida = ResultadoCaida
  { aterrizo :: Bool
  , tSuelo   :: Double
  , vSuelo   :: Double
  , xSuelo   :: Double
  , pasos    :: Int
  , filas    :: [Fila] -- ^ en orden cronologico
  }
  deriving (Eq, Show)

-- | Resultado de la biseccion de beta (tres variantes, sin estados sin sentido).
data BusquedaBeta
  = BetaEncontrada Double -- ^ |v_suelo(beta) - v_meta| <= tol_v
  | BetaAproximada Double -- ^ se agotaron las iteraciones; ultimo punto medio evaluado
  | SinBracket            -- ^ v_suelo(beta_lo) y v_suelo(beta_hi) del mismo lado de la meta
  deriving (Eq, Show)

-- | Como se obtuvo el beta de una simulacion.
data Ajuste
  = BetaDada       -- ^ lo dio el usuario (modo 'Simular')
  | BetaEncontrado -- ^ la biseccion cumplio la tolerancia
  | BetaAproximado -- ^ la biseccion agoto las iteraciones sin cumplirla
  deriving (Eq, Show)

-- | Todo lo que se necesita para mostrar un resultado.
data Simulacion = Simulacion
  { simW         :: Double
  , simBeta      :: Double
  , simAjuste    :: Ajuste
  , simResultado :: ResultadoCaida
  }
  deriving (Eq, Show)
