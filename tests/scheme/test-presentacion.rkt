#lang racket/base
;; Formato de salida (funciones puras), identico al de src/c/main.c.
(require rackunit
         racket/string
         "../../src/scheme/constantes.rkt"
         "../../src/scheme/tipos.rkt"
         "../../src/scheme/presentacion.rkt")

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
