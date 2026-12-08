#lang racket/base
;; Test B: investigacion, modo 2 (buscar beta) con 80 kg + 50 kg desde 1500 m.
(require rackunit
         "../../proyecto2/racket-scheme/constantes.rkt"
         "../../proyecto2/racket-scheme/tipos.rkt"
         "../../proyecto2/racket-scheme/nucleo.rkt")

(define entrada-ref (entrada 80.0 50.0 1500.0 'buscar))
(define resuelta (resolver-caida entrada-ref))
(check-pred valido? resuelta "la busqueda de referencia tiene solucion")
(define sim (valido-valor resuelta))
(define r (simulacion-resultado sim))
(define beta (simulacion-beta sim))

(check-equal? (simulacion-ajuste sim) 'encontrado "la busqueda cumple la tolerancia")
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

;; modo 1: con beta dado (estable), resolver-caida usa ese beta tal cual
(define sim1 (valido-valor (resolver-caida (entrada 80.0 50.0 1500.0 (simular 569.53)))))
(check-= (simulacion-beta sim1) 569.53 1e-12)
(check-equal? (simulacion-ajuste sim1) 'dado)

;; buscar-beta sin bracket: una velocidad meta inalcanzable (1000 m/s) deja
;; v(beta_lo) y v(beta_hi) del mismo lado de la meta
(check-pred sin-bracket? (buscar-beta 1275.3 1500.0 gravedad h-paso 1000.0 tol-v)
            "sin bracket no se inventa un beta")

;; buscar-beta con una tolerancia negativa (|v - v_meta| <= -1 nunca se cumple): agota
;; las max-iter-beta iteraciones y se declara aproximado, con un beta dentro del
;; intervalo. (Tolerancias de 1e-15 o 0.0 si se alcanzan: la biseccion llega al limite
;; del Double y puede dar |v - v_meta| = 0.)
(define aprox (buscar-beta 1275.3 1500.0 gravedad h-paso v-meta -1.0))
(check-pred beta-aproximada? aprox "tolerancia imposible: aproximado")
(check-true (< beta-lo (beta-aproximada-beta aprox) (beta-hi 1275.3 gravedad h-paso)))

;; con tolerancia normal se encuentra
(check-pred beta-encontrada? (buscar-beta 1275.3 1500.0 gravedad h-paso v-meta tol-v))

;; resolver-caida sin solucion: un salto de 0.2 m no tiene beta que alcance la meta
(define sin-solucion (resolver-caida (entrada 80.0 50.0 0.2 'buscar)))
(check-pred invalido? sin-solucion "sin bracket es un error, no un resultado")
(check-true (regexp-match? #rx"^Sin solucion" (invalido-mensaje sin-solucion)))
