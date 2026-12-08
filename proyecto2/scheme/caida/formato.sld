;; Politica de redondeo comun con Haskell, Racket Scheme y el Proyecto 1 (ver
;; docs/contrato-funcional.md): se redondea el valor binario exacto al mas cercano, un empate
;; exacto va al digito par, siempre se escribe el cero antes del punto y el cero negativo se
;; escribe sin signo. Scheme estandar R7RS.
(define-library (caida formato)
  (export formatear-real flotante->exacto)
  (import (scheme base)
          (scheme inexact))
  (begin
    ;; 2^53: desde aqui todo flotante es un entero par, y dividirlo entre 2 es exacto.
    (define dos-a-la-53 9007199254740992.0)

    ;; Valor binario EXACTO de un flotante finito x >= 0, como racional exacto.
    ;; No se usa (exact x) directamente: R7RS permite que devuelva un racional cercano y no el
    ;; valor exacto (Gauche da 3227/40 para 80.675, que se guarda como 80.67499...). Aqui solo
    ;; se aplica `exact` a enteros menores que 2^53, que si son exactos en cualquier Scheme.
    ;; Multiplicar o dividir un flotante entre 2 no pierde precision.
    (define (flotante->exacto x)
      (cond
        ((exact? x) x)
        ((not (finite? x)) (error "flotante->exacto: valor no finito" x))
        ((>= x dos-a-la-53) (* 2 (flotante->exacto (/ x 2.0))))
        ((= x (floor x)) (exact x))
        (else (/ (flotante->exacto (* x 2.0)) 2))))

    ;; x con `decimales` decimales (>= 0) -> texto.
    ;; Ejemplos: 80.675 -> "80.67" (se guarda como 80.67499...), 80.125 -> "80.12" (empate
    ;; exacto, gana el par), -0.0 -> "0.00". `round` de R7RS lleva los empates al par.
    (define (formatear-real x decimales)
      (let* ((escala (expt 10 decimales))
             (n (round (* (flotante->exacto (abs x)) escala)))
             (entero (quotient n escala))
             (digitos (number->string (remainder n escala))))
        (string-append (if (< x 0) "-" "")
                       (number->string entero)
                       (if (> decimales 0)
                           (string-append "."
                                          (make-string (- decimales (string-length digitos))
                                                       #\0)
                                          digitos)
                           ""))))))
