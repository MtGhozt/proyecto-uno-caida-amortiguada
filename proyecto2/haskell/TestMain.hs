-- Tests A, B, C, E, F y de presentacion, sin dependencias externas.
-- Cada test es un valor puro (nombre, paso); main solo imprime y fija el codigo de salida.
-- Compilar y correr:  ghc -O2 -o test-caida TestMain.hs && ./test-caida
module Main (main) where

import Data.List (isInfixOf, isPrefixOf, isSuffixOf)
import System.Exit (exitFailure, exitSuccess)

import Constants
import Core
import Formato
import Presentation
import Types
import Validation

type Prueba = (String, Bool)

check :: String -> Bool -> Prueba
check nombre ok = (nombre, ok)

-- | |actual - esperado| <= tolerancia
aprox :: String -> Double -> Double -> Double -> Prueba
aprox nombre actual esperado tol =
  (nombre ++ " (actual=" ++ show actual ++ ", esperado=" ++ show esperado ++ ")",
   abs (actual - esperado) <= tol)

esValido :: Either String a -> Bool
esValido = either (const False) (const True)

mensaje :: Either String a -> String
mensaje = either id (const "")

wRef, betaRef, alturaRef :: Double
wRef = pesoTotal 80 50 gravedad
betaRef = 569.53
alturaRef = 1500

-- ---------------------------------------------------------------- unitarias
pruebasUnitarias :: [Prueba]
pruebasUnitarias =
  [ aprox "W = (80 + 50) * 9.81" wRef 1275.3 1e-9
  , aprox "impedimenta cero" (pesoTotal 80 0 gravedad) 784.8 1e-9
  , aprox "f(0) = g" (fVelocidad 0 gravedad betaRef wRef) gravedad 1e-12
  , aprox "f(v_limite) = 0" (fVelocidad (wRef / betaRef) gravedad betaRef wRef) 0 1e-9
  , aprox "v(0) = 0" (vAnalitica 0 wRef betaRef gravedad) 0 1e-12
  , aprox "x(0) = 0" (xAnalitica 0 wRef betaRef gravedad) 0 1e-12
  , aprox "v(t) tiende a W/beta" (vAnalitica 1e6 wRef betaRef gravedad) (wRef / betaRef) 1e-9
  ] ++
  [ aprox ("dx/dt = v en t=" ++ show t) (derivada t) (vAnalitica t wRef betaRef gravedad) 1e-5
  | t <- [0.1, 1, 10, 100] ] ++
  [ aprox "paso RK4 desde el reposo: v" vPaso (vAnalitica 0.1 wRef betaRef gravedad) 1e-3
  , aprox "paso RK4 desde el reposo: x" xPaso (xAnalitica 0.1 wRef betaRef gravedad) 1e-3
  ]
  where
    d = 1e-6
    derivada t = (xAnalitica (t + d) wRef betaRef gravedad
                  - xAnalitica (t - d) wRef betaRef gravedad) / (2 * d)
    (vPaso, xPaso) = pasoRk4 0.1 0 0 gravedad betaRef wRef

-- ------------------------------------------------------ Test A: analitica
pruebasA :: [Prueba]
pruebasA =
  [ check "aterriza" (aterrizo r)
  , aprox "x_suelo = H" (xSuelo r) alturaRef 1e-6
  , check "primera fila en t = 0" (map filaT (take 1 (filas r)) == [0])
  , check "tabla con muchas filas" (length (filas r) > 100)
  ] ++
  concat [ [ aprox ("v en t=" ++ show (filaT f)) (filaV f) (vAnalitica (filaT f) wRef betaRef gravedad) 1e-4
           , aprox ("x en t=" ++ show (filaT f)) (filaX f) (xAnalitica (filaT f) wRef betaRef gravedad) 1e-2
           ]
         | f <- filas r ]
  where r = integrarCaida wRef betaRef alturaRef gravedad hPaso

-- ------------------------------------------------ Test B: investigacion
-- | La referencia debe tener solucion; si no, 'pruebasB' lo reporta como FALLO.
resolucionRef :: Either String Simulacion
resolucionRef = resolverCaida (Entrada 80 50 1500 BuscarBeta)

simulacionRef :: Simulacion
simulacionRef = either (error . ("la referencia no tiene solucion: " ++)) id resolucionRef

-- | Resuelve la caida de 80 kg + 50 kg desde 1500 m con el modo dado.
resolverRef :: Modo -> Either String Simulacion
resolverRef = resolverCaida . Entrada 80 50 1500

pruebasB :: [Prueba]
pruebasB =
  [ check "la busqueda de referencia tiene solucion" (esValido resolucionRef)
  , check "la busqueda cumple la tolerancia" (simAjuste sim == BetaEncontrado)
  , check "aterriza" (aterrizo r)
  , aprox "W" (simW sim) 1275.3 1e-9
  , check "beta razonable (500..650)" (simBeta sim >= 500 && simBeta sim <= 650)
  , check "|v_suelo - v_meta| <= tol_v" (abs (vSuelo r - vMeta) <= tolV)
  , aprox "x_suelo = H" (xSuelo r) 1500 1e-6
  , aprox "t_suelo cerca de 670 s" (tSuelo r) 670 1
  , aprox "la tabla termina en t_suelo" (filaT ultima) (tSuelo r) 1e-12
  , aprox "la tabla termina en v_suelo" (filaV ultima) (vSuelo r) 1e-12
  , aprox "la tabla termina en x_suelo" (filaX ultima) (xSuelo r) 1e-12
  , aprox "modo 1 usa el beta dado" (simBeta sim1) 569.53 1e-12
  , check "modo 1: el beta se marca como dado" (simAjuste sim1 == BetaDada)
  , check "sin bracket no se inventa un beta"
      (buscarBeta 1275.3 1500 gravedad hPaso 1000 tolV == SinBracket)
  , check "tolerancia negativa: se agotan las iteraciones (aproximado)"
      (esAproximada (buscarBeta 1275.3 1500 gravedad hPaso vMeta (-1)))
  , check "tolerancia normal: encontrado"
      (esEncontrada (buscarBeta 1275.3 1500 gravedad hPaso vMeta tolV))
  , check "resolverCaida sin solucion es un error (salto de 0.2 m)"
      (isPrefixOf "Sin solucion" (mensaje (resolverCaida (Entrada 80 50 0.2 BuscarBeta))))
  ]
  where
    sim = simulacionRef
    r = simResultado sim
    ultima = last (filas r)
    sim1 = either (error "modo 1 estable") id (resolverRef (Simular 569.53))
    esAproximada (BetaAproximada b) = b > betaLo && b < betaHi 1275.3 gravedad hPaso
    esAproximada _ = False
    esEncontrada (BetaEncontrada _) = True
    esEncontrada _ = False

-- ------------------------------------------------------ Test C: beta_hi
pruebasC :: [Prueba]
pruebasC =
  [ aprox "beta_hi = 2600 para W = 1275.3" (betaHi wRef gravedad hPaso) 2600 1e-6
  , aprox "beta_hi escala con W" (betaHi (2 * wRef) gravedad hPaso) 5200 1e-6
  , check "aterriza con beta_hi" (aterrizo r)
  , check "v_suelo > 0" (vSuelo r > 0)
  , check "v_suelo < v_meta (bracket)" (vSuelo r < vMeta)
  , aprox "v_suelo(beta_hi) ~ g*h/2 ~ 0.49 m/s" (vSuelo r) (gravedad * hPaso / 2) 0.1
  , aprox "|h*lambda| = z_estable" lambdaH zEstable 1e-9
  , check "|h*lambda| < 2.785" (lambdaH < 2.785)
  , check "beta = 5000 fijo es inestable (v_suelo < 0)" (vSuelo inestable < 0)
  , check "una caida con v < 0 no es un aterrizaje" (not (aterrizo inestable))
  , check "modo 1 rechaza beta = 5000 (> beta_hi)" (not (esValido (resolverRef (Simular 5000))))
  , check "el mensaje dice el limite"
      ("2600.00" `isInfixOf` mensaje (resolverRef (Simular 5000)))
  , check "modo 1 rechaza justo por encima de beta_hi"
      (not (esValido (resolverRef (Simular 2600.01))))
  , check "modo 1 acepta beta = beta_hi" (esValido (resolverRef (Simular bHi)))
  , check "modo 1 acepta el beta de referencia" (esValido (resolverRef (Simular 569.53)))
  ]
  where
    bHi = betaHi wRef gravedad hPaso
    r = integrarCaida wRef bHi 1500 gravedad hPaso
    lambdaH = hPaso * (bHi * gravedad / wRef)
    inestable = integrarCaida wRef 5000 1500 gravedad hPaso

-- ------------------------------------------------------ Test E: validacion
pruebasE :: [Prueba]
pruebasE =
  [ check "parsearNumero 80" (parsearNumero "80" == Right 80)
  , check "parsearNumero con espacios" (parsearNumero "  80.5 " == Right 80.5)
  , check "parsearNumero 1e3" (parsearNumero "1e3" == Right 1000)
  , check "parsearNumero negativo" (parsearNumero "-5" == Right (-5))
  , check "parsearNumero abc" (not (esValido (parsearNumero "abc")))
  , check "parsearNumero vacio" (not (esValido (parsearNumero "")))
  , check "parsearNumero complejo" (not (esValido (parsearNumero "1+2i")))
  , check "parsearNumero infinito" (not (esValido (parsearNumero "1e999")))
  , check "parsearNumero 1." (not (esValido (parsearNumero "1.")))
  , check "parsearNumero .5" (not (esValido (parsearNumero ".5")))
  , check "parsearNumero 0x10 (readMaybe lo aceptaria)" (not (esValido (parsearNumero "0x10")))
  , check "parsearNumero '- 5' (readMaybe lo aceptaria)" (not (esValido (parsearNumero "- 5")))
  , check "parsearNumero (5) (readMaybe lo aceptaria)" (not (esValido (parsearNumero "(5)")))
  , check "parsearNumero NaN" (not (esValido (parsearNumero "NaN")))
  , check "parsearNumero Infinity" (not (esValido (parsearNumero "Infinity")))
  , check "masa paracaidista 80" (validarMasaParacaidista "80" == Right 80)
  , check "masa paracaidista 0" (not (esValido (validarMasaParacaidista "0")))
  , check "masa paracaidista -5" (not (esValido (validarMasaParacaidista "-5")))
  , check "masa paracaidista kg" (not (esValido (validarMasaParacaidista "kg")))
  , check "impedimenta 0" (validarMasaImpedimenta "0" == Right 0)
  , check "impedimenta 50" (validarMasaImpedimenta "50" == Right 50)
  , check "impedimenta -1" (not (esValido (validarMasaImpedimenta "-1")))
  , check "impedimenta vacia" (not (esValido (validarMasaImpedimenta "")))
  , check "altura 1500" (validarAltura "1500" == Right 1500)
  , check "altura 0" (not (esValido (validarAltura "0")))
  , check "altura -10" (not (esValido (validarAltura "-10")))
  , check "beta 569.5" (validarBeta "569.5" == Right 569.5)
  , check "beta 0" (not (esValido (validarBeta "0")))
  , check "beta -1" (not (esValido (validarBeta "-1")))
  , check "mensaje altura" (mensaje (validarAltura "0") == "Valor invalido: altura")
  , check "sin argumentos se busca beta" (parsearArgumentos [] == Right BuscarBeta)
  , check "--beta 500 simula" (parsearArgumentos ["--beta", "500"] == Right (Simular 500))
  , check "--beta abc" (mensaje (parsearArgumentos ["--beta", "abc"]) == "Valor invalido: beta")
  , check "--beta 0" (mensaje (parsearArgumentos ["--beta", "0"]) == "Valor invalido: beta")
  , check "--beta sin valor" (not (esValido (parsearArgumentos ["--beta"])))
  , check "--beta con argumento de sobra" (not (esValido (parsearArgumentos ["--beta", "5", "x"])))
  , check "argumento desconocido" (not (esValido (parsearArgumentos ["-x"])))
  , check "beta sin --beta" (not (esValido (parsearArgumentos ["500"])))
  , check "mensaje de argumentos"
      (mensaje (parsearArgumentos ["-x"]) == "Argumentos invalidos: use sin argumentos o --beta <valor>")
  , check "mensaje masa paracaidista"
      (mensaje (validarMasaParacaidista "0") == "Valor invalido: masa del paracaidista")
  , check "mensaje masa impedimenta"
      (mensaje (validarMasaImpedimenta "-1") == "Valor invalido: masa de la impedimenta")
  , check "mensaje beta" (mensaje (validarBeta "0") == "Valor invalido: beta")
  ]

-- ------------------------------------------------------- integracion
pruebasIntegracion :: [Prueba]
pruebasIntegracion =
  [ check "filas = 2 + floor((pasos - 1) / imprimirCada)"
      (length fs == 2 + (pasos r - 1) `quot` imprimirCada)
  , check "las filas intermedias estan separadas por imprimirCada * h segundos"
      (and [ abs (filaT f - fromIntegral (k * imprimirCada) * hPaso) < 1e-6
           | (k, f) <- zip [1 ..] intermedias ])
  , aprox "x_suelo = H" (xSuelo r) 1500 1e-6
  , check "el ultimo paso se recorta: t_suelo < pasos * h" (tSuelo r < fromIntegral (pasos r) * hPaso)
  , check "t_suelo > (pasos - 1) * h" (tSuelo r > fromIntegral (pasos r - 1) * hPaso)
  , check "una altura inalcanzable no aterriza" (not (aterrizo sinSuelo))
  , check "se detiene en maxPasos" (pasos sinSuelo == maxPasos)
  , check "el ultimo estado es real: sigue cayendo" (vSuelo sinSuelo > 0)
  ]
  where
    r = integrarCaida wRef 569.53 1500 gravedad hPaso
    fs = filas r
    intermedias = take (length fs - 2) (drop 1 fs)
    sinSuelo = integrarCaida wRef 569.53 1e9 gravedad hPaso

-- ------------------------------------------------ Test F: valores del P1
-- Compara contra numeros documentados del P1; no ejecuta el codigo del P1.
pruebasF :: [Prueba]
pruebasF =
  [ aprox "W" (simW sim) 1275.3 1e-9
  , aprox "beta de P1" (simBeta sim) 569.53 0.05
  , aprox "v_suelo de P1" (vSuelo r) 2.2392 5e-4
  , aprox "v_suelo en km/h de P1" (3.6 * vSuelo r) 8.061 2e-3
  , aprox "t_suelo de P1" (tSuelo r) 670.11 0.05
  , check "pasos RK4 de P1 (6702)" (pasos r == 6702)
  ]
  where
    sim = simulacionRef
    r = simResultado sim

-- ------------------------------------------------------- presentacion
pruebasPresentacion :: [Prueba]
pruebasPresentacion =
  [ check "la tabla empieza con una linea en blanco" (take 1 lineasTabla == [""])
  , check "encabezado"
      (linea 1 == "      t(s)       v(m/s)         x(m)       v_anal       x_anal")
  , check "fila inicial en cero"
      (linea 2 == "      0.00     0.000000     0.000000     0.000000     0.000000")
  , check "la ultima fila lleva [suelo]" ("   [suelo]" `isSuffixOf` linea 3)
  , check "anchos %10.2f %12.6f %12.6f"
      ("    670.10     2.239000  1500.000000" `isPrefixOf` linea 3)
  , check "numeros negativos: anchos y signo pegado"
      ("      0.84 -6572.416867   171.098103 " `isPrefixOf` lineaNegativa)
  , check "empates exactos: como printf de C, gana el par (80.125 -> 80.12, 0.125 -> 0.12)"
      ("masas: 80.12 + 0.12 kg" `isInfixOf`
         formatearSalida (Entrada 80.125 0.125 1500 BuscarBeta) wRef betaRef r hPaso vMeta)
  , check "valor binario exacto: 80.675 -> 80.67 (como Racket y el P1)"
      ("masas: 80.67 + 50.00 kg" `isInfixOf` lineaMasas 80.675 50)
  , check "valor binario exacto: 1.015 -> 1.01 (como Racket y el P1)"
      ("masas: 1.01 + 50.00 kg" `isInfixOf` lineaMasas 1.015 50)
  , check "el cero negativo se escribe sin signo: -0 -> 0.00"
      ("masas: 80.00 + 0.00 kg" `isInfixOf` lineaMasas 80 (-0.0))
  ] ++
  [ check ("formatearReal " ++ show x ++ " " ++ show d ++ " = " ++ esperado) (formatearReal x d == esperado)
  | (x, d, esperado) <-
      [ (80.675, 2, "80.67"), (1.015, 2, "1.01"), (80.125, 2, "80.12"), (0.125, 2, "0.12")
      , (-0.0, 2, "0.00"), (0.5, 2, "0.50"), (2.5, 0, "2"), (3.5, 0, "4")
      , (0.9999996, 6, "1.000000"), (-6572.416867, 6, "-6572.416867")
      , (-0.001, 2, "-0.00"), (1275.3, 4, "1275.3000") ] ] ++
  [ check "sin aterrizaje la fila negativa no lleva [suelo]"
      (not ("[suelo]" `isInfixOf` lineaNegativa))
  , check "la tabla termina en salto de linea" ("\n" `isSuffixOf` tabla)
  , check "sin aterrizaje no hay [suelo]"
      (not ("[suelo]" `isInfixOf` formatearTabla wRef betaRef gravedad sinSuelo))
  , check "resumen en modo 2"
      (formatearSalida eBuscar wRef betaRef r hPaso vMeta == resumenEsperado)
  , check "modo 1: beta usado"
      ("beta usado: 569.530000 N*s/m" `isInfixOf` resumen1)
  , check "modo 1: sin v_meta" (not ("v_meta" `isInfixOf` resumen1))
  , check "modo 1: sin beta encontrado" (not ("beta encontrado" `isInfixOf` resumen1))
  , check "aviso de tolerancia"
      (avisoSinTolerancia == "Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion")
  ]
  where
    r = ResultadoCaida True 670.1 2.239 1500 6702 [Fila 0 0 0, Fila 670.1 2.239 1500]
    sinSuelo = ResultadoCaida False 20000 1 10 200000 [Fila 0 0 0]
    tabla = formatearTabla wRef betaRef gravedad r
    lineasTabla = lines tabla  -- la tabla empieza con "\n": la primera linea es ""
    -- linea n de la tabla, o "<falta la linea n>" (un fallo, no una excepcion)
    linea n = case drop n lineasTabla of
      (l : _) -> l
      [] -> "<falta la linea " ++ show n ++ ">"
    negativa = ResultadoCaida False 0.84 (-6572.416867) 171.098103 9 [Fila 0.84 (-6572.416867) 171.098103]
    lineaNegativa = case drop 2 (lines (formatearTabla wRef betaRef gravedad negativa)) of
      (l : _) -> l
      [] -> "<falta la fila>"
    lineaMasas mp mi = formatearSalida (Entrada mp mi 1500 BuscarBeta) wRef betaRef r hPaso vMeta
    eBuscar = Entrada 80 50 1500 BuscarBeta
    resumen1 = formatearSalida (Entrada 80 50 1500 (Simular 569.53)) wRef betaRef r hPaso vMeta
    resumenEsperado = concat
      [ "\n=== Resultado ===\n"
      , "masas: 80.00 + 50.00 kg | W = 1275.3000 N | H = 1500.00 m\n"
      , "beta encontrado: 569.530000 N*s/m\n"
      , "v_meta: 2.222222 m/s (8.000 km/h)\n"
      , "t_suelo: 670.1000 s\n"
      , "x_suelo: 1500.000000 m\n"
      , "v_suelo: 2.239000 m/s (8.060 km/h)\n"
      , "pasos RK4: 6702 (h = 0.10 s)\n"
      ]

-- ------------------------------------------------------------------ main
todas :: [(String, [Prueba])]
todas =
  [ ("Unitarias del nucleo", pruebasUnitarias)
  , ("Test A: RK4 contra la analitica", pruebasA)
  , ("Test B: investigacion (modo 2, 80/50/1500)", pruebasB)
  , ("Test C: estabilidad de beta_hi", pruebasC)
  , ("Test E: validacion de entrada", pruebasE)
  , ("Integracion: muestreo, recorte y tope de pasos", pruebasIntegracion)
  , ("Test F: valores documentados del Proyecto 1", pruebasF)
  , ("Presentacion", pruebasPresentacion)
  ]

main :: IO ()
main = do
  mapM_ reportar todas
  let fallos = [n | (_, ps) <- todas, (n, ok) <- ps, not ok]
      total = sum [length ps | (_, ps) <- todas]
  mapM_ (putStrLn . ("FALLO: " ++)) fallos
  putStrLn (show (total - length fallos) ++ "/" ++ show total ++ " pruebas pasaron")
  if null fallos then exitSuccess else exitFailure
  where
    reportar (titulo, ps) =
      putStrLn (titulo ++ ": " ++ show (length (filter snd ps)) ++ "/" ++ show (length ps))
