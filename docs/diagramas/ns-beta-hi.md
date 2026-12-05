# NS — `beta_hi`

Mayor \(\beta\) admitido: \(\beta_{hi} = Z_{ESTABLE}\,W/(g\,h)\). Con él \(|h\lambda| = Z_{ESTABLE} = 2 < 2.785\), dentro de la región de estabilidad de RK4. Es el extremo superior de la bisección (`buscar_beta`) y el límite del \(\beta\) que da el usuario en modo 1 (`main`).

| | |
|---|---|
| **Entradas** | `W`, `g`, `h` |
| **Salidas** | \(\beta_{hi}\) (N·s/m) |
| **Llama a** | — |
| **Structorizer** | [`structorizer/beta_hi.nsd`](structorizer/beta_hi.nsd) |

Firma: `beta_hi(W: double, g: double, h: double): double`

```text
┌────────────────────────────────────────────────────────────────────────┐
│ devolver Z_ESTABLE * W / (g * h)                                       │
└────────────────────────────────────────────────────────────────────────┘
```

Para 80 kg + 50 kg vale ≈ 2600 N·s/m (en punto flotante, 2599.9999999999995). Con un \(\beta\) mayor, RK4 diverge: \(\beta = 5000\) daba \(v \approx -6572\) m/s y un aterrizaje falso.
