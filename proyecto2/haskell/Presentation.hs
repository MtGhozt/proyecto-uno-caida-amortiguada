-- | Presentacion: el texto se construye con funciones puras ('formatearTabla',
-- 'formatearSalida') y solo 'mostrarTabla' / 'mostrarSalida' imprimen.
-- Formato identico a proyecto1/c/main.c. Los numeros se escriben con 'formatearReal'
-- (politica de redondeo comun); 'printf' solo alinea texto ("%10s") y enteros ("%d").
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
import Formato (formatearReal)
import Types

avisoSinTolerancia :: String
avisoSinTolerancia = "Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion"

encabezado :: String
encabezado = printf "%10s %12s %12s %12s %12s\n" "t(s)" "v(m/s)" "x(m)" "v_anal" "x_anal"

-- | Una fila de la tabla con sus columnas analiticas y una marca opcional.
-- Argumentos: w beta g fila marca.
formatearFila :: Double -> Double -> Double -> Fila -> String -> String
formatearFila w beta g (Fila t v x) marca =
  printf "%10s %12s %12s %12s %12s%s\n"
    (formatearReal t 2) (formatearReal v 6) (formatearReal x 6)
    (formatearReal (vAnalitica t w beta g) 6) (formatearReal (xAnalitica t w beta g) 6) marca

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
    ++ "masas: " ++ formatearReal (masaParacaidista e) 2 ++ " + " ++ formatearReal (masaImpedimenta e) 2
    ++ " kg | W = " ++ formatearReal w 4 ++ " N | H = " ++ formatearReal (altura e) 2 ++ " m\n"
    ++ lineaBeta (modo e)
    ++ "t_suelo: " ++ formatearReal (tSuelo r) 4 ++ " s\n"
    ++ "x_suelo: " ++ formatearReal (xSuelo r) 6 ++ " m\n"
    ++ "v_suelo: " ++ formatearReal (vSuelo r) 6 ++ " m/s ("
    ++ formatearReal (vSuelo r * kmhPorMs) 3 ++ " km/h)\n"
    ++ printf "pasos RK4: %d (h = %s s)\n" (pasos r) (formatearReal h 2)
  where
    lineaBeta (Simular _) = "beta usado: " ++ formatearReal beta 6 ++ " N*s/m\n"
    lineaBeta BuscarBeta =
      "beta encontrado: " ++ formatearReal beta 6 ++ " N*s/m\n"
        ++ "v_meta: " ++ formatearReal vObjetivo 6 ++ " m/s ("
        ++ formatearReal (vObjetivo * kmhPorMs) 3 ++ " km/h)\n"

-- | Borde impuro: imprime la tabla.
mostrarTabla :: Double -> Double -> Double -> ResultadoCaida -> IO ()
mostrarTabla w beta g = putStr . formatearTabla w beta g

-- | Borde impuro: imprime el resumen.
mostrarSalida :: Entrada -> Double -> Double -> ResultadoCaida -> Double -> Double -> IO ()
mostrarSalida e w beta r h vObjetivo = putStr (formatearSalida e w beta r h vObjetivo)
