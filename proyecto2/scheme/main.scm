;; Proyecto 2 (Scheme estandar R7RS): caida amortiguada. Solo usa las bibliotecas (scheme ...)
;; del estandar R7RS y las propias de caida/. `main` solo orquesta la E/S; la fisica vive en
;; caida/nucleo.sld (puro). La version con extensiones de Racket esta en proyecto2/racket-scheme.
;; Ejecutar desde la raiz del repo (con Gauche; cualquier Scheme R7RS sirve con su opcion -I):
;;   gosh -r7 -I proyecto2/scheme proyecto2/scheme/main.scm              (busca beta; datos 80, 50, 1500)
;;   gosh -r7 -I proyecto2/scheme proyecto2/scheme/main.scm --beta 569.53  (simula con ese beta)
(import (scheme base)
        (scheme write)
        (scheme process-context)
        (caida constantes)
        (caida tipos)
        (caida nucleo)
        (caida validacion)
        (caida entrada)
        (caida presentacion))

;; Escribe una linea en la salida de errores.
(define (escribir-error mensaje)
  (display mensaje (current-error-port))
  (newline (current-error-port)))

;; Imprime segun el resultado y devuelve el codigo de salida (0 o 1).
(define (reportar e sim)
  (let ((r (simulacion-resultado sim)))
    (cond
      ((resultado-caida-aterrizo r)
       (when (eq? (simulacion-ajuste sim) 'aproximado)
         (display aviso-sin-tolerancia)
         (newline))
       (mostrar-tabla (simulacion-w sim) (simulacion-beta sim) gravedad r)
       (mostrar-salida e (simulacion-w sim) (simulacion-beta sim) r h-paso v-meta)
       0)
      (else
       (escribir-error
        (string-append "Sin aterrizaje: no se llego al suelo con velocidad positiva en "
                       (number->string (resultado-caida-pasos r)) " pasos"))
       1))))

;; Imprime el error y devuelve el codigo de salida 1.
(define (fallar mensaje)
  (escribir-error mensaje)
  1)

;; args: lista de argumentos de la linea de comandos (sin el nombre del programa).
(define (main args)
  (display "Proyecto dos: caida amortiguada (Scheme)")
  (newline)
  (let ((modo (parsear-argumentos args)))
    (if (invalido? modo)
        (fallar (invalido-mensaje modo))
        (let ((leida (leer-entrada (valido-valor modo))))
          (if (invalido? leida)
              (fallar (invalido-mensaje leida))
              (let* ((e (valido-valor leida))
                     (resuelta (resolver-caida e)))
                (if (invalido? resuelta)
                    (fallar (invalido-mensaje resuelta))
                    (reportar e (valido-valor resuelta)))))))))

(exit (main (cdr (command-line))))
