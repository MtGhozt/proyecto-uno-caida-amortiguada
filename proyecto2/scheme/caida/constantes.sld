;; Constantes congeladas (iguales a docs/algoritmo.md y al Proyecto 1). Scheme estandar R7RS.
;; beta_hi NO es constante: se calcula con (beta-hi w g h) en nucleo.sld.
(define-library (caida constantes)
  (export gravedad h-paso v-meta tol-v beta-lo z-estable
          max-iter-beta imprimir-cada max-pasos kmh-por-ms)
  (import (scheme base))
  (begin
    (define gravedad 9.81)            ; m/s^2
    (define h-paso 0.1)               ; s, paso RK4
    (define v-meta (/ 20.0 9.0))      ; m/s (8 km/h)
    (define tol-v 0.05)               ; m/s, tolerancia de v_suelo en la busqueda
    (define beta-lo 1.0)              ; N*s/m, extremo inferior de la biseccion
    (define z-estable 2.0)            ; beta_hi = z-estable * W / (g * h)
    (define max-iter-beta 60)         ; iteraciones maximas de biseccion
    (define imprimir-cada 50)         ; una fila de tabla cada 50 pasos
    (define max-pasos 200000)         ; pasos RK4 maximos por simulacion
    (define kmh-por-ms 3.6)))         ; m/s a km/h
