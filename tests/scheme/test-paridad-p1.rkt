#lang racket/base
;; Test F: paridad con el Proyecto 1 (referencia documentada en docs/revision-grupo.md
;; y docs/algoritmo.md: beta ~ 569.53, v_suelo ~ 2.2392, t_suelo ~ 670.11, 6702 pasos).
(require rackunit
         "../../src/scheme/tipos.rkt"
         "../../src/scheme/nucleo.rkt")

(define sim (resolver-caida (entrada 80.0 50.0 1500.0 'buscar)))
(define r (simulacion-resultado sim))

(check-= (simulacion-w sim) 1275.3 1e-9)
(check-= (simulacion-beta sim) 569.53 0.05 "beta de P1")
(check-= (resultado-caida-v-suelo r) 2.2392 5e-4 "v_suelo de P1")
(check-= (* 3.6 (resultado-caida-v-suelo r)) 8.061 2e-3 "v_suelo en km/h de P1")
(check-= (resultado-caida-t-suelo r) 670.11 0.05 "t_suelo de P1")
(check-equal? (resultado-caida-pasos r) 6702 "pasos RK4 de P1")
