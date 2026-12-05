# NS — `x_analitica`

Solución cerrada \(x(t) = \frac{W}{\beta}\left(t + \frac{W}{\beta g}e^{-\beta g t/W} - \frac{W}{\beta g}\right)\) [Spiegel83], usada sólo para verificar el RK4. Cumple \(dx/dt = v(t)\) y \(x(0) = 0\).

| | |
|---|---|
| **Entradas** | `t`, `W`, `beta`, `g` |
| **Salidas** | \(x(t)\) (m) |
| **Llama a** | — |
| **Structorizer** | [`structorizer/x_analitica.nsd`](structorizer/x_analitica.nsd) |

Firma: `x_analitica(t: double, W: double, beta: double, g: double): double`

```text
┌────────────────────────────────────────────────────────────────────────┐
│ tau ← W / (beta * g)                                                   │
├────────────────────────────────────────────────────────────────────────┤
│ devolver (W / beta) * ((t + tau * exp(-beta * g * t / W)) - tau)       │
└────────────────────────────────────────────────────────────────────────┘
```

`tau` es la constante de tiempo de la caída (s). Verificación; no interviene en la integración.
