#lang racket/base
;; El borde de entrada se prueba con puertos de cadena: sin consola ni archivos.
(require rackunit
         racket/port
         "../../proyecto2/racket-scheme/tipos.rkt"
         "../../proyecto2/racket-scheme/entrada.rkt")

;; Devuelve (values resultado texto-impreso) al leer `texto` como entrada estandar.
(define (leer texto modo)
  (define salida (open-output-string))
  (define resultado
    (parameterize ([current-input-port (open-input-string texto)]
                   [current-output-port salida])
      (leer-entrada modo)))
  (values resultado (get-output-string salida)))

(define-values (ok impreso) (leer "80\n50\n1500\n" 'buscar))
(check-equal? ok (valido (entrada 80.0 50.0 1500.0 'buscar)))
(check-equal? impreso
              "Masa paracaidista (kg): Masa impedimenta (kg): Altura de salto (m): "
              "pide exactamente tres datos")

(define-values (con-beta _) (leer "70\n10\n1000\n" (simular 400.0)))
(check-equal? con-beta (valido (entrada 70.0 10.0 1000.0 (simular 400.0)))
              "el modo se copia tal cual a la entrada")

(define-values (crlf _crlf) (leer "80\r\n50\r\n1500\r\n" 'buscar))
(check-equal? crlf (valido (entrada 80.0 50.0 1500.0 'buscar)) "acepta fin de linea CRLF")

(define-values (vacia _v) (leer "" 'buscar))
(check-equal? vacia (invalido "Valor invalido: masa del paracaidista")
              "EOF cuenta como texto vacio")

(define-values (mala-altura _a) (leer "80\n50\n0\n" 'buscar))
(check-equal? mala-altura (invalido "Valor invalido: altura"))

(define-values (para-en-el-primero impreso-corto) (leer "-1\n50\n1500\n" 'buscar))
(check-equal? para-en-el-primero (invalido "Valor invalido: masa del paracaidista"))
(check-equal? impreso-corto "Masa paracaidista (kg): "
              "tras el primer error no se piden mas datos")
