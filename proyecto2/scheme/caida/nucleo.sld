;; Nucleo puro: fisica, RK4, integracion y biseccion. Sin E/S ni mutacion. Scheme estandar R7RS.
;; Cada funcion corresponde a un diagrama Nassi-Shneiderman de docs/diagramas (mismo nombre).
(define-library (caida nucleo)
  (export peso-total f-velocidad paso-rk4 integrar-caida beta-hi buscar-beta
          v-analitica x-analitica resolver-caida)
  (import (scheme base)
          (scheme inexact)
          (caida constantes)
          (caida tipos)
          (caida formato))
  (begin
    ;; W = (mp + mi) * g  [N]
    (define (peso-total masa-paracaidista masa-impedimenta g)
      (* (+ masa-paracaidista masa-impedimenta) g))

    ;; dv/dt = g - (beta*g/W) * v  (EDO autonoma: no depende de t)
    (define (f-velocidad v g beta w)
      (- g (* (/ (* beta g) w) v)))

    ;; Un paso RK4 acoplado de v' = f(v), x' = v. Devuelve (values v-sig x-sig).
    (define (paso-rk4 h v x g beta w)
      (define (f u) (f-velocidad u g beta w))
      (let* ((k1v (* h (f v)))
             (k1x (* h v))
             (k2v (* h (f (+ v (/ k1v 2.0)))))
             (k2x (* h (+ v (/ k1v 2.0))))
             (k3v (* h (f (+ v (/ k2v 2.0)))))
             (k3x (* h (+ v (/ k2v 2.0))))
             (k4v (* h (f (+ v k3v))))
             (k4x (* h (+ v k3v))))
        (values (+ v (/ (+ k1v (* 2.0 k2v) (* 2.0 k3v) k4v) 6.0))
                (+ x (/ (+ k1x (* 2.0 k2x) (* 2.0 k3x) k4x) 6.0)))))

    ;; Integra hasta x >= altura; el ultimo paso se recorta a h*frac.
    ;; La tabla se construye siempre: fila inicial, cada imprimir-cada pasos y el aterrizaje.
    ;; Solo es aterrizaje si el estado final tiene v >= 0: con un beta fuera de la zona
    ;; estable de RK4 la velocidad diverge y el recorte daria un "suelo" falso.
    (define (integrar-caida w beta altura g h)
      (let avanzar ((t 0.0) (v 0.0) (x 0.0) (i 0) (acum (list (fila 0.0 0.0 0.0))))
        (if (>= i max-pasos)
            (resultado-caida #f t v x i (reverse acum))
            (let-values (((v-pleno x-pleno) (paso-rk4 h v x g beta w)))
              (if (>= x-pleno altura)
                  (let* ((frac (/ (- altura x) (- x-pleno x)))
                         (paso (* h frac)))
                    (let-values (((v-fin x-fin) (paso-rk4 paso v x g beta w)))
                      (let ((t-fin (+ t paso)) (i-fin (+ i 1)))
                        (resultado-caida (>= v-fin 0.0) t-fin v-fin x-fin i-fin
                                         (reverse (cons (fila t-fin v-fin x-fin) acum))))))
                  (let* ((t-sig (+ t h))
                         (i-sig (+ i 1))
                         (acum-sig (if (zero? (remainder i-sig imprimir-cada))
                                       (cons (fila t-sig v-pleno x-pleno) acum)
                                       acum)))
                    (avanzar t-sig v-pleno x-pleno i-sig acum-sig)))))))

    ;; Extremo superior estable de la biseccion: |h*lambda| = z-estable < 2.785
    (define (beta-hi w g h)
      (/ (* z-estable w) (* g h)))

    ;; Biseccion pura de beta tal que |v_suelo(beta) - v_meta| <= tol_v.
    ;; Mas beta => menor v_suelo. Devuelve beta-encontrada, beta-aproximada o sin-bracket.
    (define (buscar-beta w altura g h v-meta* tol-v*)
      (define (v-suelo beta)
        (resultado-caida-v-suelo (integrar-caida w beta altura g h)))
      (define hi0 (beta-hi w g h))
      (define hay-bracket?
        (<= (* (- (v-suelo beta-lo) v-meta*) (- (v-suelo hi0) v-meta*)) 0.0))
      (if hay-bracket?
          (let biseccion ((lo beta-lo) (hi hi0) (iter 0))
            (let* ((beta (/ (+ lo hi) 2.0))
                   (v (v-suelo beta)))
              (cond
                ((<= (abs (- v v-meta*)) tol-v*) (beta-encontrada beta))
                ((>= (+ iter 1) max-iter-beta) (beta-aproximada beta))
                ((> v v-meta*) (biseccion beta hi (+ iter 1)))
                (else (biseccion lo beta (+ iter 1))))))
          (sin-bracket)))

    ;; v(t) = (W/beta) (1 - exp(-beta g t / W))
    (define (v-analitica t w beta g)
      (* (/ w beta) (- 1.0 (exp (/ (* (- beta) g t) w)))))

    ;; x(t) = (W/beta) (t + (W/(beta g)) exp(-beta g t / W) - W/(beta g))
    ;; Forma del enunciado oficial (el factor W/beta multiplica todo el parentesis).
    (define (x-analitica t w beta g)
      (let ((tau (/ w (* beta g))))
        (* (/ w beta)
           (- (+ t (* tau (exp (/ (* (- beta) g t) w)))) tau))))

    (define (dos-decimales x)
      (formatear-real x 2))

    (define (mensaje-beta-inestable hi)
      (string-append "Valor invalido: beta debe ser <= beta_hi = " (dos-decimales hi)
                     " N*s/m (limite de estabilidad de RK4)"))

    (define (mensaje-sin-bracket hi)
      (string-append "Sin solucion: ningun beta en [" (dos-decimales beta-lo) ", "
                     (dos-decimales hi) "] alcanza la velocidad meta"))

    ;; Compone W, beta (dado o buscado) y la integracion final para la tabla.
    ;; -> (valido simulacion) o (invalido mensaje): un beta dado por encima de beta_hi
    ;; o una busqueda sin bracket no tienen resultado valido.
    (define (resolver-caida e)
      (define w (peso-total (entrada-masa-paracaidista e)
                            (entrada-masa-impedimenta e)
                            gravedad))
      (define altura (entrada-altura e))
      (define hi (beta-hi w gravedad h-paso))
      (define modo (entrada-modo e))
      (define (con-beta beta ajuste)
        (valido (simulacion w beta ajuste (integrar-caida w beta altura gravedad h-paso))))
      (if (simular? modo)
          (if (> (simular-beta modo) hi)
              (invalido (mensaje-beta-inestable hi))
              (con-beta (simular-beta modo) 'dado))
          (let ((busqueda (buscar-beta w altura gravedad h-paso v-meta tol-v)))
            (cond
              ((beta-encontrada? busqueda)
               (con-beta (beta-encontrada-beta busqueda) 'encontrado))
              ((beta-aproximada? busqueda)
               (con-beta (beta-aproximada-beta busqueda) 'aproximado))
              (else (invalido (mensaje-sin-bracket hi)))))))))
