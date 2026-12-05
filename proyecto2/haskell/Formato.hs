-- | Politica de redondeo comun con Racket y con el Proyecto 1 (ver docs/contrato-funcional.md):
-- se redondea el valor binario exacto del Double al mas cercano, un empate exacto va al digito
-- par, siempre se escribe el cero antes del punto y el cero negativo se escribe sin signo.
-- No usa 'printf': su "%.2f" redondea los digitos decimales mas cortos y no el valor binario
-- (80.675 daba 80.68 en lugar de 80.67).
module Formato (formatearReal) where

-- | x con 'decimales' decimales (>= 0). Ejemplos: 80.675 -> "80.67" (se guarda como
-- 80.67499...), 80.125 -> "80.12" (empate exacto, gana el par), -0.0 -> "0.00".
-- Argumentos: x decimales.
formatearReal :: Double -> Int -> String
formatearReal x decimales = signo ++ show entero ++ parteDecimal
  where
    escala = 10 ^ decimales :: Integer
    -- 'toRational' da el valor binario exacto; 'round' sobre Rational lleva los empates al par
    n = round (abs (toRational x) * fromInteger escala) :: Integer
    (entero, resto) = n `quotRem` escala
    signo = if x < 0 then "-" else ""
    parteDecimal
      | decimales > 0 = '.' : rellenarCeros (show resto)
      | otherwise = ""
    rellenarCeros s = replicate (decimales - length s) '0' ++ s
