#lang racket/base
;; Presentacion: el texto se construye con funciones puras (formatear-*) y
;; solo mostrar-* imprime. Formato identico a proyecto1/c/main.c.
(require racket/format
         racket/string
         "constantes.rkt"
         "tipos.rkt"
         "nucleo.rkt"
         "formato.rkt")

(provide formatear-tabla formatear-salida aviso-sin-tolerancia
         mostrar-tabla mostrar-salida)

(define aviso-sin-tolerancia
  "Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion")

;; numero con `decimales` (>= 1) decimales, alineado a la derecha en `ancho` columnas.
;; formatear-real aplica la politica de redondeo comun con Haskell y el P1 (valor binario exacto,
;; empate al par, cero negativo sin signo). El relleno va DESPUES de formatear: ~r con #:min-width
;; separaba el signo menos de los digitos.
(define (num x decimales ancho)
  (~a (formatear-real x decimales) #:min-width ancho #:align 'right))

(define (texto s ancho)
  (~a s #:min-width ancho #:align 'right))

(define (formatear-encabezado)
  (string-append
   (string-join (list (texto "t(s)" 10) (texto "v(m/s)" 12) (texto "x(m)" 12)
                      (texto "v_anal" 12) (texto "x_anal" 12))
                " ")
   "\n"))

(define (formatear-fila f w beta g marca)
  (define t (fila-t f))
  (string-append
   (string-join (list (num t 2 10)
                      (num (fila-v f) 6 12)
                      (num (fila-x f) 6 12)
                      (num (v-analitica t w beta g) 6 12)
                      (num (x-analitica t w beta g) 6 12))
                " ")
   marca
   "\n"))

;; Tabla numerica junto a la solucion analitica; marca [suelo] en la ultima fila.
(define (formatear-tabla w beta g r)
  (define filas (resultado-caida-filas r))
  (define ultima (- (length filas) 1))
  (string-append
   "\n"
   (formatear-encabezado)
   (apply string-append
          (for/list ([f (in-list filas)] [k (in-naturals)])
            (formatear-fila f w beta g
                            (if (and (resultado-caida-aterrizo r) (= k ultima))
                                "   [suelo]"
                                ""))))))

;; Resumen de resultados; el texto de beta depende del modo.
(define (formatear-salida e w beta r h v-meta*)
  (define linea-beta
    (if (simular? (entrada-modo e))
        (string-append "beta usado: " (num beta 6 0) " N*s/m\n")
        (string-append "beta encontrado: " (num beta 6 0) " N*s/m\n"
                       "v_meta: " (num v-meta* 6 0) " m/s ("
                       (num (* v-meta* kmh-por-ms) 3 0) " km/h)\n")))
  (string-append
   "\n=== Resultado ===\n"
   "masas: " (num (entrada-masa-paracaidista e) 2 0) " + "
   (num (entrada-masa-impedimenta e) 2 0) " kg | W = " (num w 4 0)
   " N | H = " (num (entrada-altura e) 2 0) " m\n"
   linea-beta
   "t_suelo: " (num (resultado-caida-t-suelo r) 4 0) " s\n"
   "x_suelo: " (num (resultado-caida-x-suelo r) 6 0) " m\n"
   "v_suelo: " (num (resultado-caida-v-suelo r) 6 0) " m/s ("
   (num (* (resultado-caida-v-suelo r) kmh-por-ms) 3 0) " km/h)\n"
   "pasos RK4: " (number->string (resultado-caida-pasos r))
   " (h = " (num h 2 0) " s)\n"))

;; --- borde impuro: solo imprimen el texto ya construido ---------------------
(define (mostrar-tabla w beta g r)
  (display (formatear-tabla w beta g r)))

(define (mostrar-salida e w beta r h v-meta*)
  (display (formatear-salida e w beta r h v-meta*)))
