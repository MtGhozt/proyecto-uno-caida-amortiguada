;; Borde impuro de entrada: pide y valida los tres datos, una linea por dato.
;; Cada campo se valida con una funcion pura de validacion.sld. Scheme estandar R7RS.
(define-library (caida entrada)
  (export leer-entrada)
  (import (scheme base)
          (scheme write)
          (caida tipos)
          (caida validacion))
  (begin
    ;; Cada dato: el texto con que se pide y la funcion pura que lo valida.
    (define campos
      (list (cons "Masa paracaidista (kg): " validar-masa-paracaidista)
            (cons "Masa impedimenta (kg): " validar-masa-impedimenta)
            (cons "Altura de salto (m): " validar-altura)))

    ;; Muestra el prompt y lee una linea (EOF cuenta como texto vacio).
    ;; -> (valido valor) o (invalido mensaje)
    (define (pedir campo)
      (display (car campo))
      (flush-output-port)
      (let ((linea (read-line)))
        ((cdr campo) (if (eof-object? linea) "" linea))))

    ;; Pide los campos en orden y se detiene en el primer error.
    ;; -> (valido lista-de-valores) o (invalido mensaje)
    (define (pedir-todos campos)
      (let siguiente ((pendientes campos) (leidos '()))
        (if (null? pendientes)
            (valido (reverse leidos))
            (let ((resultado (pedir (car pendientes))))
              (if (valido? resultado)
                  (siguiente (cdr pendientes) (cons (valido-valor resultado) leidos))
                  resultado)))))

    ;; modo: 'buscar o (simular beta), ya validado por parsear-argumentos.
    ;; -> (valido entrada) o (invalido mensaje)
    (define (leer-entrada modo)
      (let ((datos (pedir-todos campos)))
        (if (valido? datos)
            (valido (apply entrada (append (valido-valor datos) (list modo))))
            datos)))))
