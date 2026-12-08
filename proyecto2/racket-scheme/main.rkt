#lang racket/base
;; Proyecto 2 (Racket Scheme): caida amortiguada. `main` solo orquesta la E/S;
;; la fisica vive en nucleo.rkt (puro). La version en Scheme estandar R7RS esta en proyecto2/scheme.
;; Ejecutar:  racket proyecto2/racket-scheme/main.rkt              (busca beta; datos 80, 50, 1500)
;;            racket proyecto2/racket-scheme/main.rkt --beta 569.53  (simula con ese beta)
(require "constantes.rkt"
         "tipos.rkt"
         "nucleo.rkt"
         "validacion.rkt"
         "entrada.rkt"
         "presentacion.rkt")

(provide main)

;; Imprime segun el resultado y devuelve el codigo de salida (0 o 1).
(define (reportar e sim)
  (define r (simulacion-resultado sim))
  (cond
    [(resultado-caida-aterrizo r)
     (when (eq? (simulacion-ajuste sim) 'aproximado)
       (displayln aviso-sin-tolerancia))
     (mostrar-tabla (simulacion-w sim) (simulacion-beta sim) gravedad r)
     (mostrar-salida e (simulacion-w sim) (simulacion-beta sim) r h-paso v-meta)
     0]
    [else
     (eprintf "Sin aterrizaje: no se llego al suelo con velocidad positiva en ~a pasos\n"
              (resultado-caida-pasos r))
     1]))

;; Imprime el error y devuelve el codigo de salida 1.
(define (fallar mensaje)
  (eprintf "~a\n" mensaje)
  1)

;; args: lista de argumentos de la linea de comandos.
(define (main args)
  (displayln "Proyecto dos: caida amortiguada (Racket Scheme)")
  (define modo (parsear-argumentos args))
  (cond
    [(invalido? modo) (fallar (invalido-mensaje modo))]
    [else
     (define leida (leer-entrada (valido-valor modo)))
     (cond
       [(invalido? leida) (fallar (invalido-mensaje leida))]
       [else
        (define e (valido-valor leida))
        (define resuelta (resolver-caida e))
        (if (invalido? resuelta)
            (fallar (invalido-mensaje resuelta))
            (reportar e (valido-valor resuelta)))])]))

(module+ main
  (exit (main (vector->list (current-command-line-arguments)))))
