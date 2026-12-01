#lang racket/base
;; Test C: estabilidad de beta_hi = z_estable * W / (g * h).
(require rackunit
         "../../src/scheme/constantes.rkt"
         "../../src/scheme/tipos.rkt"
         "../../src/scheme/nucleo.rkt")

(define w (peso-total 80.0 50.0 gravedad))

(check-= (beta-hi w gravedad h-paso) 2600.0 1e-6 "beta_hi = 2600 para W = 1275.3")

;; beta_hi no depende de que sea un valor fijo: escala con W
(check-= (beta-hi (* 2.0 w) gravedad h-paso) 5200.0 1e-6)

;; la integracion con beta_hi no diverge: aterriza con velocidad positiva y pequena
(define r (integrar-caida w (beta-hi w gravedad h-paso) 1500.0 gravedad h-paso))
(check-true (resultado-caida-aterrizo r) "aterriza con beta_hi")
(check-true (> (resultado-caida-v-suelo r) 0.0) "v_suelo > 0")
(check-true (< (resultado-caida-v-suelo r) v-meta) "v_suelo < v_meta (bracket)")
(check-= (resultado-caida-v-suelo r) (/ (* gravedad h-paso) 2.0) 0.1
         "v_suelo(beta_hi) ~ g*h/2 ~ 0.49 m/s, no -6572 m/s")

;; |h * lambda| = z_estable (zona estable de RK4: < 2.785)
(define lambda-h (* h-paso (/ (* (beta-hi w gravedad h-paso) gravedad) w)))
(check-= lambda-h z-estable 1e-9)
(check-true (< lambda-h 2.785))

;; el valor fijo anterior (5000) es inestable: la velocidad se vuelve negativa
(define inestable (integrar-caida w 5000.0 1500.0 gravedad h-paso))
(check-true (< (resultado-caida-v-suelo inestable) 0.0)
            "documenta por que beta_hi = 5000 fijo es incorrecto")
