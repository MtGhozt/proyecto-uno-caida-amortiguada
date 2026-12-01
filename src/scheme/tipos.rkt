#lang racket/base
;; Tipos de datos del contrato funcional (docs/contrato-funcional.md).
;; Todas las estructuras son inmutables (sin campos #:mutable).
(provide (struct-out entrada)
         (struct-out simular)
         (struct-out fila)
         (struct-out resultado-caida)
         (struct-out busqueda-beta)
         (struct-out simulacion)
         (struct-out valido)
         (struct-out invalido))

;; modo: (simular beta) para el modo 1, o el simbolo 'buscar para el modo 2
(struct entrada (masa-paracaidista masa-impedimenta altura modo) #:transparent)
(struct simular (beta) #:transparent)

(struct fila (t v x) #:transparent)

;; filas: lista de fila, en orden cronologico
(struct resultado-caida (aterrizo t-suelo v-suelo x-suelo pasos filas) #:transparent)

(struct busqueda-beta (beta encontrado) #:transparent)

(struct simulacion (w beta encontrado resultado) #:transparent)

;; resultado de una validacion (equivalente a Either de Haskell)
(struct valido (valor) #:transparent)
(struct invalido (mensaje) #:transparent)
