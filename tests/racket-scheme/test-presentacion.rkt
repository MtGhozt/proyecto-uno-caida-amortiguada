#lang racket/base
;; Formato de salida (funciones puras), identico al de proyecto1/c/main.c.
(require rackunit
         racket/string
         "../../proyecto2/racket-scheme/constantes.rkt"
         "../../proyecto2/racket-scheme/tipos.rkt"
         "../../proyecto2/racket-scheme/presentacion.rkt"
         "../../proyecto2/racket-scheme/formato.rkt")

(define w 1275.3)
(define beta 569.53)
(define r (resultado-caida #t 670.1 2.239 1500.0 6702
                           (list (fila 0.0 0.0 0.0) (fila 670.1 2.239 1500.0))))

;; --- tabla -------------------------------------------------------------------
(define tabla (formatear-tabla w beta gravedad r))
(define lineas-tabla (string-split tabla "\n" #:trim? #f))

(check-equal? (car lineas-tabla) "" "la tabla empieza con una linea en blanco")
(check-equal? (cadr lineas-tabla)
              "      t(s)       v(m/s)         x(m)       v_anal       x_anal")
(check-equal? (caddr lineas-tabla)
              "      0.00     0.000000     0.000000     0.000000     0.000000"
              "fila inicial: t, v, x y analiticas en cero")
(check-true (string-suffix? (cadddr lineas-tabla) "   [suelo]")
            "la ultima fila lleva la marca [suelo]")
(check-true (string-prefix? (cadddr lineas-tabla) "    670.10     2.239000  1500.000000")
            "fila de aterrizaje con anchos %10.2f %12.6f %12.6f")
(check-true (string-suffix? tabla "\n"))

;; sin aterrizaje no hay marca [suelo]
(define sin-suelo (resultado-caida #f 20000.0 1.0 10.0 200000 (list (fila 0.0 0.0 0.0))))
(check-false (string-contains? (formatear-tabla w beta gravedad sin-suelo) "[suelo]"))

;; numeros negativos: el signo va pegado al numero (sin espacio) y se respeta el ancho
(define negativa (resultado-caida #f 0.84 -6572.416867 171.098103 9
                                  (list (fila 0.84 -6572.416867 171.098103))))
;; lineas: "", encabezado, la unica fila
(define fila-negativa (caddr (string-split (formatear-tabla w beta gravedad negativa) "\n" #:trim? #f)))
(check-true (string-contains? fila-negativa " -6572.416867 ")
            "el signo menos queda pegado al numero")
(check-false (string-contains? fila-negativa "- 6")
             "sin espacio entre el signo y los digitos")
(check-false (string-contains? fila-negativa "[suelo]") "sin aterrizaje no hay marca")
(check-true (string-prefix? fila-negativa "      0.84 -6572.416867   171.098103 ")
            "anchos %10.2f %12.6f %12.6f con un valor negativo")

;; empates exactos de redondeo: como printf de C, gana el par (80.125 -> 80.12, 0.125 -> 0.12)
(define e-empate (entrada 80.125 0.125 1500.0 'buscar))
(define resumen-empate (formatear-salida e-empate w beta r h-paso v-meta))
(check-true (string-contains? resumen-empate "masas: 80.12 + 0.12 kg")
            "el redondeo de empates exactos coincide con printf de C")

;; politica comun con Haskell y el P1: se redondea el valor binario exacto (80.675 se guarda como
;; 80.67499..., 1.015 como 1.01499...) y el cero negativo se escribe sin signo
(define (linea-masas mp mi)
  (formatear-salida (entrada mp mi 1500.0 'buscar) w beta r h-paso v-meta))
(check-true (string-contains? (linea-masas 80.675 50.0) "masas: 80.67 + 50.00 kg")
            "80.675 se redondea por su valor binario exacto: 80.67")
(check-true (string-contains? (linea-masas 1.015 50.0) "masas: 1.01 + 50.00 kg")
            "1.015 se redondea por su valor binario exacto: 1.01")
(check-true (string-contains? (linea-masas 80.0 -0.0) "masas: 80.00 + 0.00 kg")
            "el cero negativo se escribe sin signo")

;; formatear-real directo (los mismos casos que TestMain.hs)
(check-equal? (formatear-real 80.675 2) "80.67")
(check-equal? (formatear-real 1.015 2) "1.01")
(check-equal? (formatear-real 80.125 2) "80.12")
(check-equal? (formatear-real 0.125 2) "0.12")
(check-equal? (formatear-real -0.0 2) "0.00")
(check-equal? (formatear-real 0.5 2) "0.50")
(check-equal? (formatear-real 2.5 0) "2")
(check-equal? (formatear-real 3.5 0) "4")
(check-equal? (formatear-real 0.9999996 6) "1.000000")
(check-equal? (formatear-real -6572.416867 6) "-6572.416867")
(check-equal? (formatear-real -0.001 2) "-0.00" "un negativo que redondea a cero conserva el signo (como printf)")
(check-equal? (formatear-real 1275.3 4) "1275.3000")

;; --- resumen ------------------------------------------------------------------
(define e-buscar (entrada 80.0 50.0 1500.0 'buscar))
(define resumen (formatear-salida e-buscar w beta r h-paso v-meta))
(check-equal?
 resumen
 (string-append
  "\n=== Resultado ===\n"
  "masas: 80.00 + 50.00 kg | W = 1275.3000 N | H = 1500.00 m\n"
  "beta encontrado: 569.530000 N*s/m\n"
  "v_meta: 2.222222 m/s (8.000 km/h)\n"
  "t_suelo: 670.1000 s\n"
  "x_suelo: 1500.000000 m\n"
  "v_suelo: 2.239000 m/s (8.060 km/h)\n"
  "pasos RK4: 6702 (h = 0.10 s)\n"))

;; modo 1: el texto de beta cambia y no hay v_meta
(define e-simular (entrada 80.0 50.0 1500.0 (simular 569.53)))
(define resumen1 (formatear-salida e-simular w beta r h-paso v-meta))
(check-true (string-contains? resumen1 "beta usado: 569.530000 N*s/m"))
(check-false (string-contains? resumen1 "v_meta"))
(check-false (string-contains? resumen1 "beta encontrado"))

;; aviso cuando no se alcanza la tolerancia
(check-equal? aviso-sin-tolerancia
              "Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion")
