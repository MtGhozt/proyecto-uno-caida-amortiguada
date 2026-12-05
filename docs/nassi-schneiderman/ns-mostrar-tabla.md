# NS — `mostrar_tabla`

Imprime la tabla numérica \((t, v, x)\) junto a la solución analítica para verificar el RK4. Marca la fila de aterrizaje. Cada número pasa por `formatear_real` (\(t\) con 2 decimales, el resto con 6) y se alinea a la derecha en 10 o 12 columnas.

| | |
|---|---|
| **Entradas** | `r`, `W`, `beta`, `g` |
| **Salidas** | — (pantalla) |
| **Llama a** | `v_analitica`, `x_analitica`, `formatear_real` |
| **Structorizer** | [`structorizer/mostrar_tabla.nsd`](structorizer/mostrar_tabla.nsd) |

Firma: `mostrar_tabla(r: ResultadoCaida, W: double, beta: double, g: double)`

```text
┌────────────────────────────────────────────────────────────────────────┐
│ ESCRIBIR 't(s)', 'v(m/s)', 'x(m)', 'v_anal', 'x_anal'                  │
├────────────────────────────────────────────────────────────────────────┤
│ PARA k ← 1 HASTA r.n_filas                                             │
│   ┌────────────────────────────────────────────────────────────────────┤
│   │ ESCRIBIR formatear_real(r.filas[k].t, 2),                          │
│   │          formatear_real(r.filas[k].v, 6),                          │
│   │          formatear_real(r.filas[k].x, 6),                          │
│   │          formatear_real(v_analitica(r.filas[k].t, W, beta, g), 6), │
│   │          formatear_real(x_analitica(r.filas[k].t, W, beta, g), 6)  │
│   ├────────────────────────────────────────────────────────────────────┤
│   │╲                  r.aterrizo and (k = r.n_filas)                  ╱│
│   │ ╲ V                                                            F ╱ │
│   ├──────────────────────────────────────────────────┬─────────────────┤
│   │ ESCRIBIR '   [suelo]'                            │ ∅               │
│   ├──────────────────────────────────────────────────┴─────────────────┤
│   │ ESCRIBIR fin de línea                                              │
└───┴────────────────────────────────────────────────────────────────────┘
```

**No hace:** integrar ni modificar `r`.
