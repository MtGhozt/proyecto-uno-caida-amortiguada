! Caida amortiguada de un paracaidista - implementacion en Fortran 2018
! IC4700 Lenguajes de Programacion - Proyecto programado 1
!
! Resuelve  (W/g) dv/dt = W - beta*v,  v(0) = 0,  junto con dx/dt = v,
! mediante Runge-Kutta de 4.o orden, hasta que el paracaidista llega al
! suelo (x >= altura). En modo 2 busca por biseccion el valor de beta que
! produce una velocidad de aterrizaje de ~8 km/h.
!
! Diseno: docs/algoritmo.md y docs/nassi-schneiderman/ (un diagrama por
! subprograma; los nombres y parametros coinciden con los diagramas).
! Programacion estructurada: cada subprograma tiene una sola entrada y una
! sola salida (sin return/exit/cycle); comunicacion solo por argumentos.
! Los subprogramas estan en un MODULE (y no en CONTAINS del programa) para
! que no puedan ver las variables del programa principal (sin acoplamiento
! por asociacion con el anfitrion).
! Se usa Fortran 2018 solo por `stop 1, quiet=.true.`: termina con codigo 1
! sin imprimir "STOP 1" (Fortran 2008 no tiene una forma silenciosa).
!
! Compilar:  gfortran -std=f2018 -Wall -O2 -o caida main.f90

module caida_mod
  use, intrinsic :: iso_fortran_env, only: error_unit, int64
  implicit none
  private
  public :: dp, G, H_PASO, V_META, TOL_V, BETA_LO, MAX_PASOS
  public :: entrada_t, resultado_caida_t
  public :: leer_entrada, peso_total, beta_hi, buscar_beta, integrar_caida
  public :: formatear_real, mostrar_tabla, mostrar_salida

  integer, parameter :: dp = selected_real_kind(15, 307)

  ! ---- Constantes congeladas (docs/algoritmo.md) ----
  real(dp), parameter :: G = 9.81_dp               ! gravedad [m/s^2]
  real(dp), parameter :: H_PASO = 0.1_dp           ! paso RK4 [s]
  real(dp), parameter :: V_META = 20.0_dp / 9.0_dp ! 8 km/h en m/s
  real(dp), parameter :: TOL_V = 0.05_dp           ! tolerancia de v_suelo [m/s]
  real(dp), parameter :: BETA_LO = 1.0_dp          ! extremo inferior de la biseccion
  real(dp), parameter :: Z_ESTABLE = 2.0_dp        ! beta_hi = Z_ESTABLE*W/(g*h)
  integer, parameter :: MAX_ITER_BETA = 60         ! iteraciones maximas de biseccion
  integer, parameter :: IMPRIMIR_CADA = 50         ! una fila de tabla cada 50 pasos
  integer, parameter :: MAX_PASOS = 200000         ! pasos maximos por simulacion
  integer, parameter :: MAX_FILAS = MAX_PASOS / IMPRIMIR_CADA + 2
  real(dp), parameter :: KMH_POR_MS = 3.6_dp       ! conversion de m/s a km/h
  real(dp), parameter :: DIVISOR_DEKKER = 134217729.0_dp  ! 2^27 + 1
  integer, parameter :: LARGO_TEXTO = 32           ! caracteres para un numero

  ! ---- Registros ----
  type :: entrada_t
    integer :: modo                   ! 1 = beta dado, 2 = buscar beta
    real(dp) :: masa_paracaidista     ! [kg]
    real(dp) :: masa_impedimenta      ! [kg]
    real(dp) :: altura                ! [m]
    real(dp) :: beta                  ! [N*s/m] (solo modo 1)
  end type entrada_t

  type :: fila_t
    real(dp) :: t, v, x               ! [s], [m/s], [m]
  end type fila_t

  type :: resultado_caida_t
    logical :: aterrizo               ! verdadero si se alcanzo x >= altura
    real(dp) :: t_suelo               ! instante de aterrizaje [s]
    real(dp) :: v_suelo               ! velocidad de aterrizaje [m/s]
    real(dp) :: x_suelo               ! distancia recorrida al aterrizar [m]
    integer :: pasos                  ! pasos RK4 realizados
    integer :: n_filas                ! filas usadas en la tabla
    type(fila_t) :: filas(MAX_FILAS)  ! tabla (t, v, x)
  end type resultado_caida_t

contains

  ! leer_entrada
  ! Funcionalidad: pedir y validar, en este orden, masa del paracaidista, masa
  !   de la impedimenta, altura, modo y (solo en modo 1) beta. Primero van los
  !   tres datos del enunciado. Una lectura no numerica se considera invalida.
  ! Entradas: datos del teclado.
  ! Salidas: e (registro entrada_t); ok = .true. si todos los datos son validos.
  subroutine leer_entrada(e, ok)
    type(entrada_t), intent(out) :: e
    logical, intent(out) :: ok
    character(len=32) :: campo
    integer :: ios

    campo = 'masa del paracaidista'
    e%beta = 0.0_dp
    write(*, '(A)', advance='no') 'Masa paracaidista (kg): '
    read(*, *, iostat=ios) e%masa_paracaidista
    ok = (ios == 0)
    if (ok) ok = (e%masa_paracaidista > 0.0_dp)

    if (ok) then
      campo = 'masa de la impedimenta'
      write(*, '(A)', advance='no') 'Masa impedimenta (kg): '
      read(*, *, iostat=ios) e%masa_impedimenta
      ok = (ios == 0)
      if (ok) ok = (e%masa_impedimenta >= 0.0_dp)
    end if
    if (ok) then
      campo = 'altura'
      write(*, '(A)', advance='no') 'Altura de salto (m): '
      read(*, *, iostat=ios) e%altura
      ok = (ios == 0)
      if (ok) ok = (e%altura > 0.0_dp)
    end if
    if (ok) then
      campo = 'modo'
      write(*, '(A)', advance='no') 'Modo (1=simular con beta, 2=buscar beta): '
      read(*, *, iostat=ios) e%modo
      ok = (ios == 0)
      if (ok) ok = (e%modo == 1 .or. e%modo == 2)
    end if
    if (ok .and. e%modo == 1) then
      campo = 'beta'
      write(*, '(A)', advance='no') 'Beta (N*s/m): '
      read(*, *, iostat=ios) e%beta
      ok = (ios == 0)
      if (ok) ok = (e%beta > 0.0_dp)
    end if
    if (.not. ok) then
      write(error_unit, '(2A)') 'Valor invalido: ', trim(campo)
    end if
  end subroutine leer_entrada

  ! peso_total
  ! Funcionalidad: peso combinado W = (masa_paracaidista + masa_impedimenta) * g.
  ! Entradas: masa_paracaidista [kg], masa_impedimenta [kg], g [m/s^2].
  ! Salida: W [N].
  real(dp) function peso_total(masa_paracaidista, masa_impedimenta, g)
    real(dp), intent(in) :: masa_paracaidista, masa_impedimenta, g
    peso_total = (masa_paracaidista + masa_impedimenta) * g
  end function peso_total

  ! f_velocidad
  ! Funcionalidad: lado derecho de la EDO, dv/dt = g - (beta*g/W)*v.
  !   La EDO es autonoma (no depende de t).
  ! Entradas: v [m/s], g [m/s^2], beta [N*s/m], W [N].
  ! Salida: dv/dt [m/s^2].
  real(dp) function f_velocidad(v, g, beta, W)
    real(dp), intent(in) :: v, g, beta, W
    f_velocidad = g - (beta * g / W) * v
  end function f_velocidad

  ! paso_rk4
  ! Funcionalidad: un paso de Runge-Kutta 4 del sistema acoplado
  !   v' = f_velocidad(v), x' = v.
  ! Entradas: h [s], v [m/s], x [m], g, beta, W (parametros de f_velocidad).
  ! Salidas: v_sig, x_sig (estado despues del paso h).
  subroutine paso_rk4(h, v, x, g, beta, W, v_sig, x_sig)
    real(dp), intent(in) :: h, v, x, g, beta, W
    real(dp), intent(out) :: v_sig, x_sig
    real(dp) :: k1v, k1x, k2v, k2x, k3v, k3x, k4v, k4x

    k1v = h * f_velocidad(v, g, beta, W)
    k1x = h * v
    k2v = h * f_velocidad(v + k1v / 2.0_dp, g, beta, W)
    k2x = h * (v + k1v / 2.0_dp)
    k3v = h * f_velocidad(v + k2v / 2.0_dp, g, beta, W)
    k3x = h * (v + k2v / 2.0_dp)
    k4v = h * f_velocidad(v + k3v, g, beta, W)
    k4x = h * (v + k3v)

    v_sig = v + (k1v + 2.0_dp * k2v + 2.0_dp * k3v + k4v) / 6.0_dp
    x_sig = x + (k1x + 2.0_dp * k2x + 2.0_dp * k3x + k4x) / 6.0_dp
  end subroutine paso_rk4

  ! registrar_fila
  ! Funcionalidad: agregar la fila (t, v, x) a la tabla de r, si hay capacidad.
  ! Entradas: r, t [s], v [m/s], x [m].
  ! Salidas: r%filas y r%n_filas actualizados.
  subroutine registrar_fila(r, t, v, x)
    type(resultado_caida_t), intent(inout) :: r
    real(dp), intent(in) :: t, v, x

    if (r%n_filas < MAX_FILAS) then
      r%n_filas = r%n_filas + 1
      r%filas(r%n_filas)%t = t
      r%filas(r%n_filas)%v = v
      r%filas(r%n_filas)%x = x
    end if
  end subroutine registrar_fila

  ! integrar_caida
  ! Funcionalidad: integrar la caida con paso_rk4 desde el reposo hasta que
  !   x >= altura; el ultimo paso se recorta a h*frac para estimar el instante
  !   y la velocidad de aterrizaje. Guarda la tabla (fila inicial, cada
  !   IMPRIMIR_CADA pasos y la de aterrizaje).
  !   Invariante del ciclo: x < altura, por lo que x_sig - x > 0 y frac en (0, 1].
  ! Entradas: W [N], beta [N*s/m], altura [m], g [m/s^2], h [s].
  ! Salidas: r (aterrizo, t_suelo, v_suelo, x_suelo, pasos, tabla).
  subroutine integrar_caida(W, beta, altura, g, h, r)
    real(dp), intent(in) :: W, beta, altura, g, h
    type(resultado_caida_t), intent(out) :: r
    real(dp) :: t, v, x, v_sig, x_sig, frac
    integer :: i
    logical :: aterrizo

    t = 0.0_dp
    v = 0.0_dp
    x = 0.0_dp
    i = 0
    aterrizo = .false.
    r%n_filas = 0
    call registrar_fila(r, t, v, x)

    do while (.not. aterrizo .and. i < MAX_PASOS)
      call paso_rk4(h, v, x, g, beta, W, v_sig, x_sig)
      if (x_sig >= altura) then
        frac = (altura - x) / (x_sig - x)
        call paso_rk4(h * frac, v, x, g, beta, W, v_sig, x_sig)
        t = t + h * frac
        aterrizo = .true.
      else
        t = t + h
      end if
      v = v_sig
      x = x_sig
      i = i + 1
      if (aterrizo .or. mod(i, IMPRIMIR_CADA) == 0) then
        call registrar_fila(r, t, v, x)
      end if
    end do

    r%aterrizo = aterrizo
    r%t_suelo = t
    r%v_suelo = v
    r%x_suelo = x
    r%pasos = i
  end subroutine integrar_caida

  ! beta_hi
  ! Funcionalidad: mayor beta admitido, Z_ESTABLE*W/(g*h). Con el, |h*lambda| =
  !   Z_ESTABLE = 2 < 2.785 (zona estable de RK4). Es el extremo superior de la
  !   biseccion y el limite del beta que da el usuario en modo 1.
  ! Entradas: W [N], g [m/s^2], h [s].
  ! Salida: beta_hi [N*s/m].
  real(dp) function beta_hi(W, g, h)
    real(dp), intent(in) :: W, g, h
    beta_hi = Z_ESTABLE * W / (g * h)
  end function beta_hi

  ! buscar_beta
  ! Funcionalidad: hallar beta por biseccion tal que
  !   |v_suelo(beta) - v_meta| <= tol_v. Mas beta => menor v_suelo.
  !   Solo biseca si [BETA_LO, beta_hi] encierra la meta (hay bracket); si no,
  !   no hay solucion y beta no tiene significado.
  ! Entradas: W [N], altura [m], g [m/s^2], h [s], v_meta [m/s], tol_v [m/s].
  ! Salidas: beta (ultimo punto medio evaluado) [N*s/m];
  !          hay_bracket = .true. si el intervalo encierra la meta;
  !          encontrado = .true. si se cumplio la tolerancia.
  subroutine buscar_beta(W, altura, g, h, v_meta, tol_v, beta, hay_bracket, encontrado)
    real(dp), intent(in) :: W, altura, g, h, v_meta, tol_v
    real(dp), intent(out) :: beta
    logical, intent(out) :: hay_bracket, encontrado
    type(resultado_caida_t) :: r
    real(dp) :: lo, hi, v_lo, v_hi
    integer :: iter

    lo = BETA_LO
    hi = beta_hi(W, g, h)
    call integrar_caida(W, lo, altura, g, h, r)
    v_lo = r%v_suelo
    call integrar_caida(W, hi, altura, g, h, r)
    v_hi = r%v_suelo
    hay_bracket = ((v_lo - v_meta) * (v_hi - v_meta) <= 0.0_dp)
    encontrado = .false.
    beta = 0.0_dp
    iter = 0

    if (hay_bracket) then
      do while (.not. encontrado .and. iter < MAX_ITER_BETA)
        beta = (lo + hi) / 2.0_dp
        call integrar_caida(W, beta, altura, g, h, r)
        if (abs(r%v_suelo - v_meta) <= tol_v) then
          encontrado = .true.
        else if (r%v_suelo > v_meta) then
          lo = beta
        else
          hi = beta
        end if
        iter = iter + 1
      end do
    end if
  end subroutine buscar_beta

  ! v_analitica
  ! Funcionalidad: velocidad analitica v(t) = (W/beta)*(1 - exp(-beta*g*t/W)).
  ! Entradas: t [s], W [N], beta [N*s/m], g [m/s^2].
  ! Salida: v(t) [m/s].
  real(dp) function v_analitica(t, W, beta, g)
    real(dp), intent(in) :: t, W, beta, g
    v_analitica = (W / beta) * (1.0_dp - exp(-beta * g * t / W))
  end function v_analitica

  ! x_analitica
  ! Funcionalidad: distancia analitica
  !   x(t) = (W/beta)*(t + (W/(beta*g))*exp(-beta*g*t/W) - W/(beta*g)),
  !   que cumple dx/dt = v(t) y x(0) = 0.
  ! Entradas: t [s], W [N], beta [N*s/m], g [m/s^2].
  ! Salida: x(t) [m].
  real(dp) function x_analitica(t, W, beta, g)
    real(dp), intent(in) :: t, W, beta, g
    real(dp) :: tau                   ! constante de tiempo [s]
    tau = W / (beta * g)
    x_analitica = (W / beta) * ((t + tau * exp(-beta * g * t / W)) - tau)
  end function x_analitica

  ! formatear_real
  ! Funcionalidad: escribir x con `decimales` decimales (0 a 6), redondeando el
  !   valor binario exacto de x al mas cercano; en un empate exacto gana el
  !   ultimo digito par. Es la politica de redondeo comun de las tres versiones
  !   y siempre escribe el cero antes del punto. La parte fraccionaria escalada
  !   se calcula sin error con el producto exacto de Dekker (p + e); los
  !   parentesis fijan el orden de las operaciones.
  !   Limite: |x| < 9.2e18 (la parte entera se guarda en un entero de 64 bits).
  ! Entradas: x, decimales.
  ! Salida: el texto.
  function formatear_real(x, decimales) result(texto)
    real(dp), intent(in) :: x
    integer, intent(in) :: decimales
    character(len=:), allocatable :: texto
    real(dp) :: a, parte_entera, fraccion, escala, p, e, resto, c, fh, fl, eh, el
    integer(int64) :: entero, n, unidad, ultimo
    integer :: k
    character(len=LARGO_TEXTO) :: digitos, formato

    a = abs(x)
    parte_entera = aint(a)
    fraccion = a - parte_entera                  ! exacta
    entero = int(parte_entera, int64)
    escala = 1.0_dp
    do k = 1, decimales
      escala = escala * 10.0_dp
    end do
    p = fraccion * escala                        ! fraccion*escala = p + e
    c = DIVISOR_DEKKER * fraccion
    fh = c - (c - fraccion)
    fl = fraccion - fh
    c = DIVISOR_DEKKER * escala
    eh = c - (c - escala)
    el = escala - eh
    e = (((fh * eh - p) + fh * el) + fl * eh) + fl * el
    n = int(aint(p), int64)
    resto = p - aint(p)
    if (decimales > 0) then
      ultimo = n                                 ! ultimo digito conservado
    else
      ultimo = entero
    end if
    if (resto > 0.5_dp .or. (resto == 0.5_dp .and. &
        (e > 0.0_dp .or. (e == 0.0_dp .and. mod(ultimo, 2_int64) == 1_int64)))) then
      n = n + 1_int64
    end if
    unidad = int(escala, int64)
    if (n == unidad) then
      entero = entero + 1_int64
      n = 0_int64
    end if
    write(digitos, '(I0)') entero
    texto = trim(digitos)
    if (x < 0.0_dp) then
      texto = '-' // texto
    end if
    if (decimales > 0) then
      write(formato, '(A,I0,A,I0,A)') '(I', decimales, '.', decimales, ')'
      write(digitos, formato) n
      texto = texto // '.' // trim(digitos)
    end if
  end function formatear_real

  ! mostrar_tabla
  ! Funcionalidad: imprimir la tabla numerica (t, v, x) junto a la solucion
  !   analitica, marcando la fila de aterrizaje.
  ! Entradas: r (tabla), W [N], beta [N*s/m], g [m/s^2].
  ! Salidas: ninguna (pantalla).
  subroutine mostrar_tabla(r, W, beta, g)
    type(resultado_caida_t), intent(in) :: r
    real(dp), intent(in) :: W, beta, g
    integer :: k

    write(*, '(A)') ''
    write(*, '(A10,1X,A12,1X,A12,1X,A12,1X,A12)') 't(s)', 'v(m/s)', 'x(m)', 'v_anal', 'x_anal'
    do k = 1, r%n_filas
      ! Aw escribe el texto alineado a la derecha en w columnas
      write(*, '(A10,1X,A12,1X,A12,1X,A12,1X,A12)', advance='no') &
        formatear_real(r%filas(k)%t, 2), formatear_real(r%filas(k)%v, 6), &
        formatear_real(r%filas(k)%x, 6), &
        formatear_real(v_analitica(r%filas(k)%t, W, beta, g), 6), &
        formatear_real(x_analitica(r%filas(k)%t, W, beta, g), 6)
      if (r%aterrizo .and. k == r%n_filas) then
        write(*, '(A)', advance='no') '   [suelo]'
      end if
      write(*, '(A)') ''
    end do
  end subroutine mostrar_tabla

  ! mostrar_salida
  ! Funcionalidad: imprimir el resumen de resultados; el texto de beta
  !   depende de e%modo.
  ! Entradas: e, W [N], beta [N*s/m], r, h [s], v_meta [m/s].
  ! Salidas: ninguna (pantalla).
  subroutine mostrar_salida(e, W, beta, r, h, v_meta)
    type(entrada_t), intent(in) :: e
    real(dp), intent(in) :: W, beta, h, v_meta
    type(resultado_caida_t), intent(in) :: r

    write(*, '(A)') ''
    write(*, '(A)') '=== Resultado ==='
    write(*, '(A)') 'masas: ' // formatear_real(e%masa_paracaidista, 2) // ' + ' // &
      formatear_real(e%masa_impedimenta, 2) // ' kg | W = ' // formatear_real(W, 4) // &
      ' N | H = ' // formatear_real(e%altura, 2) // ' m'
    if (e%modo == 2) then
      write(*, '(A)') 'beta encontrado: ' // formatear_real(beta, 6) // ' N*s/m'
      write(*, '(A)') 'v_meta: ' // formatear_real(v_meta, 6) // ' m/s (' // &
        formatear_real(v_meta * KMH_POR_MS, 3) // ' km/h)'
    else
      write(*, '(A)') 'beta usado: ' // formatear_real(beta, 6) // ' N*s/m'
    end if
    write(*, '(A)') 't_suelo: ' // formatear_real(r%t_suelo, 4) // ' s'
    write(*, '(A)') 'x_suelo: ' // formatear_real(r%x_suelo, 6) // ' m'
    write(*, '(A)') 'v_suelo: ' // formatear_real(r%v_suelo, 6) // ' m/s (' // &
      formatear_real(r%v_suelo * KMH_POR_MS, 3) // ' km/h)'
    write(*, '(A,I0,A)') 'pasos RK4: ', r%pasos, ' (h = ' // formatear_real(h, 2) // ' s)'
  end subroutine mostrar_salida

end module caida_mod


! Programa principal
! Funcionalidad: dirigir el flujo del programa segun el modo elegido.
!   Modo 1 rechaza un beta mayor que beta_hi (RK4 diverge y daria un
!   aterrizaje falso); modo 2 sin bracket informa que no hay solucion.
! Entradas: ninguna (los datos los lee leer_entrada).
! Salida: codigo de salida (0 exito, 1 error).
program caida_amortiguada
  use, intrinsic :: iso_fortran_env, only: error_unit
  use caida_mod
  implicit none

  type(entrada_t) :: e
  type(resultado_caida_t) :: r
  real(dp) :: W, beta, hi
  logical :: ok, valido, hay_bracket, encontrado
  integer :: codigo

  write(*, '(A)') 'Proyecto uno: caida amortiguada (Fortran)'
  codigo = 1
  beta = 0.0_dp
  call leer_entrada(e, ok)
  if (ok) then
    W = peso_total(e%masa_paracaidista, e%masa_impedimenta, G)
    hi = beta_hi(W, G, H_PASO)
    if (e%modo == 1) then
      beta = e%beta
      valido = (beta <= hi)
      if (.not. valido) then
        write(error_unit, '(A)') 'Valor invalido: beta debe ser <= beta_hi = ' // &
          formatear_real(hi, 2) // ' N*s/m (limite de estabilidad de RK4)'
      end if
    else
      call buscar_beta(W, e%altura, G, H_PASO, V_META, TOL_V, beta, hay_bracket, encontrado)
      valido = hay_bracket
      if (.not. hay_bracket) then
        write(error_unit, '(A)') 'Sin solucion: ningun beta en [' // formatear_real(BETA_LO, 2) // &
          ', ' // formatear_real(hi, 2) // '] alcanza la velocidad meta'
      else if (.not. encontrado) then
        write(*, '(A)') 'Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion'
      end if
    end if
    if (valido) then
      call integrar_caida(W, beta, e%altura, G, H_PASO, r)
      if (r%aterrizo) then
        call mostrar_tabla(r, W, beta, G)
        call mostrar_salida(e, W, beta, r, H_PASO, V_META)
        codigo = 0
      else
        write(error_unit, '(A,I0,A)') 'Sin aterrizaje: no se alcanzo el suelo en ', MAX_PASOS, ' pasos'
      end if
    end if
  end if
  if (codigo /= 0) stop 1, quiet=.true.
end program caida_amortiguada
