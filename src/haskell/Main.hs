-- | Proyecto 2 (Haskell): caida amortiguada. 'main' solo orquesta la E/S;
-- la fisica vive en "Core" (puro).
-- Compilar y ejecutar:  ghc -O2 -o caida Main.hs && ./caida   (entrada: 2, 80, 50, 1500)
module Main (main) where

import Control.Monad (unless)
import System.Exit (ExitCode (..), exitSuccess, exitWith)
import System.IO (hPutStrLn, stderr)

import Constants
import Core
import Input
import Presentation
import Types

-- | Imprime segun el resultado y termina con el codigo de salida (0 o 1).
reportar :: Entrada -> Simulacion -> IO ()
reportar e sim
  | aterrizo r = do
      mostrarTabla (simW sim) (simBeta sim) gravedad r
      mostrarSalida e (simW sim) (simBeta sim) r hPaso vMeta
      exitSuccess
  | otherwise = do
      hPutStrLn stderr ("Sin aterrizaje: no se alcanzo el suelo en " ++ show maxPasos ++ " pasos")
      exitWith (ExitFailure 1)
  where
    r = simResultado sim

main :: IO ()
main = do
  putStrLn "Proyecto dos: caida amortiguada (Haskell)"
  leida <- leerEntrada
  case leida of
    Left mensaje -> do
      hPutStrLn stderr mensaje
      exitWith (ExitFailure 1)
    Right e -> do
      let sim = resolverCaida e
      unless (simEncontrado sim) (putStrLn avisoSinTolerancia)
      reportar e sim
