#lang racket/base
;; Proyecto 2 (Racket): caida amortiguada. `main` solo orquesta la E/S;
;; la fisica vive en nucleo.rkt (puro).
;; Ejecutar:  racket src/scheme/main.rkt   (entrada: 2, 80, 50, 1500)
(require "constantes.rkt"
         "tipos.rkt"
         "nucleo.rkt"
         "entrada.rkt"
         "presentacion.rkt")

(provide main)

;; Imprime segun el resultado y devuelve el codigo de salida (0 o 1).
(define (reportar e sim)
  (define r (simulacion-resultado sim))
  (cond
    [(resultado-caida-aterrizo r)
     (mostrar-tabla (simulacion-w sim) (simulacion-beta sim) gravedad r)
     (mostrar-salida e (simulacion-w sim) (simulacion-beta sim) r h-paso v-meta)
     0]
    [else
     (eprintf "Sin aterrizaje: no se alcanzo el suelo en ~a pasos\n" max-pasos)
     1]))

(define (main)
  (displayln "Proyecto dos: caida amortiguada (Racket)")
  (define leida (leer-entrada))
  (cond
    [(invalido? leida)
     (eprintf "~a\n" (invalido-mensaje leida))
     1]
    [else
     (define e (valido-valor leida))
     (define sim (resolver-caida e))
     (unless (simulacion-encontrado sim)
       (displayln aviso-sin-tolerancia))
     (reportar e sim)]))

(module+ main
  (exit (main)))
