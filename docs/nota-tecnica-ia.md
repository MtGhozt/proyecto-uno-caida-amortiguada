# Nota técnica: asistente de programación (Proyecto 2)

Documento exigido por el enunciado del Proyecto 2. Los campos marcados **[completar]** solo los
conoce Matias (uso real de la suscripción) y deben llenarse antes de la revisión.

## Asistente usado

| Campo | Valor |
|---|---|
| Asistente de programación | Cursor (agente de código integrado al editor) |
| Modelo | Auto (selección automática de modelo de Cursor); subagentes de exploración con Composer 2.5 |
| Modo de trabajo | Modo Plan para diseñar y revisar el enunciado; modo Agent para implementar |
| Herramientas del entorno | Herramientas de archivos y terminal de Cursor, `gh` para leer el harness de Ankar |
| Versión libre o suscripción | Con suscripción: plan Cursor Premium (ahora llamado Grok Build Premium); el uso aparece como incluido en el plan |

## Consumo y costo

Cifras del chat que produjo este proyecto. Fuente: exportación de uso de Cursor
(`personal-unified-usage-2026-12-01.csv`, eventos del 1 de diciembre de 2026 hasta las 04:54 UTC).

| Concepto | Valor |
|---|---|
| Peticiones atribuidas a este chat | 160 (151 con Auto, 9 con Composer 2.5) |
| Tokens de entrada (sin caché) | 239,229 |
| Tokens en caché (lectura) | 19,995,758 |
| Tokens en caché (escritura) | 1,082,916 |
| Tokens de salida | 208,833 |
| Costo en dólares (tarifa de lista) | US$5.18 (cota baja) |
| Cota alta del costo en dólares | US$13.78 |
| Tipo de cambio usado (colones por dólar) | 444.05 |
| Costo total en colones (cota baja) | ₡2,301.20 (US$5.1823 × 444.05) |

Cómo se obtuvieron:
- **Atribución:** solo se cuentan las peticiones de Auto y de Composer 2.5. Las peticiones de
  `grok-4.7` y `grok-bot` del mismo período no se atribuyen a este chat: el autor no las usó en este
  chat y probablemente vienen de otras conversaciones de Cursor que corrían al mismo tiempo.
- **Ventana:** las peticiones desde las 03:44 UTC del 1 de diciembre (9:44 p. m. del 30 de noviembre,
  hora local) hasta el fin de la exportación (04:54 UTC). No incluye el trabajo anterior a las 03:44 UTC
  (la exportación solo cubre el 1 de diciembre) ni el posterior a las 04:54 UTC. La cifra es, por eso,
  una cota baja.
- **Costo:** la exportación marca todas las filas como incluidas en el plan (costo 0.00 USD). El
  costo de lista se calcula con las tarifas publicadas por Cursor para Composer 2.5 y Grok 4.7
  (`cursor.com/docs/models-and-pricing`). Auto puede haber usado cualquiera de los dos; por eso la
  cota baja usa la tarifa de Composer 2.5 y la alta, la de Grok 4.7 medium. El caché de escritura
  no tiene tarifa publicada para esos modelos y se cobró como entrada. Es una estimación, no un
  cargo real.
- **Conservador:** el número es una cota baja del trabajo de este chat. Se usa la cota baja porque
  las peticiones de otras conversaciones se mezclan en la misma cuenta.

## Justificación del uso de asistentes

Se usó un solo asistente (Cursor) para diseño, implementación y pruebas. Los subagentes de
exploración de Cursor se usaron para leer el código del Proyecto 1 (contrato, C, Pascal, Fortran)
sin saturar el contexto principal; no son un asistente distinto, sino instancias del mismo.

## Qué hizo el asistente y qué hizo el equipo

- El asistente leyó el enunciado oficial y detectó la diferencia con el prompt inicial (Scheme en
  lugar de Python).
- El asistente escribió el contrato, la función matemática, los tests (TDD) y el código en Haskell
  y Racket; instaló las herramientas necesarias (GHC y Racket) con aprobación del usuario.
- El equipo definió los requisitos, revisó los resultados contra el Proyecto 1 y decidió las
  alternativas (lenguajes, un solo repositorio, nivel de harness).
- Todo el código se verificó ejecutándolo: tests rackunit, tests de Haskell, comparación entre
  ambos lenguajes y comparación con la referencia documentada del Proyecto 1.

## Secuencia de prompts

Ver `docs/prompt-proyecto-2.md`.
