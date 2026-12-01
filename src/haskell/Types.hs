-- | Tipos de datos del contrato funcional (docs/contrato-funcional.md).
-- Todos son inmutables.
module Types
  ( Modo (..)
  , Entrada (..)
  , Fila (..)
  , ResultadoCaida (..)
  , BusquedaBeta (..)
  , Simulacion (..)
  ) where

-- | Modo 1 ('Simular' con beta dado) o modo 2 ('BuscarBeta').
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
data ResultadoCaida = ResultadoCaida
  { aterrizo :: Bool
  , tSuelo   :: Double
  , vSuelo   :: Double
  , xSuelo   :: Double
  , pasos    :: Int
  , filas    :: [Fila] -- ^ en orden cronologico
  }
  deriving (Eq, Show)

-- | Resultado de la biseccion de beta.
data BusquedaBeta = BusquedaBeta
  { betaBuscada :: Double
  , encontrado  :: Bool
  }
  deriving (Eq, Show)

-- | Todo lo que se necesita para mostrar un resultado.
data Simulacion = Simulacion
  { simW          :: Double
  , simBeta       :: Double
  , simEncontrado :: Bool
  , simResultado  :: ResultadoCaida
  }
  deriving (Eq, Show)
