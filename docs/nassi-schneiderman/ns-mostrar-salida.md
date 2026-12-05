# NS — `mostrar_salida`

Imprime el resumen de resultados. El texto de \(\beta\) depende de `e.modo` (dato de la entrada, no una bandera extra). Cada número pasa por `formatear_real(x, decimales)`; abajo se abrevia `fr`.

| | |
|---|---|
| **Entradas** | `e`, `W`, `beta`, `r`, `h`, `v_meta` |
| **Salidas** | — (pantalla) |
| **Llama a** | `formatear_real` |
| **Structorizer** | [`structorizer/mostrar_salida.nsd`](structorizer/mostrar_salida.nsd) |

Firma: `mostrar_salida(e: Entrada, W: double, beta: double, r: ResultadoCaida, h: double, v_meta: double)`

```text
┌──────────────────────────────────────────────────────────────────────────────┐
│ ESCRIBIR '=== Resultado ==='                                                 │
│ ESCRIBIR 'masas: ', fr(e.masa_paracaidista, 2), ' + ',                       │
│          fr(e.masa_impedimenta, 2), ' kg | W = ', fr(W, 4),                  │
│          ' N | H = ', fr(e.altura, 2), ' m'                                  │
├──────────────────────────────────────────────────────────────────────────────┤
│╲                                 e.modo = 2                                 ╱│
│ ╲ V                                                                      F ╱ │
├────────────────────────────────────────────────┬─────────────────────────────┤
│ ESCRIBIR 'beta encontrado: ', fr(beta, 6),     │ ESCRIBIR 'beta usado: ',    │
│          ' N*s/m'                              │   fr(beta, 6), ' N*s/m'     │
│ ESCRIBIR 'v_meta: ', fr(v_meta, 6), ' m/s (',  │                             │
│          fr(v_meta * KMH_POR_MS, 3), ' km/h)'  │                             │
├────────────────────────────────────────────────┴─────────────────────────────┤
│ ESCRIBIR 't_suelo: ', fr(r.t_suelo, 4), ' s'                                 │
│ ESCRIBIR 'x_suelo: ', fr(r.x_suelo, 6), ' m'                                 │
│ ESCRIBIR 'v_suelo: ', fr(r.v_suelo, 6), ' m/s (',                            │
│          fr(r.v_suelo * KMH_POR_MS, 3), ' km/h)'                             │
│ ESCRIBIR 'pasos RK4: ', r.pasos, ' (h = ', fr(h, 2), ' s)'                   │
└──────────────────────────────────────────────────────────────────────────────┘
```

**No hace:** integrar, buscar \(\beta\) ni validar entrada (la conversión ×3.6 a km/h es sólo de formato).
