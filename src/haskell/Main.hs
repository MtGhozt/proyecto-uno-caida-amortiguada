-- | Proyecto 2 (Haskell): caida amortiguada. 'main' solo orquesta la E/S;
-- la fisica vive en "Core" (puro).
-- Compilar y ejecutar:  ghc -O2 -o caida Main.hs && ./caida              (busca beta; datos 80, 50, 1500)
--                       ./caida --beta 569.53                            (simula con ese beta)
module Main (main) where

import Control.Monad (when)
import System.Environment (getArgs)
import System.Exit (ExitCode (..), exitWith)
import System.IO (hPutStrLn, stderr)

import Constants
import Core
import Input
import Presentation
import Types
import Validation

-- | Imprime el error y devuelve el codigo de salida 1.
fallar :: String -> IO ExitCode
fallar mensaje = hPutStrLn stderr mensaje >> pure (ExitFailure 1)

-- | Imprime segun el resultado y devuelve el codigo de salida (0 o 1).
reportar :: Entrada -> Simulacion -> IO ExitCode
reportar e sim
  | aterrizo r = do
      when (simAjuste sim == BetaAproximado) (putStrLn avisoSinTolerancia)
      mostrarTabla (simW sim) (simBeta sim) gravedad r
      mostrarSalida e (simW sim) (simBeta sim) r hPaso vMeta
      pure ExitSuccess
  | otherwise =
      fallar ("Sin aterrizaje: no se llego al suelo con velocidad positiva en "
                ++ show (pasos r) ++ " pasos")
  where
    r = simResultado sim

-- | Lee los datos, resuelve la caida y la reporta.
procesar :: Modo -> IO ExitCode
procesar m = do
  leida <- leerEntrada m
  case leida of
    Left mensaje -> fallar mensaje
    Right e -> either fallar (reportar e) (resolverCaida e)

main :: IO ()
main = do
  putStrLn "Proyecto dos: caida amortiguada (Haskell)"
  args <- getArgs
  codigo <- either fallar procesar (parsearArgumentos args)
  exitWith codigo
