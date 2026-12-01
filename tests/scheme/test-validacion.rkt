#lang racket/base
;; Test E: validacion de entrada (funciones puras).
(require rackunit
         "../../src/scheme/tipos.rkt"
         "../../src/scheme/validacion.rkt")

;; parsear-numero
(check-equal? (parsear-numero "80") (valido 80.0))
(check-equal? (parsear-numero "  80.5 ") (valido 80.5))
(check-equal? (parsear-numero "1e3") (valido 1000.0))
(check-pred invalido? (parsear-numero "abc"))
(check-pred invalido? (parsear-numero ""))
(check-pred invalido? (parsear-numero "1+2i") "complejos no son validos")
(check-pred invalido? (parsear-numero "+inf.0"))
(check-pred invalido? (parsear-numero "+nan.0"))

;; modo
(check-equal? (validar-modo "1") (valido 1))
(check-equal? (validar-modo "2") (valido 2))
(check-pred invalido? (validar-modo "0"))
(check-pred invalido? (validar-modo "3"))
(check-pred invalido? (validar-modo "1.5"))
(check-pred invalido? (validar-modo "x"))

;; masa del paracaidista > 0
(check-equal? (validar-masa-paracaidista "80") (valido 80.0))
(check-pred invalido? (validar-masa-paracaidista "0"))
(check-pred invalido? (validar-masa-paracaidista "-5"))
(check-pred invalido? (validar-masa-paracaidista "kg"))

;; masa de la impedimenta >= 0
(check-equal? (validar-masa-impedimenta "0") (valido 0.0))
(check-equal? (validar-masa-impedimenta "50") (valido 50.0))
(check-pred invalido? (validar-masa-impedimenta "-1"))
(check-pred invalido? (validar-masa-impedimenta ""))

;; altura > 0
(check-equal? (validar-altura "1500") (valido 1500.0))
(check-pred invalido? (validar-altura "0"))
(check-pred invalido? (validar-altura "-10"))

;; beta > 0
(check-equal? (validar-beta "569.5") (valido 569.5))
(check-pred invalido? (validar-beta "0"))
(check-pred invalido? (validar-beta "-1"))

;; los mensajes dicen que campo fallo
(check-equal? (invalido-mensaje (validar-altura "0")) "Valor invalido: altura")
(check-equal? (invalido-mensaje (validar-modo "9")) "Valor invalido: modo")
(check-equal? (invalido-mensaje (validar-masa-paracaidista "0"))
              "Valor invalido: masa del paracaidista")
(check-equal? (invalido-mensaje (validar-masa-impedimenta "-1"))
              "Valor invalido: masa de la impedimenta")
(check-equal? (invalido-mensaje (validar-beta "0")) "Valor invalido: beta")
