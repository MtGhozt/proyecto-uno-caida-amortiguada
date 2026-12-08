;; Pruebas de la version en Scheme estandar R7RS (proyecto2/scheme): tests A, B, C, E, F,
;; integracion, entrada, presentacion y redondeo. Son las mismas de tests/racket-scheme, sin
;; rackunit (que es de Racket): cada prueba devuelve (nombre . ok?) y al final se cuentan.
;; Ejecutar desde la raiz del repo:
;;   gosh -r7 -I proyecto2/scheme tests/scheme/pruebas.scm
(import (scheme base)
        (scheme write)
        (scheme inexact)
        (scheme process-context)
        (caida constantes)
        (caida tipos)
        (caida formato)
        (caida nucleo)
        (caida validacion)
        (caida entrada)
        (caida presentacion))

;; --- ayudantes ------------------------------------------------------------------------
(define (prueba nombre ok) (cons nombre (if ok #t #f)))
(define (cerca nombre a b tol) (prueba nombre (<= (abs (- a b)) tol)))
(define (igual nombre a b) (prueba nombre (equal? a b)))

;; #t si `parte` aparece dentro de `texto`
(define (contiene? texto parte)
  (let ((n (string-length texto)) (m (string-length parte)))
    (let buscar ((i 0))
      (cond ((> (+ i m) n) #f)
            ((string=? (substring texto i (+ i m)) parte) #t)
            (else (buscar (+ i 1)))))))

(define (empieza? texto prefijo)
  (and (>= (string-length texto) (string-length prefijo))
       (string=? (substring texto 0 (string-length prefijo)) prefijo)))

(define (termina? texto sufijo)
  (let ((n (string-length texto)) (m (string-length sufijo)))
    (and (>= n m) (string=? (substring texto (- n m) n) sufijo))))

;; lineas de un texto, separadas por \n (conserva las vacias)
(define (lineas texto)
  (let partir ((cs (string->list texto)) (actual '()) (acum '()))
    (cond ((null? cs) (reverse (cons (list->string (reverse actual)) acum)))
          ((char=? (car cs) #\newline) (partir (cdr cs) '() (cons (list->string (reverse actual)) acum)))
          (else (partir (cdr cs) (cons (car cs) actual) acum)))))

(define (ultimo lista) (car (reverse lista)))

(define (valido-igual? r valor)
  (and (valido? r) (equal? (valido-valor r) valor)))

(define (mensaje-igual? r mensaje)
  (and (invalido? r) (string=? (invalido-mensaje r) mensaje)))

(define (entrada-igual? r mp mi h modo)
  (and (valido? r)
       (let ((e (valido-valor r)))
         (and (= (entrada-masa-paracaidista e) mp) (= (entrada-masa-impedimenta e) mi)
              (= (entrada-altura e) h) (equal? (entrada-modo e) modo)))))

(define w-ref (peso-total 80.0 50.0 gravedad))   ; 1275.3 N
(define beta-ref 569.53)                         ; beta de referencia (P1)
(define altura-ref 1500.0)

;; --- Test A: RK4 contra la solucion analitica ----------------------------------------
(define r-ref (integrar-caida w-ref beta-ref altura-ref gravedad h-paso))
(define filas-ref (resultado-caida-filas r-ref))

(define pruebas-a
  (append
   (list
    (cerca "W = (80 + 50) * 9.81" w-ref 1275.3 1e-9)
    (cerca "impedimenta cero" (peso-total 80.0 0.0 gravedad) 784.8 1e-9)
    (cerca "f(0) = g" (f-velocidad 0.0 gravedad beta-ref w-ref) gravedad 1e-12)
    (cerca "f(v_limite) = 0" (f-velocidad (/ w-ref beta-ref) gravedad beta-ref w-ref) 0.0 1e-9)
    (cerca "v(0) = 0" (v-analitica 0.0 w-ref beta-ref gravedad) 0.0 1e-12)
    (cerca "x(0) = 0" (x-analitica 0.0 w-ref beta-ref gravedad) 0.0 1e-12)
    (cerca "v(t) tiende a W/beta" (v-analitica 1e6 w-ref beta-ref gravedad) (/ w-ref beta-ref) 1e-9)
    (let-values (((v x) (paso-rk4 0.1 0.0 0.0 gravedad beta-ref w-ref)))
      (prueba "un paso RK4 desde el reposo coincide con la analitica"
              (and (<= (abs (- v (v-analitica 0.1 w-ref beta-ref gravedad))) 1e-3)
                   (<= (abs (- x (x-analitica 0.1 w-ref beta-ref gravedad))) 1e-3))))
    (prueba "aterriza" (resultado-caida-aterrizo r-ref))
    (cerca "x_suelo = H" (resultado-caida-x-suelo r-ref) altura-ref 1e-6)
    (igual "primera fila en t = 0" (fila-t (car filas-ref)) 0.0)
    (prueba "tabla con muchas filas" (> (length filas-ref) 100)))
   ;; x(t) analitica: su derivada debe ser v(t)
   (map (lambda (t)
          (let* ((d 1e-6)
                 (derivada (/ (- (x-analitica (+ t d) w-ref beta-ref gravedad)
                                 (x-analitica (- t d) w-ref beta-ref gravedad))
                              (* 2.0 d))))
            (cerca "dx/dt = v" derivada (v-analitica t w-ref beta-ref gravedad) 1e-5)))
        '(0.1 1.0 10.0 100.0))
   ;; error numerico contra la analitica en cada fila de la tabla
   (map (lambda (f)
          (let ((t (fila-t f)))
            (prueba "fila de la tabla contra la analitica"
                    (and (<= (abs (- (fila-v f) (v-analitica t w-ref beta-ref gravedad))) 1e-4)
                         (<= (abs (- (fila-x f) (x-analitica t w-ref beta-ref gravedad))) 1e-2)))))
        filas-ref)))

;; --- Test B: investigacion (buscar beta, 80 kg + 50 kg desde 1500 m) -----------------
(define resuelta-ref (resolver-caida (entrada 80.0 50.0 1500.0 'buscar)))
(define sim-ref (valido-valor resuelta-ref))
(define r-busqueda (simulacion-resultado sim-ref))
(define beta-busqueda (simulacion-beta sim-ref))
(define sim-dado (valido-valor (resolver-caida (entrada 80.0 50.0 1500.0 (simular 569.53)))))
(define aprox (buscar-beta 1275.3 1500.0 gravedad h-paso v-meta -1.0))
(define sin-solucion (resolver-caida (entrada 80.0 50.0 0.2 'buscar)))

(define pruebas-b
  (list
   (prueba "la busqueda de referencia tiene solucion" (valido? resuelta-ref))
   (igual "la busqueda cumple la tolerancia" (simulacion-ajuste sim-ref) 'encontrado)
   (prueba "aterriza" (resultado-caida-aterrizo r-busqueda))
   (cerca "W" (simulacion-w sim-ref) 1275.3 1e-9)
   (prueba "beta razonable" (and (>= beta-busqueda 500.0) (<= beta-busqueda 650.0)))
   (prueba "|v_suelo - v_meta| <= tol_v"
           (<= (abs (- (resultado-caida-v-suelo r-busqueda) v-meta)) tol-v))
   (cerca "x_suelo = H" (resultado-caida-x-suelo r-busqueda) 1500.0 1e-6)
   (cerca "t_suelo cerca de 670 s" (resultado-caida-t-suelo r-busqueda) 670.0 1.0)
   (cerca "la tabla termina en el aterrizaje (t)"
          (fila-t (ultimo (resultado-caida-filas r-busqueda))) (resultado-caida-t-suelo r-busqueda) 1e-12)
   (cerca "la tabla termina en el aterrizaje (v)"
          (fila-v (ultimo (resultado-caida-filas r-busqueda))) (resultado-caida-v-suelo r-busqueda) 1e-12)
   (cerca "modo simular usa el beta dado" (simulacion-beta sim-dado) 569.53 1e-12)
   (igual "modo simular: ajuste 'dado" (simulacion-ajuste sim-dado) 'dado)
   (prueba "sin bracket no se inventa un beta"
           (sin-bracket? (buscar-beta 1275.3 1500.0 gravedad h-paso 1000.0 tol-v)))
   (prueba "tolerancia imposible: aproximado" (beta-aproximada? aprox))
   (prueba "el beta aproximado queda dentro del intervalo"
           (< beta-lo (beta-aproximada-beta aprox) (beta-hi 1275.3 gravedad h-paso)))
   (prueba "con tolerancia normal se encuentra"
           (beta-encontrada? (buscar-beta 1275.3 1500.0 gravedad h-paso v-meta tol-v)))
   (prueba "sin bracket es un error, no un resultado" (invalido? sin-solucion))
   (prueba "mensaje de sin solucion"
           (empieza? (invalido-mensaje sin-solucion) "Sin solucion"))))

;; --- Test C: estabilidad de beta_hi ----------------------------------------------------
(define r-hi (integrar-caida w-ref (beta-hi w-ref gravedad h-paso) 1500.0 gravedad h-paso))
(define lambda-h (* h-paso (/ (* (beta-hi w-ref gravedad h-paso) gravedad) w-ref)))
(define inestable (integrar-caida w-ref 5000.0 1500.0 gravedad h-paso))
(define (resolver-con-beta b) (resolver-caida (entrada 80.0 50.0 1500.0 (simular b))))
(define rechazo (resolver-con-beta 5000.0))

(define pruebas-c
  (list
   (cerca "beta_hi = 2600 para W = 1275.3" (beta-hi w-ref gravedad h-paso) 2600.0 1e-6)
   (cerca "beta_hi escala con W" (beta-hi (* 2.0 w-ref) gravedad h-paso) 5200.0 1e-6)
   (prueba "aterriza con beta_hi" (resultado-caida-aterrizo r-hi))
   (prueba "v_suelo(beta_hi) > 0" (> (resultado-caida-v-suelo r-hi) 0.0))
   (prueba "v_suelo(beta_hi) < v_meta (bracket)" (< (resultado-caida-v-suelo r-hi) v-meta))
   (cerca "v_suelo(beta_hi) ~ g*h/2" (resultado-caida-v-suelo r-hi) (/ (* gravedad h-paso) 2.0) 0.1)
   (cerca "|h * lambda| = z_estable" lambda-h z-estable 1e-9)
   (prueba "zona estable de RK4" (< lambda-h 2.785))
   (prueba "beta = 5000 diverge" (< (resultado-caida-v-suelo inestable) 0.0))
   (prueba "una caida con v < 0 no es un aterrizaje" (not (resultado-caida-aterrizo inestable)))
   (prueba "beta = 5000 > beta_hi se rechaza" (invalido? rechazo))
   (prueba "el mensaje dice cual es el limite" (contiene? (invalido-mensaje rechazo) "2600.00"))
   (prueba "justo por encima de beta_hi" (invalido? (resolver-con-beta 2600.01)))
   (prueba "beta = beta_hi se acepta" (valido? (resolver-con-beta (beta-hi w-ref gravedad h-paso))))
   (prueba "el beta de referencia se acepta" (valido? (resolver-con-beta 569.53)))))

;; --- Integracion: muestreo de la tabla, tope de pasos y recorte del ultimo paso -------
(define pasos-ref (resultado-caida-pasos r-ref))
(define intermedias (reverse (cdr (reverse (cdr filas-ref)))))
(define sin-suelo (integrar-caida w-ref 569.53 1e9 gravedad h-paso))

(define pruebas-integracion
  (append
   (list
    (igual "numero de filas = 2 + floor((pasos - 1) / imprimir-cada)"
           (length filas-ref) (+ 2 (quotient (- pasos-ref 1) imprimir-cada)))
    (prueba "el ultimo paso se recorta: t_suelo < pasos * h"
            (< (resultado-caida-t-suelo r-ref) (* pasos-ref h-paso)))
    (prueba "t_suelo > (pasos - 1) * h" (> (resultado-caida-t-suelo r-ref) (* (- pasos-ref 1) h-paso)))
    (prueba "altura inalcanzable: no aterriza" (not (resultado-caida-aterrizo sin-suelo)))
    (igual "se detiene en max-pasos" (resultado-caida-pasos sin-suelo) max-pasos)
    (prueba "el ultimo estado es el real: sigue cayendo" (> (resultado-caida-v-suelo sin-suelo) 0.0)))
   (let filas-intermedias ((fs intermedias) (k 1) (acum '()))
     (if (null? fs)
         (reverse acum)
         (filas-intermedias (cdr fs) (+ k 1)
                            (cons (cerca "fila intermedia cada imprimir-cada * h segundos"
                                         (fila-t (car fs)) (* k imprimir-cada h-paso) 1e-6)
                                  acum))))))

;; --- Test E: validacion de entrada -----------------------------------------------------
(define pruebas-e
  (list
   (prueba "\"80\"" (valido-igual? (parsear-numero "80") 80.0))
   (prueba "\"  80.5 \"" (valido-igual? (parsear-numero "  80.5 ") 80.5))
   (prueba "\"1e3\"" (valido-igual? (parsear-numero "1e3") 1000.0))
   (prueba "\"-5\" es numero; lo rechaza cada campo" (valido-igual? (parsear-numero "-5") -5.0))
   (prueba "\"abc\"" (invalido? (parsear-numero "abc")))
   (prueba "texto vacio" (invalido? (parsear-numero "")))
   (prueba "complejos no son validos" (invalido? (parsear-numero "1+2i")))
   (prueba "+inf.0" (invalido? (parsear-numero "+inf.0")))
   (prueba "+nan.0" (invalido? (parsear-numero "+nan.0")))
   (prueba "1e999 desborda a infinito" (invalido? (parsear-numero "1e999")))
   (prueba "punto sin decimales" (invalido? (parsear-numero "1.")))
   (prueba "decimal sin parte entera" (invalido? (parsear-numero ".5")))
   (prueba "fracciones exactas" (invalido? (parsear-numero "1/2")))
   (prueba "numeros con prefijo de base" (invalido? (parsear-numero "#x10")))
   (prueba "signo + al inicio" (invalido? (parsear-numero "+5")))
   (prueba "exponente con signo" (valido-igual? (parsear-numero "2.5E-1") 0.25))
   (prueba "masa del paracaidista 80" (valido-igual? (validar-masa-paracaidista "80") 80.0))
   (prueba "masa del paracaidista 0" (invalido? (validar-masa-paracaidista "0")))
   (prueba "masa del paracaidista -5" (invalido? (validar-masa-paracaidista "-5")))
   (prueba "masa del paracaidista kg" (invalido? (validar-masa-paracaidista "kg")))
   (prueba "impedimenta 0" (valido-igual? (validar-masa-impedimenta "0") 0.0))
   (prueba "impedimenta 50" (valido-igual? (validar-masa-impedimenta "50") 50.0))
   (prueba "impedimenta -1" (invalido? (validar-masa-impedimenta "-1")))
   (prueba "impedimenta vacia" (invalido? (validar-masa-impedimenta "")))
   (prueba "altura 1500" (valido-igual? (validar-altura "1500") 1500.0))
   (prueba "altura 0" (invalido? (validar-altura "0")))
   (prueba "altura -10" (invalido? (validar-altura "-10")))
   (prueba "beta 569.5" (valido-igual? (validar-beta "569.5") 569.5))
   (prueba "beta 0" (invalido? (validar-beta "0")))
   (prueba "beta -1" (invalido? (validar-beta "-1")))
   (prueba "mensaje de altura" (mensaje-igual? (validar-altura "0") "Valor invalido: altura"))
   (prueba "mensaje de masa" (mensaje-igual? (validar-masa-paracaidista "0") "Valor invalido: masa del paracaidista"))
   (prueba "mensaje de impedimenta"
           (mensaje-igual? (validar-masa-impedimenta "-1") "Valor invalido: masa de la impedimenta"))
   (prueba "mensaje de beta" (mensaje-igual? (validar-beta "0") "Valor invalido: beta"))
   (prueba "sin argumentos se busca beta" (valido-igual? (parsear-argumentos '()) 'buscar))
   (prueba "--beta 500 simula"
           (let ((m (parsear-argumentos '("--beta" "500"))))
             (and (valido? m) (simular? (valido-valor m)) (= (simular-beta (valido-valor m)) 500.0))))
   (prueba "--beta abc" (mensaje-igual? (parsear-argumentos '("--beta" "abc")) "Valor invalido: beta"))
   (prueba "--beta 0" (mensaje-igual? (parsear-argumentos '("--beta" "0")) "Valor invalido: beta"))
   (prueba "falta el valor" (invalido? (parsear-argumentos '("--beta"))))
   (prueba "sobra un argumento" (invalido? (parsear-argumentos '("--beta" "5" "extra"))))
   (prueba "argumento desconocido" (invalido? (parsear-argumentos '("-x"))))
   (prueba "beta sin --beta" (invalido? (parsear-argumentos '("500"))))
   (prueba "mensaje de argumentos"
           (mensaje-igual? (parsear-argumentos '("-x"))
                           "Argumentos invalidos: use sin argumentos o --beta <valor>"))))

;; --- Entrada: el borde se prueba con puertos de cadena --------------------------------
;; -> (resultado . texto-impreso)
(define (leer texto modo)
  (let ((salida (open-output-string)))
    (let ((resultado (parameterize ((current-input-port (open-input-string texto))
                                    (current-output-port salida))
                       (leer-entrada modo))))
      (cons resultado (get-output-string salida)))))

(define leida-ok (leer "80\n50\n1500\n" 'buscar))
(define leida-corta (leer "-1\n50\n1500\n" 'buscar))

(define pruebas-entrada
  (list
   (prueba "lee los tres datos" (entrada-igual? (car leida-ok) 80.0 50.0 1500.0 'buscar))
   (igual "pide exactamente tres datos" (cdr leida-ok)
          "Masa paracaidista (kg): Masa impedimenta (kg): Altura de salto (m): ")
   (prueba "el modo se copia tal cual a la entrada"
           (let ((r (car (leer "70\n10\n1000\n" (simular 400.0)))))
             (and (valido? r) (= (simular-beta (entrada-modo (valido-valor r))) 400.0))))
   (prueba "acepta fin de linea CRLF"
           (entrada-igual? (car (leer "80\r\n50\r\n1500\r\n" 'buscar)) 80.0 50.0 1500.0 'buscar))
   (prueba "EOF cuenta como texto vacio"
           (mensaje-igual? (car (leer "" 'buscar)) "Valor invalido: masa del paracaidista"))
   (prueba "altura invalida" (mensaje-igual? (car (leer "80\n50\n0\n" 'buscar)) "Valor invalido: altura"))
   (prueba "se detiene en el primer error"
           (mensaje-igual? (car leida-corta) "Valor invalido: masa del paracaidista"))
   (igual "tras el primer error no se piden mas datos" (cdr leida-corta) "Masa paracaidista (kg): ")))

;; --- Test F: valores documentados del Proyecto 1 ---------------------------------------
(define pruebas-f
  (list
   (cerca "W de P1" (simulacion-w sim-ref) 1275.3 1e-9)
   (cerca "beta de P1" beta-busqueda 569.53 0.05)
   (cerca "v_suelo de P1" (resultado-caida-v-suelo r-busqueda) 2.2392 5e-4)
   (cerca "v_suelo en km/h de P1" (* 3.6 (resultado-caida-v-suelo r-busqueda)) 8.061 2e-3)
   (cerca "t_suelo de P1" (resultado-caida-t-suelo r-busqueda) 670.11 0.05)
   (igual "pasos RK4 de P1" (resultado-caida-pasos r-busqueda) 6702)))

;; --- Presentacion y redondeo -----------------------------------------------------------
(define r-fijo (resultado-caida #t 670.1 2.239 1500.0 6702
                                (list (fila 0.0 0.0 0.0) (fila 670.1 2.239 1500.0))))
(define tabla (formatear-tabla w-ref beta-ref gravedad r-fijo))
(define lineas-tabla (lineas tabla))
(define r-negativa (resultado-caida #f 0.84 -6572.416867 171.098103 9
                                    (list (fila 0.84 -6572.416867 171.098103))))
(define fila-negativa (list-ref (lineas (formatear-tabla w-ref beta-ref gravedad r-negativa)) 2))
(define (linea-masas mp mi)
  (formatear-salida (entrada mp mi 1500.0 'buscar) w-ref beta-ref r-fijo h-paso v-meta))
(define resumen-simular
  (formatear-salida (entrada 80.0 50.0 1500.0 (simular 569.53)) w-ref beta-ref r-fijo h-paso v-meta))

(define pruebas-presentacion
  (list
   (igual "la tabla empieza con una linea en blanco" (car lineas-tabla) "")
   (igual "encabezado" (cadr lineas-tabla)
          "      t(s)       v(m/s)         x(m)       v_anal       x_anal")
   (igual "fila inicial en cero" (list-ref lineas-tabla 2)
          "      0.00     0.000000     0.000000     0.000000     0.000000")
   (prueba "la ultima fila lleva la marca [suelo]" (termina? (list-ref lineas-tabla 3) "   [suelo]"))
   (prueba "anchos %10.2f %12.6f %12.6f"
           (empieza? (list-ref lineas-tabla 3) "    670.10     2.239000  1500.000000"))
   (prueba "la tabla termina en salto de linea" (termina? tabla "\n"))
   (prueba "sin aterrizaje no hay marca [suelo]"
           (not (contiene? (formatear-tabla w-ref beta-ref gravedad
                                            (resultado-caida #f 20000.0 1.0 10.0 200000
                                                             (list (fila 0.0 0.0 0.0))))
                           "[suelo]")))
   (prueba "el signo menos queda pegado al numero" (contiene? fila-negativa " -6572.416867 "))
   (prueba "sin espacio entre el signo y los digitos" (not (contiene? fila-negativa "- 6")))
   (prueba "anchos con un valor negativo"
           (empieza? fila-negativa "      0.84 -6572.416867   171.098103 "))
   (prueba "empate exacto: 80.125 -> 80.12, 0.125 -> 0.12"
           (contiene? (linea-masas 80.125 0.125) "masas: 80.12 + 0.12 kg"))
   (prueba "80.675 por su valor binario exacto: 80.67"
           (contiene? (linea-masas 80.675 50.0) "masas: 80.67 + 50.00 kg"))
   (prueba "1.015 por su valor binario exacto: 1.01"
           (contiene? (linea-masas 1.015 50.0) "masas: 1.01 + 50.00 kg"))
   (prueba "el cero negativo se escribe sin signo"
           (contiene? (linea-masas 80.0 -0.0) "masas: 80.00 + 0.00 kg"))
   (igual "resumen completo"
          (formatear-salida (entrada 80.0 50.0 1500.0 'buscar) w-ref beta-ref r-fijo h-paso v-meta)
          (string-append
           "\n=== Resultado ===\n"
           "masas: 80.00 + 50.00 kg | W = 1275.3000 N | H = 1500.00 m\n"
           "beta encontrado: 569.530000 N*s/m\n"
           "v_meta: 2.222222 m/s (8.000 km/h)\n"
           "t_suelo: 670.1000 s\n"
           "x_suelo: 1500.000000 m\n"
           "v_suelo: 2.239000 m/s (8.060 km/h)\n"
           "pasos RK4: 6702 (h = 0.10 s)\n"))
   (prueba "modo simular: beta usado" (contiene? resumen-simular "beta usado: 569.530000 N*s/m"))
   (prueba "modo simular: sin v_meta" (not (contiene? resumen-simular "v_meta")))
   (prueba "modo simular: sin beta encontrado" (not (contiene? resumen-simular "beta encontrado")))
   (igual "aviso sin tolerancia" aviso-sin-tolerancia
          "Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion")))

;; formatear-real directo (los mismos casos que TestMain.hs y test-presentacion.rkt)
(define pruebas-formato
  (list
   (igual "80.675" (formatear-real 80.675 2) "80.67")
   (igual "1.015" (formatear-real 1.015 2) "1.01")
   (igual "80.125" (formatear-real 80.125 2) "80.12")
   (igual "0.125" (formatear-real 0.125 2) "0.12")
   (igual "-0.0" (formatear-real -0.0 2) "0.00")
   (igual "0.5" (formatear-real 0.5 2) "0.50")
   (igual "2.5 sin decimales" (formatear-real 2.5 0) "2")
   (igual "3.5 sin decimales" (formatear-real 3.5 0) "4")
   (igual "0.9999996" (formatear-real 0.9999996 6) "1.000000")
   (igual "-6572.416867" (formatear-real -6572.416867 6) "-6572.416867")
   (igual "-0.001 conserva el signo (como printf)" (formatear-real -0.001 2) "-0.00")
   (igual "1275.3" (formatear-real 1275.3 4) "1275.3000")
   ;; el valor binario exacto, no el racional mas simple
   (igual "80.675 exacto" (flotante->exacto 80.675) (/ 5676998436533043 70368744177664))
   (igual "0.1 exacto" (flotante->exacto 0.1) (/ 3602879701896397 36028797018963968))
   (igual "entero grande" (flotante->exacto 1e20) 100000000000000000000)
   (igual "2^60" (flotante->exacto 1152921504606846976.0) 1152921504606846976)))

;; --- resumen -----------------------------------------------------------------------------
(define grupos
  (list (cons "A (RK4 contra la analitica)" pruebas-a)
        (cons "B (investigacion)" pruebas-b)
        (cons "C (beta_hi)" pruebas-c)
        (cons "Integracion" pruebas-integracion)
        (cons "E (validacion)" pruebas-e)
        (cons "Entrada" pruebas-entrada)
        (cons "F (valores del Proyecto 1)" pruebas-f)
        (cons "Presentacion" pruebas-presentacion)
        (cons "Formato" pruebas-formato)))

(define (fallidas pruebas)
  (let filtrar ((ps pruebas) (acum '()))
    (cond ((null? ps) (reverse acum))
          ((cdr (car ps)) (filtrar (cdr ps) acum))
          (else (filtrar (cdr ps) (cons (car (car ps)) acum))))))

(define (reportar-grupo grupo)
  (let* ((pruebas (cdr grupo))
         (malas (fallidas pruebas)))
    (display (string-append "Test " (car grupo) ": "
                            (number->string (- (length pruebas) (length malas))) "/"
                            (number->string (length pruebas))))
    (newline)
    (for-each (lambda (nombre) (display (string-append "  FALLO: " nombre)) (newline)) malas)
    (length malas)))

(define total (apply + (map (lambda (g) (length (cdr g))) grupos)))
(define total-fallas (apply + (map reportar-grupo grupos)))

(display (string-append (number->string (- total total-fallas)) "/" (number->string total)
                        " pruebas pasaron"))
(newline)
(exit (if (zero? total-fallas) 0 1))
