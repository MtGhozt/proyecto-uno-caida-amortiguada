#lang racket/base
;; Borde impuro de entrada: pide y valida los datos, una linea por dato.
;; Cada campo se valida con una funcion pura de validacion.rkt.
(require "tipos.rkt"
         "validacion.rkt")

(provide leer-entrada)

;; Muestra el prompt, lee una linea (EOF cuenta como texto vacio) y, si es
;; valida, sigue con `seguir`; si no, devuelve el (invalido mensaje).
(define (pedir prompt validar seguir)
  (display prompt)
  (flush-output)
  (define linea (read-line (current-input-port) 'any))
  (define resultado (validar (if (eof-object? linea) "" linea)))
  (if (valido? resultado)
      (seguir (valido-valor resultado))
      resultado))

;; -> (valido entrada) o (invalido mensaje)
(define (leer-entrada)
  (pedir "Modo (1=simular con beta, 2=buscar beta): " validar-modo
         (lambda (modo)
           (pedir "Masa paracaidista (kg): " validar-masa-paracaidista
                  (lambda (masa-p)
                    (pedir "Masa impedimenta (kg): " validar-masa-impedimenta
                           (lambda (masa-i)
                             (pedir "Altura de salto (m): " validar-altura
                                    (lambda (altura)
                                      (if (= modo 1)
                                          (pedir "Beta (N*s/m): " validar-beta
                                                 (lambda (beta)
                                                   (valido (entrada masa-p masa-i altura
                                                                    (simular beta)))))
                                          (valido (entrada masa-p masa-i altura
                                                           'buscar)))))))))))) 
