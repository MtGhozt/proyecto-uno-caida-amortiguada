#lang racket/base
;; Validacion pura de la entrada. Cada funcion recibe texto y devuelve
;; (valido valor) o (invalido mensaje); nunca lanza excepciones ni hace E/S.
(require racket/string
         "tipos.rkt")

(provide parsear-numero validar-masa-paracaidista
         validar-masa-impedimenta validar-altura validar-beta
         parsear-argumentos)

;; Decimal con digitos antes (y despues) del punto y exponente opcional.
(define rx-numero #px"^-?[0-9]+(\\.[0-9]+)?([eE][+-]?[0-9]+)?$")

(define (mensaje-invalido campo)
  (string-append "Valor invalido: " campo))

;; texto -> real finito, o error
(define (parsear-numero texto)
  (define limpio (string-trim texto))
  (define n (and (regexp-match? rx-numero limpio) (string->number limpio)))
  (if (and n (rational? n))
      (valido (exact->inexact n))
      (invalido (mensaje-invalido "numero"))))

;; Aplica el parseo y un predicado; el mensaje nombra el campo que fallo.
(define (validar-campo campo cumple? texto)
  (define r (parsear-numero texto))
  (if (and (valido? r) (cumple? (valido-valor r)))
      r
      (invalido (mensaje-invalido campo))))

(define (validar-masa-paracaidista texto)
  (validar-campo "masa del paracaidista" positive? texto))

(define (validar-masa-impedimenta texto)
  (validar-campo "masa de la impedimenta" (lambda (n) (>= n 0.0)) texto))

(define (validar-altura texto)
  (validar-campo "altura" positive? texto))

(define (validar-beta texto)
  (validar-campo "beta" positive? texto))

;; Argumentos de la linea de comandos -> (valido modo) o (invalido mensaje).
;; Sin argumentos se busca beta ('buscar); con "--beta X" se simula con ese beta.
(define mensaje-argumentos
  "Argumentos invalidos: use sin argumentos o --beta <valor>")

(define (parsear-argumentos args)
  (cond
    [(null? args) (valido 'buscar)]
    [(and (equal? (car args) "--beta") (= (length args) 2))
     (define beta (validar-beta (cadr args)))
     (if (valido? beta)
         (valido (simular (valido-valor beta)))
         beta)]
    [else (invalido mensaje-argumentos)]))
