;; Tipos de datos del contrato funcional (docs/contrato-funcional.md). Scheme estandar R7RS.
;; Registros de define-record-type sin modificadores: todos son inmutables.
(define-library (caida tipos)
  (export entrada entrada? entrada-masa-paracaidista entrada-masa-impedimenta
          entrada-altura entrada-modo
          simular simular? simular-beta
          fila fila? fila-t fila-v fila-x
          resultado-caida resultado-caida? resultado-caida-aterrizo resultado-caida-t-suelo
          resultado-caida-v-suelo resultado-caida-x-suelo resultado-caida-pasos
          resultado-caida-filas
          beta-encontrada beta-encontrada? beta-encontrada-beta
          beta-aproximada beta-aproximada? beta-aproximada-beta
          sin-bracket sin-bracket?
          simulacion simulacion? simulacion-w simulacion-beta simulacion-ajuste
          simulacion-resultado
          valido valido? valido-valor
          invalido invalido? invalido-mensaje)
  (import (scheme base))
  (begin
    ;; modo: (simular beta) para simular con un beta dado, o el simbolo 'buscar
    ;; para buscar beta con la biseccion
    (define-record-type <entrada>
      (entrada masa-paracaidista masa-impedimenta altura modo)
      entrada?
      (masa-paracaidista entrada-masa-paracaidista)
      (masa-impedimenta entrada-masa-impedimenta)
      (altura entrada-altura)
      (modo entrada-modo))

    (define-record-type <simular>
      (simular beta)
      simular?
      (beta simular-beta))

    (define-record-type <fila>
      (fila t v x)
      fila?
      (t fila-t)
      (v fila-v)
      (x fila-x))

    ;; Resultado de integrar. t-suelo, v-suelo y x-suelo son el ultimo estado calculado.
    ;; aterrizo es #t solo si se llego a x = H con v >= 0; si no, el ultimo estado es el
    ;; punto donde se detuvo la integracion. filas: lista de fila, en orden cronologico.
    (define-record-type <resultado-caida>
      (resultado-caida aterrizo t-suelo v-suelo x-suelo pasos filas)
      resultado-caida?
      (aterrizo resultado-caida-aterrizo)
      (t-suelo resultado-caida-t-suelo)
      (v-suelo resultado-caida-v-suelo)
      (x-suelo resultado-caida-x-suelo)
      (pasos resultado-caida-pasos)
      (filas resultado-caida-filas))

    ;; Resultado de la biseccion (una de tres variantes):
    ;;   beta-encontrada:  |v_suelo(beta) - v_meta| <= tol_v
    ;;   beta-aproximada:  se agotaron las iteraciones; beta es el ultimo punto medio evaluado
    ;;   sin-bracket:      v_suelo(beta_lo) y v_suelo(beta_hi) quedan del mismo lado de la meta
    (define-record-type <beta-encontrada>
      (beta-encontrada beta)
      beta-encontrada?
      (beta beta-encontrada-beta))

    (define-record-type <beta-aproximada>
      (beta-aproximada beta)
      beta-aproximada?
      (beta beta-aproximada-beta))

    (define-record-type <sin-bracket>
      (sin-bracket)
      sin-bracket?)

    ;; ajuste: 'dado (modo simular), 'encontrado o 'aproximado (modo buscar)
    (define-record-type <simulacion>
      (simulacion w beta ajuste resultado)
      simulacion?
      (w simulacion-w)
      (beta simulacion-beta)
      (ajuste simulacion-ajuste)
      (resultado simulacion-resultado))

    ;; resultado de una validacion (equivalente a Either de Haskell)
    (define-record-type <valido>
      (valido valor)
      valido?
      (valor valido-valor))

    (define-record-type <invalido>
      (invalido mensaje)
      invalido?
      (mensaje invalido-mensaje))))
