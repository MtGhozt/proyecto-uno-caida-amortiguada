#lang racket/base
;; Politica de redondeo comun con Haskell y con el Proyecto 1 (ver docs/contrato-funcional.md):
;; se redondea el valor binario exacto al mas cercano, un empate exacto va al digito par, siempre
;; se escribe el cero antes del punto y el cero negativo se escribe sin signo.
;; No usa real->decimal-string: escribe -0.0 como "-0.00".
(provide formatear-real)

;; x con `decimales` decimales (>= 0) -> texto.
;; Ejemplos: 80.675 -> "80.67" (se guarda como 80.67499...), 80.125 -> "80.12" (empate exacto,
;; gana el par), -0.0 -> "0.00".
(define (formatear-real x decimales)
  (define escala (expt 10 decimales))
  ;; inexact->exact da el valor binario exacto; round sobre exactos lleva los empates al par
  (define n (round (* (abs (inexact->exact x)) escala)))
  (define-values (entero resto) (quotient/remainder n escala))
  (define digitos (number->string resto))
  (string-append (if (< x 0) "-" "")
                 (number->string entero)
                 (if (> decimales 0)
                     (string-append "." (make-string (- decimales (string-length digitos)) #\0)
                                    digitos)
                     "")))
