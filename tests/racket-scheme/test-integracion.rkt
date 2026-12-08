#lang racket/base
;; Integracion: muestreo de la tabla, tope de pasos y recorte del ultimo paso.
(require rackunit
         "../../proyecto2/racket-scheme/constantes.rkt"
         "../../proyecto2/racket-scheme/tipos.rkt"
         "../../proyecto2/racket-scheme/nucleo.rkt")

(define w (peso-total 80.0 50.0 gravedad))
(define r (integrar-caida w 569.53 1500.0 gravedad h-paso))
(define filas (resultado-caida-filas r))
(define pasos (resultado-caida-pasos r))

;; filas: la inicial, una cada imprimir-cada pasos (sin contar el paso de aterrizaje)
;; y la de aterrizaje
(check-equal? (length filas) (+ 2 (quotient (- pasos 1) imprimir-cada))
              "numero de filas = 2 + floor((pasos - 1) / imprimir-cada)")

;; las filas intermedias estan separadas por imprimir-cada * h segundos
(define intermedias (reverse (cdr (reverse (cdr filas)))))
(for ([f (in-list intermedias)] [k (in-naturals 1)])
  (check-= (fila-t f) (* k imprimir-cada h-paso) 1e-6
           (format "fila ~a en t = ~a" k (* k imprimir-cada h-paso))))

;; el aterrizaje cae exactamente en la altura y el ultimo paso fue recortado
(check-= (resultado-caida-x-suelo r) 1500.0 1e-6)
(check-true (< (resultado-caida-t-suelo r) (* pasos h-paso))
            "el ultimo paso se recorta: t_suelo < pasos * h")
(check-true (> (resultado-caida-t-suelo r) (* (- pasos 1) h-paso)))

;; tope de pasos: una altura inalcanzable en max-pasos * h segundos no aterriza
(define sin-suelo (integrar-caida w 569.53 1e9 gravedad h-paso))
(check-false (resultado-caida-aterrizo sin-suelo) "no aterriza")
(check-equal? (resultado-caida-pasos sin-suelo) max-pasos "se detiene en max-pasos")
(check-true (> (resultado-caida-v-suelo sin-suelo) 0.0)
            "el ultimo estado es el real: sigue cayendo")
