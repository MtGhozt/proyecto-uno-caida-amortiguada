/*
 * Caida amortiguada de un paracaidista - implementacion en C
 * IC4700 Lenguajes de Programacion - Proyecto programado 1
 *
 * Resuelve  (W/g) dv/dt = W - beta*v,  v(0) = 0,  junto con dx/dt = v,
 * mediante Runge-Kutta de 4.o orden, hasta que el paracaidista llega al
 * suelo (x >= altura). En modo 2 busca por biseccion el valor de beta que
 * produce una velocidad de aterrizaje de ~8 km/h.
 *
 * Diseno: docs/algoritmo.md y docs/nassi-schneiderman/ (un diagrama por
 * funcion; los nombres y parametros coinciden con los diagramas).
 * Programacion estructurada: cada funcion tiene una sola entrada y una sola
 * salida; los modulos se comunican solo por parametros (sin globales
 * modificables).
 *
 * Compilar:  gcc -std=c11 -Wall -Wextra -O2 -o caida main.c -lm
 */

#include <math.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

/* ---- Constantes congeladas (docs/algoritmo.md) ---- */
#define G             9.81          /* gravedad [m/s^2] */
#define H_PASO        0.1           /* paso RK4 [s] */
#define V_META        (20.0 / 9.0)  /* 8 km/h en m/s */
#define TOL_V         0.05          /* tolerancia de v_suelo [m/s] */
#define BETA_LO       1.0           /* extremo inferior de la biseccion [N*s/m] */
#define Z_ESTABLE     2.0           /* beta_hi = Z_ESTABLE*W/(g*h): RK4 estable */
#define MAX_ITER_BETA 60            /* iteraciones maximas de biseccion */
#define IMPRIMIR_CADA 50            /* una fila de tabla cada 50 pasos */
#define MAX_PASOS     200000        /* pasos maximos por simulacion */
#define MAX_FILAS     (MAX_PASOS / IMPRIMIR_CADA + 2)
#define KMH_POR_MS    3.6           /* conversion de m/s a km/h */
#define DIVISOR_DEKKER 134217729.0  /* 2^27 + 1: parte un double en dos mitades exactas */
#define LARGO_TEXTO   32            /* caracteres para un numero formateado */

/* ---- Registros ---- */
typedef struct {
    int    modo;               /* 1 = beta dado, 2 = buscar beta */
    double masa_paracaidista;  /* [kg] */
    double masa_impedimenta;   /* [kg] */
    double altura;             /* [m] */
    double beta;               /* [N*s/m] (solo modo 1) */
} Entrada;

typedef struct {
    double t, v, x;            /* [s], [m/s], [m] */
} Fila;

typedef struct {
    bool   aterrizo;           /* verdadero si se alcanzo x >= altura */
    double t_suelo;            /* instante de aterrizaje [s] */
    double v_suelo;            /* velocidad de aterrizaje [m/s] */
    double x_suelo;            /* distancia recorrida al aterrizar [m] */
    int    pasos;              /* pasos RK4 realizados */
    int    n_filas;            /* filas usadas en la tabla */
    Fila   filas[MAX_FILAS];   /* tabla (t, v, x) */
} ResultadoCaida;

/*
 * leer_entrada
 * Funcionalidad: pedir y validar, en este orden, masa del paracaidista, masa
 *   de la impedimenta, altura, modo y (solo en modo 1) beta. Primero van los
 *   tres datos del enunciado. Una lectura no numerica se considera invalida.
 * Entradas: datos del teclado.
 * Salidas: *e (registro Entrada); *ok = verdadero si todos los datos son validos.
 */
static void leer_entrada(Entrada *e, bool *ok)
{
    const char *campo = "masa del paracaidista";

    e->beta = 0.0;
    printf("Masa paracaidista (kg): ");
    *ok = (scanf("%lf", &e->masa_paracaidista) == 1) && (e->masa_paracaidista > 0.0);

    if (*ok) {
        campo = "masa de la impedimenta";
        printf("Masa impedimenta (kg): ");
        *ok = (scanf("%lf", &e->masa_impedimenta) == 1) && (e->masa_impedimenta >= 0.0);
    }
    if (*ok) {
        campo = "altura";
        printf("Altura de salto (m): ");
        *ok = (scanf("%lf", &e->altura) == 1) && (e->altura > 0.0);
    }
    if (*ok) {
        campo = "modo";
        printf("Modo (1=simular con beta, 2=buscar beta): ");
        *ok = (scanf("%d", &e->modo) == 1) && (e->modo == 1 || e->modo == 2);
    }
    if (*ok && e->modo == 1) {
        campo = "beta";
        printf("Beta (N*s/m): ");
        *ok = (scanf("%lf", &e->beta) == 1) && (e->beta > 0.0);
    }
    if (!*ok) {
        fprintf(stderr, "Valor invalido: %s\n", campo);
    }
}

/*
 * peso_total
 * Funcionalidad: peso combinado W = (masa_paracaidista + masa_impedimenta) * g.
 * Entradas: masa_paracaidista [kg], masa_impedimenta [kg], g [m/s^2].
 * Salida: W [N].
 */
static double peso_total(double masa_paracaidista, double masa_impedimenta, double g)
{
    return (masa_paracaidista + masa_impedimenta) * g;
}

/*
 * f_velocidad
 * Funcionalidad: lado derecho de la EDO, dv/dt = g - (beta*g/W)*v.
 *   La EDO es autonoma (no depende de t).
 * Entradas: v [m/s], g [m/s^2], beta [N*s/m], W [N].
 * Salida: dv/dt [m/s^2].
 */
static double f_velocidad(double v, double g, double beta, double W)
{
    return g - (beta * g / W) * v;
}

/*
 * paso_rk4
 * Funcionalidad: un paso de Runge-Kutta 4 del sistema acoplado
 *   v' = f_velocidad(v), x' = v.
 * Entradas: h [s], v [m/s], x [m], g, beta, W (parametros de f_velocidad).
 * Salidas: *v_sig, *x_sig (estado despues del paso h).
 */
static void paso_rk4(double h, double v, double x, double g, double beta, double W,
                     double *v_sig, double *x_sig)
{
    double k1v = h * f_velocidad(v, g, beta, W);
    double k1x = h * v;
    double k2v = h * f_velocidad(v + k1v / 2.0, g, beta, W);
    double k2x = h * (v + k1v / 2.0);
    double k3v = h * f_velocidad(v + k2v / 2.0, g, beta, W);
    double k3x = h * (v + k2v / 2.0);
    double k4v = h * f_velocidad(v + k3v, g, beta, W);
    double k4x = h * (v + k3v);

    *v_sig = v + (k1v + 2.0 * k2v + 2.0 * k3v + k4v) / 6.0;
    *x_sig = x + (k1x + 2.0 * k2x + 2.0 * k3x + k4x) / 6.0;
}

/*
 * registrar_fila
 * Funcionalidad: agregar la fila (t, v, x) a la tabla de r, si hay capacidad.
 * Entradas: *r, t [s], v [m/s], x [m].
 * Salidas: r->filas y r->n_filas actualizados.
 */
static void registrar_fila(ResultadoCaida *r, double t, double v, double x)
{
    if (r->n_filas < MAX_FILAS) {
        r->filas[r->n_filas].t = t;   /* C usa indices base 0 */
        r->filas[r->n_filas].v = v;
        r->filas[r->n_filas].x = x;
        r->n_filas = r->n_filas + 1;
    }
}

/*
 * integrar_caida
 * Funcionalidad: integrar la caida con paso_rk4 desde el reposo hasta que
 *   x >= altura; el ultimo paso se recorta a h*frac para estimar el instante
 *   y la velocidad de aterrizaje. Guarda la tabla (fila inicial, cada
 *   IMPRIMIR_CADA pasos y la de aterrizaje).
 *   Invariante del ciclo: x < altura, por lo que x_sig - x > 0 y frac en (0, 1].
 * Entradas: W [N], beta [N*s/m], altura [m], g [m/s^2], h [s].
 * Salidas: *r (aterrizo, t_suelo, v_suelo, x_suelo, pasos, tabla).
 */
static void integrar_caida(double W, double beta, double altura, double g, double h,
                           ResultadoCaida *r)
{
    double t = 0.0, v = 0.0, x = 0.0;
    double v_sig, x_sig, frac;
    int i = 0;
    bool aterrizo = false;

    r->n_filas = 0;
    registrar_fila(r, t, v, x);

    while (!aterrizo && i < MAX_PASOS) {
        paso_rk4(h, v, x, g, beta, W, &v_sig, &x_sig);
        if (x_sig >= altura) {
            frac = (altura - x) / (x_sig - x);
            paso_rk4(h * frac, v, x, g, beta, W, &v_sig, &x_sig);
            t = t + h * frac;
            aterrizo = true;
        } else {
            t = t + h;
        }
        v = v_sig;
        x = x_sig;
        i = i + 1;
        if (aterrizo || i % IMPRIMIR_CADA == 0) {
            registrar_fila(r, t, v, x);
        }
    }

    r->aterrizo = aterrizo;
    r->t_suelo = t;
    r->v_suelo = v;
    r->x_suelo = x;
    r->pasos = i;
}

/*
 * beta_hi
 * Funcionalidad: mayor beta admitido, Z_ESTABLE*W/(g*h). Con el, |h*lambda| =
 *   Z_ESTABLE = 2 < 2.785 (zona estable de RK4). Es el extremo superior de la
 *   biseccion y el limite del beta que da el usuario en modo 1.
 * Entradas: W [N], g [m/s^2], h [s].
 * Salida: beta_hi [N*s/m].
 */
static double beta_hi(double W, double g, double h)
{
    return Z_ESTABLE * W / (g * h);
}

/*
 * buscar_beta
 * Funcionalidad: hallar beta por biseccion tal que
 *   |v_suelo(beta) - v_meta| <= tol_v. Mas beta => menor v_suelo.
 *   Solo biseca si [BETA_LO, beta_hi] encierra la meta (hay bracket); si no,
 *   no hay solucion y beta no tiene significado.
 * Entradas: W [N], altura [m], g [m/s^2], h [s], v_meta [m/s], tol_v [m/s].
 * Salidas: *beta (ultimo punto medio evaluado) [N*s/m];
 *          *hay_bracket = verdadero si el intervalo encierra la meta;
 *          *encontrado = verdadero si se cumplio la tolerancia.
 */
static void buscar_beta(double W, double altura, double g, double h,
                        double v_meta, double tol_v,
                        double *beta, bool *hay_bracket, bool *encontrado)
{
    ResultadoCaida r;
    double lo = BETA_LO;
    double hi = beta_hi(W, g, h);
    double v_lo, v_hi;
    int iter;

    integrar_caida(W, lo, altura, g, h, &r);
    v_lo = r.v_suelo;
    integrar_caida(W, hi, altura, g, h, &r);
    v_hi = r.v_suelo;
    *hay_bracket = ((v_lo - v_meta) * (v_hi - v_meta) <= 0.0);
    *encontrado = false;
    *beta = 0.0;
    iter = 0;

    if (*hay_bracket) {
        while (!*encontrado && iter < MAX_ITER_BETA) {
            *beta = (lo + hi) / 2.0;
            integrar_caida(W, *beta, altura, g, h, &r);
            if (fabs(r.v_suelo - v_meta) <= tol_v) {
                *encontrado = true;
            } else if (r.v_suelo > v_meta) {
                lo = *beta;
            } else {
                hi = *beta;
            }
            iter = iter + 1;
        }
    }
}

/*
 * v_analitica
 * Funcionalidad: velocidad analitica v(t) = (W/beta)*(1 - exp(-beta*g*t/W)).
 * Entradas: t [s], W [N], beta [N*s/m], g [m/s^2].
 * Salida: v(t) [m/s].
 */
static double v_analitica(double t, double W, double beta, double g)
{
    return (W / beta) * (1.0 - exp(-beta * g * t / W));
}

/*
 * x_analitica
 * Funcionalidad: distancia analitica
 *   x(t) = (W/beta)*(t + (W/(beta*g))*exp(-beta*g*t/W) - W/(beta*g)),
 *   que cumple dx/dt = v(t) y x(0) = 0.
 * Entradas: t [s], W [N], beta [N*s/m], g [m/s^2].
 * Salida: x(t) [m].
 */
static double x_analitica(double t, double W, double beta, double g)
{
    double tau = W / (beta * g);   /* constante de tiempo [s] */

    return (W / beta) * (t + tau * exp(-beta * g * t / W) - tau);
}

/*
 * formatear_real
 * Funcionalidad: escribir x con `decimales` decimales (0 a 6), redondeando el
 *   valor binario exacto de x al mas cercano; en un empate exacto gana el
 *   ultimo digito par. Es la politica de redondeo comun de las tres versiones
 *   y siempre escribe el cero antes del punto. La parte fraccionaria escalada
 *   se calcula sin error con el producto exacto de Dekker (p + e).
 *   Limite: |x| < 9.2e18 (la parte entera se guarda en un entero de 64 bits).
 * Entradas: x, decimales.
 * Salida: texto (al menos LARGO_TEXTO caracteres).
 */
static void formatear_real(double x, int decimales, char texto[])
{
    double a = fabs(x);
    double parte_entera = floor(a);
    double fraccion = a - parte_entera;          /* exacta */
    double escala = 1.0;
    double p, e, resto, c, fh, fl, eh, el;
    long long entero = (long long) parte_entera;
    long long n, unidad, ultimo;
    int k;

    for (k = 0; k < decimales; k++) {
        escala = escala * 10.0;
    }
    p = fraccion * escala;                       /* fraccion*escala = p + e */
    c = DIVISOR_DEKKER * fraccion;
    fh = c - (c - fraccion);
    fl = fraccion - fh;
    c = DIVISOR_DEKKER * escala;
    eh = c - (c - escala);
    el = escala - eh;
    e = ((fh * eh - p) + fh * el + fl * eh) + fl * el;
    n = (long long) floor(p);
    resto = p - floor(p);
    if (decimales > 0) {
        ultimo = n;                              /* ultimo digito conservado */
    } else {
        ultimo = entero;
    }
    if (resto > 0.5 || (resto == 0.5 && (e > 0.0 || (e == 0.0 && ultimo % 2 == 1)))) {
        n = n + 1;
    }
    unidad = (long long) escala;
    if (n == unidad) {
        entero = entero + 1;
        n = 0;
    }
    if (x < 0.0) {
        snprintf(texto, LARGO_TEXTO, "-%lld", entero);
    } else {
        snprintf(texto, LARGO_TEXTO, "%lld", entero);
    }
    if (decimales > 0) {
        snprintf(texto + strlen(texto), LARGO_TEXTO - strlen(texto), ".%0*lld", decimales, n);
    }
}

/*
 * mostrar_tabla
 * Funcionalidad: imprimir la tabla numerica (t, v, x) junto a la solucion
 *   analitica, marcando la fila de aterrizaje.
 * Entradas: *r (tabla), W [N], beta [N*s/m], g [m/s^2].
 * Salidas: ninguna (pantalla).
 */
static void mostrar_tabla(const ResultadoCaida *r, double W, double beta, double g)
{
    char t[LARGO_TEXTO], v[LARGO_TEXTO], x[LARGO_TEXTO], va[LARGO_TEXTO], xa[LARGO_TEXTO];
    int k;

    printf("\n%10s %12s %12s %12s %12s\n", "t(s)", "v(m/s)", "x(m)", "v_anal", "x_anal");
    for (k = 0; k < r->n_filas; k++) {
        formatear_real(r->filas[k].t, 2, t);
        formatear_real(r->filas[k].v, 6, v);
        formatear_real(r->filas[k].x, 6, x);
        formatear_real(v_analitica(r->filas[k].t, W, beta, g), 6, va);
        formatear_real(x_analitica(r->filas[k].t, W, beta, g), 6, xa);
        printf("%10s %12s %12s %12s %12s", t, v, x, va, xa);
        if (r->aterrizo && k == r->n_filas - 1) {
            printf("   [suelo]");
        }
        printf("\n");
    }
}

/*
 * mostrar_salida
 * Funcionalidad: imprimir el resumen de resultados; el texto de beta
 *   depende de e->modo.
 * Entradas: *e, W [N], beta [N*s/m], *r, h [s], v_meta [m/s].
 * Salidas: ninguna (pantalla).
 */
static void mostrar_salida(const Entrada *e, double W, double beta,
                           const ResultadoCaida *r, double h, double v_meta)
{
    char a[LARGO_TEXTO], b[LARGO_TEXTO], c[LARGO_TEXTO], d[LARGO_TEXTO];

    printf("\n=== Resultado ===\n");
    formatear_real(e->masa_paracaidista, 2, a);
    formatear_real(e->masa_impedimenta, 2, b);
    formatear_real(W, 4, c);
    formatear_real(e->altura, 2, d);
    printf("masas: %s + %s kg | W = %s N | H = %s m\n", a, b, c, d);
    formatear_real(beta, 6, a);
    if (e->modo == 2) {
        printf("beta encontrado: %s N*s/m\n", a);
        formatear_real(v_meta, 6, b);
        formatear_real(v_meta * KMH_POR_MS, 3, c);
        printf("v_meta: %s m/s (%s km/h)\n", b, c);
    } else {
        printf("beta usado: %s N*s/m\n", a);
    }
    formatear_real(r->t_suelo, 4, a);
    printf("t_suelo: %s s\n", a);
    formatear_real(r->x_suelo, 6, a);
    printf("x_suelo: %s m\n", a);
    formatear_real(r->v_suelo, 6, a);
    formatear_real(r->v_suelo * KMH_POR_MS, 3, b);
    printf("v_suelo: %s m/s (%s km/h)\n", a, b);
    formatear_real(h, 2, a);
    printf("pasos RK4: %d (h = %s s)\n", r->pasos, a);
}

/*
 * main
 * Funcionalidad: dirigir el flujo del programa segun el modo elegido.
 *   Modo 1 rechaza un beta mayor que beta_hi (RK4 diverge y daria un
 *   aterrizaje falso); modo 2 sin bracket informa que no hay solucion.
 * Entradas: ninguna (los datos los lee leer_entrada).
 * Salida: codigo de salida (0 exito, 1 error).
 */
int main(void)
{
    Entrada e;
    ResultadoCaida r;
    double W, beta = 0.0, hi;
    bool ok, valido, hay_bracket, encontrado;
    int codigo = 1;
    char texto_lo[LARGO_TEXTO], texto_hi[LARGO_TEXTO];

    printf("Proyecto uno: caida amortiguada (C)\n");
    leer_entrada(&e, &ok);
    if (ok) {
        W = peso_total(e.masa_paracaidista, e.masa_impedimenta, G);
        hi = beta_hi(W, G, H_PASO);
        formatear_real(hi, 2, texto_hi);
        if (e.modo == 1) {
            beta = e.beta;
            valido = (beta <= hi);
            if (!valido) {
                fprintf(stderr, "Valor invalido: beta debe ser <= beta_hi = %s N*s/m"
                        " (limite de estabilidad de RK4)\n", texto_hi);
            }
        } else {
            buscar_beta(W, e.altura, G, H_PASO, V_META, TOL_V, &beta, &hay_bracket, &encontrado);
            valido = hay_bracket;
            if (!hay_bracket) {
                formatear_real(BETA_LO, 2, texto_lo);
                fprintf(stderr, "Sin solucion: ningun beta en [%s, %s] alcanza la velocidad meta\n",
                        texto_lo, texto_hi);
            } else if (!encontrado) {
                printf("Aviso: no se alcanzo TOL_V; se usa la mejor aproximacion\n");
            }
        }
        if (valido) {
            integrar_caida(W, beta, e.altura, G, H_PASO, &r);
            if (r.aterrizo) {
                mostrar_tabla(&r, W, beta, G);
                mostrar_salida(&e, W, beta, &r, H_PASO, V_META);
                codigo = 0;
            } else {
                fprintf(stderr, "Sin aterrizaje: no se alcanzo el suelo en %d pasos\n", MAX_PASOS);
            }
        }
    }
    return codigo;
}
