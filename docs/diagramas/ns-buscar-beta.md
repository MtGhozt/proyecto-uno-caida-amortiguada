# NS — `buscar_beta`

Bisección de \(\beta\) hasta \(|v_{suelo}(\beta) - v_{meta}| \le tol_v\). Más \(\beta\) ⇒ más resistencia ⇒ menor \(v_{suelo}\). El extremo superior `beta_hi(W, g, h)` mantiene RK4 en su región de estabilidad para cualquier masa. Sólo biseca si \([\beta_{lo}, \beta_{hi}]\) encierra la meta (**hay bracket**); si no, no hay solución y `beta` no tiene significado.

| | |
|---|---|
| **Entradas** | `W`, `altura`, `g`, `h`, `v_meta`, `tol_v` |
| **Salidas** | `beta`, `hay_bracket`, `encontrado` (por referencia) |
| **Llama a** | `beta_hi`, `integrar_caida` |
| **Structorizer** | [`structorizer/buscar_beta.nsd`](structorizer/buscar_beta.nsd) |

Firma: `buscar_beta(W: double, altura: double, g: double, h: double, v_meta: double, tol_v: double, beta: double, hay_bracket: boolean, encontrado: boolean)`

```text
┌────────────────────────────────────────────────────────────────────────────────────┐
│ lo ← BETA_LO                                                                       │
│ hi ← beta_hi(W, g, h)                                                              │
├────────────────────────────────────────────────────────────────────────────────────┤
│ integrar_caida(W, lo, altura, g, h, r)                                             │
├────────────────────────────────────────────────────────────────────────────────────┤
│ v_lo ← r.v_suelo                                                                   │
├────────────────────────────────────────────────────────────────────────────────────┤
│ integrar_caida(W, hi, altura, g, h, r)                                             │
├────────────────────────────────────────────────────────────────────────────────────┤
│ v_hi ← r.v_suelo                                                                   │
│ hay_bracket ← (v_lo - v_meta) * (v_hi - v_meta) ≤ 0                                │
│ encontrado ← false                                                                 │
│ beta ← 0                                                                           │
│ iter ← 0                                                                           │
├────────────────────────────────────────────────────────────────────────────────────┤
│╲                                   hay_bracket                                    ╱│
│ ╲ V                                                                            F ╱ │
├───────────────────────────────────────────────────────────────────────┬────────────┤
│ MIENTRAS not encontrado and (iter < MAX_ITER_BETA)                    │ ∅          │
│   ┌───────────────────────────────────────────────────────────────────┤            │
│   │ beta ← (lo + hi) / 2                                              │            │
│   ├───────────────────────────────────────────────────────────────────┤            │
│   │ integrar_caida(W, beta, altura, g, h, r)                          │            │
│   ├───────────────────────────────────────────────────────────────────┤            │
│   │╲                 abs(r.v_suelo - v_meta) ≤ tol_v                 ╱│            │
│   │ ╲ V                                                           F ╱ │            │
│   ├────────────────────┬──────────────────────────────────────────────┤            │
│   │ encontrado ← true  │╲             r.v_suelo > v_meta             ╱│            │
│   │                    │ ╲ V                                      F ╱ │            │
│   │                    ├───────────────────────┬──────────────────────┤            │
│   │                    │ lo ← beta             │ hi ← beta            │            │
│   ├────────────────────┴───────────────────────┴──────────────────────┤            │
│   │ iter ← iter + 1                                                   │            │
└───┴───────────────────────────────────────────────────────────────────┴────────────┘
```

**Coupling:** sólo llama a `beta_hi` e `integrar_caida` (no reimplementa RK4, no hace E/S). Si el intervalo no encierra la meta devuelve `hay_bracket = falso` y `main` informa que no hay solución; nunca se presenta como encontrado un \(\beta\) que no se evaluó. Si hay bracket pero se agotan las iteraciones, `beta` es el último punto medio evaluado y `encontrado = falso`.
