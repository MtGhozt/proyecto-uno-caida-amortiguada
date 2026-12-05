-- | Borde impuro de entrada: pide y valida los tres datos, una linea por dato.
-- Cada campo se valida con una funcion pura de "Validation".
module Input (leerEntrada) where

import System.IO (hFlush, isEOF, stdout)

import Types
import Validation

-- | Muestra el prompt, lee una linea (EOF cuenta como texto vacio) y, si es
-- valida, sigue con la continuacion; si no, devuelve el error.
pedir :: String -> (String -> Either String a) -> (a -> IO (Either String b)) -> IO (Either String b)
pedir prompt valida seguir = do
  putStr prompt
  hFlush stdout
  fin <- isEOF
  linea <- if fin then pure "" else getLine
  either (pure . Left) seguir (valida linea)

-- | Pide masas y altura; el modo ya viene validado de los argumentos.
leerEntrada :: Modo -> IO (Either String Entrada)
leerEntrada m =
  pedir "Masa paracaidista (kg): " validarMasaParacaidista $ \masaP ->
  pedir "Masa impedimenta (kg): " validarMasaImpedimenta $ \masaI ->
  pedir "Altura de salto (m): " validarAltura $ \alt ->
    pure (Right (Entrada masaP masaI alt m))
