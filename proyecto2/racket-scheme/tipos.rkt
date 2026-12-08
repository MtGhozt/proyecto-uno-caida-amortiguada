#lang racket/base
;; Tipos de datos del contrato funcional (docs/contrato-funcional.md).
;; Todas las estructuras son inmutables (sin campos #:mutable).
(provide (struct-out entrada)
         (struct-out simular)
         (struct-out fila)
         (struct-out resultado-caida)
         (struct-out beta-encontrada)
         (struct-out beta-aproximada)
         (struct-out sin-bracket)
         (struct-out simulacion)
         (struct-out valido)
         (struct-out invalido))

;; modo: (simular beta) para simular con un beta dado, o el simbolo 'buscar
;; para buscar beta con la biseccion
(struct entrada (masa-paracaidista masa-impedimenta altura modo) #:transparent)
(struct simular (beta) #:transparent)

(struct fila (t v x) #:transparent)

;; Resultado de integrar. t-suelo, v-suelo y x-suelo son el ultimo estado calculado.
;; aterrizo es #t solo si se llego a x = H con v >= 0; si no, el ultimo estado es el
;; punto donde se detuvo la integracion. filas: lista de fila, en orden cronologico.
(struct resultado-caida (aterrizo t-suelo v-suelo x-suelo pasos filas) #:transparent)

;; Resultado de la biseccion (una de tres variantes; no hay estados sin sentido):
;;   beta-encontrada:  |v_suelo(beta) - v_meta| <= tol_v
;;   beta-aproximada:  se agotaron las iteraciones; beta es el ultimo punto medio evaluado
;;   sin-bracket:      v_suelo(beta_lo) y v_suelo(beta_hi) quedan del mismo lado de la meta
(struct beta-encontrada (beta) #:transparent)
(struct beta-aproximada (beta) #:transparent)
(struct sin-bracket () #:transparent)

;; ajuste: 'dado (modo simular), 'encontrado o 'aproximado (modo buscar)
(struct simulacion (w beta ajuste resultado) #:transparent)

;; resultado de una validacion (equivalente a Either de Haskell)
(struct valido (valor) #:transparent)
(struct invalido (mensaje) #:transparent)
