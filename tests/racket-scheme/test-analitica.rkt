#lang racket/base
;; Test A: RK4 contra la solucion analitica, mas pruebas unitarias del nucleo.
(require rackunit
         "../../proyecto2/racket-scheme/constantes.rkt"
         "../../proyecto2/racket-scheme/tipos.rkt"
         "../../proyecto2/racket-scheme/nucleo.rkt")

(define w-ref (peso-total 80.0 50.0 gravedad))   ; 1275.3 N
(define beta-ref 569.53)                         ; beta de referencia (P1)
(define altura-ref 1500.0)

;; --- pruebas unitarias ---------------------------------------------------
(check-= w-ref 1275.3 1e-9 "W = (80 + 50) * 9.81")
(check-= (peso-total 80.0 0.0 gravedad) 784.8 1e-9 "impedimenta cero")

(check-= (f-velocidad 0.0 gravedad beta-ref w-ref) gravedad 1e-12
         "f(0) = g")
(check-= (f-velocidad (/ w-ref beta-ref) gravedad beta-ref w-ref) 0.0 1e-9
         "f(v_limite) = 0")

(check-= (v-analitica 0.0 w-ref beta-ref gravedad) 0.0 1e-12 "v(0) = 0")
(check-= (x-analitica 0.0 w-ref beta-ref gravedad) 0.0 1e-12 "x(0) = 0")
(check-= (v-analitica 1e6 w-ref beta-ref gravedad) (/ w-ref beta-ref) 1e-9
         "v(t) tiende a W/beta")

;; x(t) analitica: su derivada debe ser v(t) (el enunciado oficial la escribe
;; x = (W/beta) (t + (W/(beta g)) e^(-beta g t/W) - W/(beta g)); regresion de
;; la formula del P1, a la que le faltaba el factor W/beta en los dos ultimos terminos)
(for ([t (in-list '(0.1 1.0 10.0 100.0))])
  (define d 1e-6)
  (define derivada (/ (- (x-analitica (+ t d) w-ref beta-ref gravedad)
                         (x-analitica (- t d) w-ref beta-ref gravedad))
                      (* 2.0 d)))
  (check-= derivada (v-analitica t w-ref beta-ref gravedad) 1e-5
           (format "dx/dt = v en t=~a" t)))

;; un paso RK4 desde el reposo: el error local de RK4 con h*lambda = 0.44 es ~3e-4
(let-values ([(v x) (paso-rk4 0.1 0.0 0.0 gravedad beta-ref w-ref)])
  (check-= v (v-analitica 0.1 w-ref beta-ref gravedad) 1e-3
           "un paso RK4 desde el reposo coincide con la analitica")
  (check-= x (x-analitica 0.1 w-ref beta-ref gravedad) 1e-3))

;; --- integracion completa -------------------------------------------------
(define r (integrar-caida w-ref beta-ref altura-ref gravedad h-paso))

(check-true (resultado-caida-aterrizo r) "aterriza")
(check-= (resultado-caida-x-suelo r) altura-ref 1e-6 "x_suelo = H")

(define filas (resultado-caida-filas r))
(check-equal? (fila-t (car filas)) 0.0 "primera fila en t = 0")
(check-true (> (length filas) 100) "tabla con muchas filas")

;; Test A: error numerico contra la analitica en cada fila de la tabla
(for ([f (in-list filas)])
  (define t (fila-t f))
  (check-= (fila-v f) (v-analitica t w-ref beta-ref gravedad) 1e-4
           (format "v en t=~a" t))
  (check-= (fila-x f) (x-analitica t w-ref beta-ref gravedad) 1e-2
           (format "x en t=~a" t)))
