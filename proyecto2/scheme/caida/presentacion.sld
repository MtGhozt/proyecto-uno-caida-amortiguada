;; Presentacion: el texto se construye con funciones puras (formatear-*) y solo mostrar-*
;; imprime. Formato identico a proyecto1/c/main.c y a las versiones Haskell y Racket Scheme.
;; Scheme estandar R7RS.
(define-library (caida presentacion)
  (export formatear-tabla formatear-salida aviso-sin-tolerancia
          mostrar-tabla mostrar-salida)
  (import (scheme base)
          (scheme write)
          (caida constantes)
          (caida tipos)
          (caida nucleo)
          (caida formato))
  (begin
    (define aviso-sin-tolerancia
      "Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion")

    (define marca-suelo "   [suelo]")

    ;; texto alineado a la derecha en `ancho` columnas (no se recorta si es mas largo)
    (define (texto s ancho)
      (let ((faltan (- ancho (string-length s))))
        (if (> faltan 0)
            (string-append (make-string faltan #\space) s)
            s)))

    ;; numero con `decimales` decimales, alineado a la derecha en `ancho` columnas.
    ;; El relleno va DESPUES de formatear, asi el signo menos queda pegado a los digitos.
    (define (num x decimales ancho)
      (texto (formatear-real x decimales) ancho))

    ;; une las partes con el separador entre cada par
    (define (unir partes separador)
      (if (null? partes)
          ""
          (let juntar ((acum (car partes)) (resto (cdr partes)))
            (if (null? resto)
                acum
                (juntar (string-append acum separador (car resto)) (cdr resto))))))

    (define (formatear-encabezado)
      (string-append
       (unir (list (texto "t(s)" 10) (texto "v(m/s)" 12) (texto "x(m)" 12)
                   (texto "v_anal" 12) (texto "x_anal" 12))
             " ")
       "\n"))

    (define (formatear-fila f w beta g marca)
      (let ((t (fila-t f)))
        (string-append
         (unir (list (num t 2 10)
                     (num (fila-v f) 6 12)
                     (num (fila-x f) 6 12)
                     (num (v-analitica t w beta g) 6 12)
                     (num (x-analitica t w beta g) 6 12))
               " ")
         marca
         "\n")))

    ;; filas en orden; si hubo aterrizaje, la ultima lleva la marca [suelo]
    (define (formatear-filas filas w beta g aterrizo)
      (if (null? filas)
          ""
          (string-append
           (formatear-fila (car filas) w beta g
                           (if (and aterrizo (null? (cdr filas))) marca-suelo ""))
           (formatear-filas (cdr filas) w beta g aterrizo))))

    ;; Tabla numerica junto a la solucion analitica; marca [suelo] en la ultima fila.
    (define (formatear-tabla w beta g r)
      (string-append
       "\n"
       (formatear-encabezado)
       (formatear-filas (resultado-caida-filas r) w beta g (resultado-caida-aterrizo r))))

    ;; Resumen de resultados; el texto de beta depende del modo.
    (define (formatear-salida e w beta r h v-meta*)
      (let ((linea-beta
             (if (simular? (entrada-modo e))
                 (string-append "beta usado: " (num beta 6 0) " N*s/m\n")
                 (string-append "beta encontrado: " (num beta 6 0) " N*s/m\n"
                                "v_meta: " (num v-meta* 6 0) " m/s ("
                                (num (* v-meta* kmh-por-ms) 3 0) " km/h)\n"))))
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
         " (h = " (num h 2 0) " s)\n")))

    ;; --- borde impuro: solo imprimen el texto ya construido -------------------
    (define (mostrar-tabla w beta g r)
      (display (formatear-tabla w beta g r)))

    (define (mostrar-salida e w beta r h v-meta*)
      (display (formatear-salida e w beta r h v-meta*)))))
