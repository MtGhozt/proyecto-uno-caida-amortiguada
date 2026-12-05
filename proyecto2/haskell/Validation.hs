-- | Validacion pura de la entrada. Cada funcion recibe texto y devuelve
-- @Right valor@ o @Left mensaje@; nunca lanza excepciones ni hace IO.
module Validation
  ( parsearNumero
  , validarMasaParacaidista
  , validarMasaImpedimenta
  , validarAltura
  , validarBeta
  , parsearArgumentos
  ) where

import Data.Char (isDigit, isSpace)

import Types (Modo (..))

mensajeInvalido :: String -> String
mensajeInvalido campo = "Valor invalido: " ++ campo

recortar :: String -> String
recortar = dropWhileEnd' isSpace . dropWhile isSpace
  where
    dropWhileEnd' p = reverse . dropWhile p . reverse

-- | Decimal con digitos antes (y despues) del punto y exponente opcional:
-- @-?[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?@. Es la misma forma que acepta la
-- version de Racket. 'readMaybe' solo no basta: acepta @0x10@, @- 5@, @(5)@,
-- @NaN@ e @Infinity@, que no son datos validos.
formaNumerica :: String -> Bool
formaNumerica s = not (null entera) && fraccionOk && exponenteOk
  where
    sinSigno = case s of
      ('-' : resto) -> resto
      _ -> s
    (entera, tras1) = span isDigit sinSigno
    (fraccion, tras2) = case tras1 of
      ('.' : resto) -> let (d, r) = span isDigit resto in (Just d, r)
      _ -> (Nothing, tras1)
    fraccionOk = maybe True (not . null) fraccion
    exponenteOk = case tras2 of
      [] -> True
      (e : resto)
        | e `elem` "eE" ->
            let digitos = case resto of
                  (c : cs) | c `elem` "+-" -> cs
                  _ -> resto
             in not (null digitos) && all isDigit digitos
      _ -> False

-- | Texto a real finito, o error.
parsearNumero :: String -> Either String Double
parsearNumero texto
  | formaNumerica limpio && esFinito n = Right n
  | otherwise = Left (mensajeInvalido "numero")
  where
    limpio = recortar texto
    n = read (normalizar limpio) :: Double
    esFinito x = not (isNaN x || isInfinite x)
    -- 'read' no acepta "1e+3" con signo explicito en todos los casos: se quita el '+'
    normalizar = filter (/= '+')

-- | Aplica el parseo y un predicado; el mensaje nombra el campo que fallo.
validarCampo :: String -> (Double -> Bool) -> String -> Either String Double
validarCampo campo cumple texto = case parsearNumero texto of
  Right n | cumple n -> Right n
  _ -> Left (mensajeInvalido campo)

-- | Numero > 0.
validarMasaParacaidista :: String -> Either String Double
validarMasaParacaidista = validarCampo "masa del paracaidista" (> 0)

-- | Numero >= 0.
validarMasaImpedimenta :: String -> Either String Double
validarMasaImpedimenta = validarCampo "masa de la impedimenta" (>= 0)

-- | Numero > 0.
validarAltura :: String -> Either String Double
validarAltura = validarCampo "altura" (> 0)

-- | Numero > 0 (solo con @--beta@).
validarBeta :: String -> Either String Double
validarBeta = validarCampo "beta" (> 0)

mensajeArgumentos :: String
mensajeArgumentos = "Argumentos invalidos: use sin argumentos o --beta <valor>"

-- | Argumentos de la linea de comandos a modo. Sin argumentos se busca beta;
-- con @--beta X@ se simula con ese beta.
parsearArgumentos :: [String] -> Either String Modo
parsearArgumentos [] = Right BuscarBeta
parsearArgumentos ["--beta", texto] = Simular <$> validarBeta texto
parsearArgumentos _ = Left mensajeArgumentos
