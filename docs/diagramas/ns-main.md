# NS — `main (programa principal)`

Orquesta el flujo según el modo. No conoce la fórmula de \(f\) ni el esquema RK4; sólo llama módulos. Ningún resultado inválido se muestra como éxito: un \(\beta\) mayor que `beta_hi` (modo 1) o una búsqueda sin bracket (modo 2) terminan con código 1 y un mensaje en la salida de errores.

| | |
|---|---|
| **Entradas** | — (los datos los obtiene `leer_entrada`) |
| **Salidas** | código de salida (0 = éxito, 1 = error) |
| **Llama a** | `leer_entrada`, `peso_total`, `beta_hi`, `buscar_beta`, `integrar_caida`, `mostrar_tabla`, `mostrar_salida`, `formatear_real` |
| **Structorizer** | [`structorizer/main.nsd`](structorizer/main.nsd) |

Firma: `caida_amortiguada`

```text
┌──────────────────────────────────────────────────────────────────────────────────────────┐
│ codigo ← 1                                                                               │
│ beta ← 0                                                                                 │
├──────────────────────────────────────────────────────────────────────────────────────────┤
│ leer_entrada(e, ok)                                                                      │
├──────────────────────────────────────────────────────────────────────────────────────────┤
│╲                                           ok                                           ╱│
│ ╲ V                                                                                  F ╱ │
├────────────────────────────────────────────────────────────────────────────────────┬─────┤
│ W ← peso_total(e.masa_paracaidista, e.masa_impedimenta, G)                         │ ∅   │
│ hi ← beta_hi(W, G, H_PASO)                                                         │     │
├────────────────────────────────────────────────────────────────────────────────────┤     │
│╲                                    e.modo = 1                                    ╱│     │
│ ╲ V                                                                            F ╱ │     │
├───────────────────────────────────┬────────────────────────────────────────────────┤     │
│ beta ← e.beta                     │ buscar_beta(W, e.altura, G, H_PASO, V_META,    │     │
│ valido ← beta ≤ hi                │   TOL_V, beta, hay_bracket, encontrado)        │     │
├───────────────────────────────────┤ valido ← hay_bracket                           │     │
│╲          not valido             ╱├────────────────────────────────────────────────┤     │
│ ╲ V                           F ╱ │╲              not hay_bracket                 ╱│     │
├──────────────────────────┬────────┤ ╲ V                                        F ╱ │     │
│ ESCRIBIR (errores)       │ ∅      ├──────────────────────┬─────────────────────────┤     │
│ 'Valor invalido: beta    │        │ ESCRIBIR (errores)   │╲    not encontrado    ╱ │     │
│ debe ser <= beta_hi = ', │        │ 'Sin solucion: ningun│ ╲ V                F ╱  │     │
│ formatear_real(hi, 2),   │        │ beta en [',          ├──────────────┬──────────┤     │
│ ' N*s/m (limite de       │        │ formatear_real(      │ ESCRIBIR     │ ∅        │     │
│ estabilidad de RK4)'     │        │   BETA_LO, 2), ', ', │ 'Aviso: no se│          │     │
│                          │        │ formatear_real(hi,2),│ alcanzo      │          │     │
│                          │        │ '] alcanza la        │ TOL_V; se usa│          │     │
│                          │        │ velocidad meta'      │ la mejor     │          │     │
│                          │        │                      │ aproximacion'│          │     │
├──────────────────────────┴────────┴──────────────────────┴──────────────┴──────────┤     │
│╲                                      valido                                      ╱│     │
│ ╲ V                                                                            F ╱ │     │
├───────────────────────────────────────────────────────────────────────────┬────────┤     │
│ integrar_caida(W, beta, e.altura, G, H_PASO, r)                           │ ∅      │     │
├───────────────────────────────────────────────────────────────────────────┤        │     │
│╲                               r.aterrizo                                ╱│        │     │
│ ╲ V                                                                   F ╱ │        │     │
├────────────────────────────────────────────────┬──────────────────────────┤        │     │
│ mostrar_tabla(r, W, beta, G)                   │ ESCRIBIR (errores)       │        │     │
├────────────────────────────────────────────────┤ 'Sin aterrizaje: no se   │        │     │
│ mostrar_salida(e, W, beta, r, H_PASO, V_META)  │ alcanzo el suelo en ',   │        │     │
├────────────────────────────────────────────────┤ MAX_PASOS, ' pasos'      │        │     │
│ codigo ← 0                                     │                          │        │     │
├────────────────────────────────────────────────┴──────────────────────────┴────────┴─────┤
│ terminar el programa con código de salida codigo                                         │
└──────────────────────────────────────────────────────────────────────────────────────────┘
```

**Coupling:** sólo datos (parámetros). **Cohesión:** un único propósito — dirigir el flujo. Los mensajes de error se escriben en la salida de errores.
