#lang racket/base
;; Test E: validacion de entrada (funciones puras).
(require rackunit
         "../../proyecto2/racket-scheme/tipos.rkt"
         "../../proyecto2/racket-scheme/validacion.rkt")

;; parsear-numero
(check-equal? (parsear-numero "80") (valido 80.0))
(check-equal? (parsear-numero "  80.5 ") (valido 80.5))
(check-equal? (parsear-numero "1e3") (valido 1000.0))
(check-equal? (parsear-numero "-5") (valido -5.0) "negativo: es numero; lo rechaza cada campo")
(check-pred invalido? (parsear-numero "abc"))
(check-pred invalido? (parsear-numero ""))
(check-pred invalido? (parsear-numero "1+2i") "complejos no son validos")
(check-pred invalido? (parsear-numero "+inf.0"))
(check-pred invalido? (parsear-numero "+nan.0"))
(check-pred invalido? (parsear-numero "1e999") "desborda a infinito")
(check-pred invalido? (parsear-numero "1.") "punto sin decimales")
(check-pred invalido? (parsear-numero ".5") "decimal sin parte entera")
(check-pred invalido? (parsear-numero "1/2") "fracciones exactas de Racket")
(check-pred invalido? (parsear-numero "#x10") "numeros con prefijo de base")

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
(check-equal? (invalido-mensaje (validar-masa-paracaidista "0"))
              "Valor invalido: masa del paracaidista")
(check-equal? (invalido-mensaje (validar-masa-impedimenta "-1"))
              "Valor invalido: masa de la impedimenta")
(check-equal? (invalido-mensaje (validar-beta "0")) "Valor invalido: beta")

;; argumentos de la linea de comandos: sin argumentos se busca beta; --beta X simula
(check-equal? (parsear-argumentos '()) (valido 'buscar))
(check-equal? (parsear-argumentos '("--beta" "500")) (valido (simular 500.0)))
(check-equal? (invalido-mensaje (parsear-argumentos '("--beta" "abc")))
              "Valor invalido: beta")
(check-equal? (invalido-mensaje (parsear-argumentos '("--beta" "0")))
              "Valor invalido: beta")
(check-pred invalido? (parsear-argumentos '("--beta")) "falta el valor")
(check-pred invalido? (parsear-argumentos '("--beta" "5" "extra")) "sobra un argumento")
(check-pred invalido? (parsear-argumentos '("-x")) "argumento desconocido")
(check-pred invalido? (parsear-argumentos '("500")) "beta sin --beta")
(check-equal? (invalido-mensaje (parsear-argumentos '("-x")))
              "Argumentos invalidos: use sin argumentos o --beta <valor>")
