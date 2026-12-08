;; Validacion pura de la entrada. Cada funcion recibe texto y devuelve
;; (valido valor) o (invalido mensaje); nunca lanza excepciones ni hace E/S. Scheme estandar R7RS.
(define-library (caida validacion)
  (export recortar numero-decimal? parsear-numero validar-masa-paracaidista
          validar-masa-impedimenta validar-altura validar-beta
          parsear-argumentos)
  (import (scheme base)
          (scheme char)
          (caida tipos))
  (begin
    (define (mensaje-invalido campo)
      (string-append "Valor invalido: " campo))

    ;; Quita los blancos del inicio de una lista de caracteres.
    (define (sin-blancos-iniciales cs)
      (if (and (pair? cs) (char-whitespace? (car cs)))
          (sin-blancos-iniciales (cdr cs))
          cs))

    ;; Texto sin blancos al inicio ni al final (incluye el \r de un fin de linea CRLF).
    (define (recortar texto)
      (list->string
       (reverse (sin-blancos-iniciales (reverse (sin-blancos-iniciales (string->list texto)))))))

    ;; Reconocedor del formato aceptado, sin expresiones regulares (R7RS no las tiene):
    ;;   -?[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?
    ;; Cada parte recibe la lista de caracteres pendiente y devuelve lo que sobra, o #f.
    (define (digito? c)
      (and (char<=? #\0 c) (char<=? c #\9)))

    (define (uno-o-mas-digitos cs)
      (if (and (pair? cs) (digito? (car cs)))
          (let saltar ((resto (cdr cs)))
            (if (and (pair? resto) (digito? (car resto)))
                (saltar (cdr resto))
                resto))
          #f))

    (define (signo-menos-opcional cs)
      (if (and (pair? cs) (char=? (car cs) #\-)) (cdr cs) cs))

    (define (signo-opcional cs)
      (if (and (pair? cs) (memv (car cs) '(#\+ #\-))) (cdr cs) cs))

    (define (fraccion-opcional cs)
      (if (and (pair? cs) (char=? (car cs) #\.))
          (uno-o-mas-digitos (cdr cs))
          cs))

    (define (exponente-opcional cs)
      (if (and (pair? cs) (memv (car cs) '(#\e #\E)))
          (uno-o-mas-digitos (signo-opcional (cdr cs)))
          cs))

    (define (numero-decimal? texto)
      (let* ((r1 (uno-o-mas-digitos (signo-menos-opcional (string->list texto))))
             (r2 (and r1 (fraccion-opcional r1)))
             (r3 (and r2 (exponente-opcional r2))))
        (and r3 (null? r3))))

    ;; texto -> real finito, o error
    (define (parsear-numero texto)
      (let* ((limpio (recortar texto))
             (n (and (numero-decimal? limpio) (string->number limpio))))
        (if (and n (rational? n))
            (valido (inexact n))
            (invalido (mensaje-invalido "numero")))))

    ;; Aplica el parseo y un predicado; el mensaje nombra el campo que fallo.
    (define (validar-campo campo cumple? texto)
      (let ((r (parsear-numero texto)))
        (if (and (valido? r) (cumple? (valido-valor r)))
            r
            (invalido (mensaje-invalido campo)))))

    (define (validar-masa-paracaidista texto)
      (validar-campo "masa del paracaidista" positive? texto))

    (define (validar-masa-impedimenta texto)
      (validar-campo "masa de la impedimenta" (lambda (n) (>= n 0.0)) texto))

    (define (validar-altura texto)
      (validar-campo "altura" positive? texto))

    (define (validar-beta texto)
      (validar-campo "beta" positive? texto))

    ;; Argumentos de la linea de comandos -> (valido modo) o (invalido mensaje).
    ;; Sin argumentos se busca beta ('buscar); con "--beta X" se simula con ese beta.
    (define mensaje-argumentos
      "Argumentos invalidos: use sin argumentos o --beta <valor>")

    (define (parsear-argumentos args)
      (cond
        ((null? args) (valido 'buscar))
        ((and (equal? (car args) "--beta") (= (length args) 2))
         (let ((beta (validar-beta (cadr args))))
           (if (valido? beta)
               (valido (simular (valido-valor beta)))
               beta)))
        (else (invalido mensaje-argumentos))))))
