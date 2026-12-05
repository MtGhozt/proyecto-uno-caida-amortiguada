# NS — `formatear_real`

Escribe un real con `decimales` decimales (0 a 6). Es la **política de redondeo común** de C, Pascal y Fortran, para no depender de las reglas distintas de `printf`, `Format` y los formatos `F` de Fortran:

- se redondea el **valor binario exacto** de \(x\) al más cercano (80.675 se guarda como 80.67499999…, así que da `80.67`);
- en un empate exacto gana el último dígito **par** (80.125 da `80.12`);
- siempre se escribe el cero antes del punto (`0.50`, no `.50`); \(-0\) se escribe sin signo.

Coincide con `printf` de C en todos los valores que no son \(-0\) (comprobado en 4.5 millones de valores). La parte fraccionaria escalada se calcula sin error con el producto exacto de Dekker: `fraccion * escala = p + e`. Límite: \(|x| < 9.2\cdot 10^{18}\) (la parte entera se guarda en un entero de 64 bits).

| | |
|---|---|
| **Entradas** | `x`, `decimales` |
| **Salidas** | el texto |
| **Llama a** | — |
| **Structorizer** | [`structorizer/formatear_real.nsd`](structorizer/formatear_real.nsd) |

Firma: `formatear_real(x: double, decimales: int): string` (en C el texto se devuelve en un arreglo por referencia).

```text
┌──────────────────────────────────────────────────────────────────────────────┐
│ a ← abs(x)                                                                   │
│ parte_entera ← trunc(a)                                                      │
│ fraccion ← a - parte_entera                                                  │
│ entero ← parte_entera (entero de 64 bits)                                    │
│ escala ← 1                                                                   │
├──────────────────────────────────────────────────────────────────────────────┤
│ PARA k ← 1 HASTA decimales                                                   │
│   ┌──────────────────────────────────────────────────────────────────────────┤
│   │ escala ← escala * 10                                                     │
├───┴──────────────────────────────────────────────────────────────────────────┤
│ p ← fraccion * escala                                                        │
│ c ← DIVISOR_DEKKER * fraccion;  fh ← c - (c - fraccion);  fl ← fraccion - fh │
│ c ← DIVISOR_DEKKER * escala;    eh ← c - (c - escala);    el ← escala - eh   │
│ e ← (((fh * eh - p) + fh * el) + fl * eh) + fl * el                          │
│ n ← trunc(p)                                                                 │
│ resto ← p - trunc(p)                                                         │
├──────────────────────────────────────────────────────────────────────────────┤
│╲                               decimales > 0                                ╱│
│ ╲ V                                                                      F ╱ │
├───────────────────────────────────────┬──────────────────────────────────────┤
│ ultimo ← n                            │ ultimo ← entero                      │
├───────────────────────────────────────┴──────────────────────────────────────┤
│╲  (resto > 0.5) or ((resto = 0.5) and ((e > 0) or                           ╱│
│ ╲ V                ((e = 0) and (ultimo mod 2 = 1))))                    F ╱ │
├───────────────────────────────────────┬──────────────────────────────────────┤
│ n ← n + 1                             │ ∅                                    │
├───────────────────────────────────────┴──────────────────────────────────────┤
│╲                                n = escala                                  ╱│
│ ╲ V                                                                      F ╱ │
├───────────────────────────────────────┬──────────────────────────────────────┤
│ entero ← entero + 1                   │ ∅                                    │
│ n ← 0                                 │                                      │
├───────────────────────────────────────┴──────────────────────────────────────┤
│ texto ← dígitos de entero                                                    │
├──────────────────────────────────────────────────────────────────────────────┤
│╲                                   x < 0                                    ╱│
│ ╲ V                                                                      F ╱ │
├───────────────────────────────────────┬──────────────────────────────────────┤
│ texto ← '-' + texto                   │ ∅                                    │
├───────────────────────────────────────┴──────────────────────────────────────┤
│╲                               decimales > 0                                ╱│
│ ╲ V                                                                      F ╱ │
├───────────────────────────────────────┬──────────────────────────────────────┤
│ texto ← texto + '.' + dígitos de n,   │ ∅                                    │
│   con ceros a la izquierda hasta      │                                      │
│   completar 'decimales'               │                                      │
├───────────────────────────────────────┴──────────────────────────────────────┤
│ devolver texto                                                               │
└──────────────────────────────────────────────────────────────────────────────┘
```

**Por qué es exacto:** `fraccion` y `p - trunc(p)` se calculan sin error, y `e` es el error de redondeo de `p`. Si `resto` ≠ 0.5, el lado del redondeo no cambia por `e` (|e| es menor que medio ulp de `p`); si `resto` = 0.5, el signo de `e` dice de qué lado está el valor exacto, y `e = 0` es un empate verdadero. **No hace:** cálculo físico ni E/S.
