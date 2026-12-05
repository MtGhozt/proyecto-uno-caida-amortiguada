-- | Presentacion: el texto se construye con funciones puras ('formatearTabla',
-- 'formatearSalida') y solo 'mostrarTabla' / 'mostrarSalida' imprimen.
-- Formato identico a src/c/main.c.
module Presentation
  ( formatearTabla
  , formatearSalida
  , avisoSinTolerancia
  , mostrarTabla
  , mostrarSalida
  ) where

import Text.Printf (printf)

import Constants (kmhPorMs)
import Core (vAnalitica, xAnalitica)
import Types

avisoSinTolerancia :: String
avisoSinTolerancia = "Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion"

encabezado :: String
encabezado = printf "%10s %12s %12s %12s %12s\n" "t(s)" "v(m/s)" "x(m)" "v_anal" "x_anal"

-- | Una fila de la tabla con sus columnas analiticas y una marca opcional.
-- Argumentos: w beta g fila marca.
formatearFila :: Double -> Double -> Double -> Fila -> String -> String
formatearFila w beta g (Fila t v x) marca =
  printf "%10.2f %12.6f %12.6f %12.6f %12.6f%s\n"
    t v x (vAnalitica t w beta g) (xAnalitica t w beta g) marca

-- | Tabla numerica junto a la solucion analitica; marca [suelo] en la ultima fila.
-- Argumentos: w beta g resultado.
formatearTabla :: Double -> Double -> Double -> ResultadoCaida -> String
formatearTabla w beta g r =
  "\n" ++ encabezado ++ concat (zipWith (formatearFila w beta g) fs marcas)
  where
    fs = filas r
    marcas = replicate (length fs - 1) "" ++ [if aterrizo r then "   [suelo]" else ""]

-- | Resumen de resultados; el texto de beta depende del modo.
-- Argumentos: entrada w beta resultado h vMetaObjetivo.
formatearSalida :: Entrada -> Double -> Double -> ResultadoCaida -> Double -> Double -> String
formatearSalida e w beta r h vObjetivo =
  "\n=== Resultado ===\n"
    ++ printf "masas: %.2f + %.2f kg | W = %.4f N | H = %.2f m\n"
         (masaParacaidista e) (masaImpedimenta e) w (altura e)
    ++ lineaBeta (modo e)
    ++ printf "t_suelo: %.4f s\n" (tSuelo r)
    ++ printf "x_suelo: %.6f m\n" (xSuelo r)
    ++ printf "v_suelo: %.6f m/s (%.3f km/h)\n" (vSuelo r) (vSuelo r * kmhPorMs)
    ++ printf "pasos RK4: %d (h = %.2f s)\n" (pasos r) h
  where
    lineaBeta (Simular _) = printf "beta usado: %.6f N*s/m\n" beta
    lineaBeta BuscarBeta =
      printf "beta encontrado: %.6f N*s/m\n" beta
        ++ printf "v_meta: %.6f m/s (%.3f km/h)\n" vObjetivo (vObjetivo * kmhPorMs)

-- | Borde impuro: imprime la tabla.
mostrarTabla :: Double -> Double -> Double -> ResultadoCaida -> IO ()
mostrarTabla w beta g = putStr . formatearTabla w beta g

-- | Borde impuro: imprime el resumen.
mostrarSalida :: Entrada -> Double -> Double -> ResultadoCaida -> Double -> Double -> IO ()
mostrarSalida e w beta r h vObjetivo = putStr (formatearSalida e w beta r h vObjetivo)
