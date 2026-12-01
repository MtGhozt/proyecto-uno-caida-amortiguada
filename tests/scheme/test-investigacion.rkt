#lang racket/base
;; Test B: investigacion, modo 2 con 80 kg + 50 kg desde 1500 m.
(require rackunit
         "../../src/scheme/constantes.rkt"
         "../../src/scheme/tipos.rkt"
         "../../src/scheme/nucleo.rkt")

(define entrada-ref (entrada 80.0 50.0 1500.0 'buscar))
(define sim (resolver-caida entrada-ref))
(define r (simulacion-resultado sim))
(define beta (simulacion-beta sim))

(check-true (simulacion-encontrado sim) "la busqueda cumple la tolerancia")
(check-true (resultado-caida-aterrizo r) "aterriza")
(check-= (simulacion-w sim) 1275.3 1e-9 "W")
(check-true (and (>= beta 500.0) (<= beta 650.0)) "beta razonable")
(check-true (<= (abs (- (resultado-caida-v-suelo r) v-meta)) tol-v)
            "|v_suelo - v_meta| <= tol_v")
(check-= (resultado-caida-x-suelo r) 1500.0 1e-6 "x_suelo = H")
(check-= (resultado-caida-t-suelo r) 670.0 1.0 "t_suelo cerca de 670 s")

;; la tabla termina en el aterrizaje
(define ultima (car (reverse (resultado-caida-filas r))))
(check-= (fila-t ultima) (resultado-caida-t-suelo r) 1e-12)
(check-= (fila-v ultima) (resultado-caida-v-suelo r) 1e-12)
(check-= (fila-x ultima) (resultado-caida-x-suelo r) 1e-12)

;; modo 1: con beta dado, resolver-caida usa ese beta tal cual
(define sim1 (resolver-caida (entrada 80.0 50.0 1500.0 (simular 569.53))))
(check-= (simulacion-beta sim1) 569.53 1e-12)
(check-true (simulacion-encontrado sim1))

;; buscar-beta sin bracket: una velocidad meta inalcanzable (1000 m/s) deja
;; v(beta_lo) y v(beta_hi) del mismo lado de la meta
(define sin-bracket (buscar-beta 1275.3 1500.0 gravedad h-paso 1000.0 tol-v))
(check-false (busqueda-beta-encontrado sin-bracket)
             "sin bracket no se declara encontrado")
