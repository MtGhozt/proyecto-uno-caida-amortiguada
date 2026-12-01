# Nota técnica: asistente de programación (Proyecto 2)

Documento exigido por el enunciado del Proyecto 2: nombre del asistente, condición de uso
(libre o suscripción), desglose de tokens y costo en colones, y justificación si hubo más de un
asistente. Los datos que solo conoce Matias están marcados **pendiente**.

## Asistente usado

| Campo | Valor |
|---|---|
| Asistente de programación | Cursor (agente de código integrado al editor) |
| Modelo | Auto (selección automática de modelo de Cursor); subagentes de exploración con Composer 2.5 |
| Modo de trabajo | Modo Plan para diseñar y revisar el enunciado; modo Agent para implementar |
| Herramientas del entorno | Herramientas de archivos y terminal de Cursor, `gh` para leer el harness de Ankar |
| Versión libre o suscripción | Con suscripción: plan Cursor Premium (ahora llamado Grok Build Premium); el uso aparece como incluido en el plan |
| Precio del plan en colones | **pendiente** (Matias): precio mensual y fecha de cobro |

## Consumo y costo

Cifras del chat que produjo este proyecto. Fuente: exportación de uso de Cursor
(`personal-unified-usage-2026-12-01.csv`, eventos del 1 de diciembre de 2026 hasta las 04:54 UTC).
El CSV no está en el repositorio porque mezcla el uso de otras conversaciones de la cuenta.

| Concepto | Valor |
|---|---|
| Peticiones atribuidas a este chat | 160 (151 con Auto, 9 con Composer 2.5) |
| Tokens de entrada (sin caché) | 239,229 |
| Tokens en caché (lectura) | 19,995,758 |
| Tokens en caché (escritura) | 1,082,916 |
| Tokens de salida | 208,833 |
| Costo en dólares (tarifa de lista) | US$5.1823 (cota baja) |
| Cota alta del costo en dólares | US$13.78 |
| Tipo de cambio usado (colones por dólar) | 444.05, dado por Matias el 30 de noviembre de 2026; fuente y fecha oficial **pendiente** |
| Costo total en colones (cota baja) | ₡2,301.20 (US$5.1823 × 444.05) |

### Desglose por categoría (cota baja, tarifas de Composer 2.5)

| Categoría | Tokens | Tarifa (US$ por millón) | US$ | Colones |
|---|---|---|---|---|
| Entrada (sin caché) | 239,229 | 0.50 | 0.1196 | ₡53.11 |
| Caché (lectura) | 19,995,758 | 0.20 | 3.9992 | ₡1,775.82 |
| Caché (escritura, cobrada como entrada) | 1,082,916 | 0.50 | 0.5415 | ₡240.43 |
| Salida | 208,833 | 2.50 | 0.5221 | ₡231.83 |
| **Total** | | | **5.1823** | **₡2,301.20** |

### Cómo se obtuvieron y qué limitaciones tienen

- **Atribución:** solo se cuentan las peticiones de Auto y de Composer 2.5. Las peticiones de
  `grok-4.7` y `grok-bot` del mismo período no se atribuyen a este chat: el autor no las usó en este
  chat y probablemente vienen de otras conversaciones de Cursor que corrían al mismo tiempo.
- **Ventana:** desde las 03:44 UTC del 1 de diciembre (9:44 p. m. del 30 de noviembre, hora local)
  hasta el fin de la exportación (04:54 UTC). **No incluye** los prompts 1 a 3 del 17 de noviembre,
  nada posterior a las 04:54 UTC (incluidas la revisión crítica y las correcciones que siguieron)
  ni el trabajo del Proyecto 1. Por eso la cifra es una cota baja del Proyecto 2.
- **Tarifa:** la exportación marca todas las filas como incluidas en el plan (costo 0.00 USD). El
  costo de lista usa las tarifas publicadas por Cursor para Composer 2.5 y Grok 4.7
  (`cursor.com/docs/models-and-pricing`). Las 151 peticiones de **Auto** se cobraron con la tarifa
  de Composer 2.5 (cota baja) o la de Grok 4.7 medium (cota alta); no se verificó si Auto tiene una
  tarifa propia publicada. El caché de escritura no tiene tarifa publicada para esos modelos y se
  cobró como entrada.
- **Costo real:** lo que el enunciado llama «el costo que representó» es el precio de la
  suscripción, no la tarifa de lista. El precio del plan y su prorrateo a este proyecto están
  **pendientes**; mientras tanto las cifras de arriba son una estimación a precio de lista y no
  un cargo real.
- **Reproducción:** el desglose se calcula como tokens × tarifa / 1,000,000 por categoría y se
  convierte con el tipo de cambio; la suma da US$5.1823 y ₡2,301.20.

## Justificación del uso de asistentes

Se usó un solo asistente (Cursor) para diseño, implementación y pruebas. Los subagentes de
exploración de Cursor se usaron para leer el código del Proyecto 1 (contrato, C, Pascal, Fortran)
sin saturar el contexto principal; no son un asistente distinto, sino instancias del mismo. La
revisión crítica de solo lectura se hizo en otro chat del mismo asistente, para tener una segunda
lectura sin el contexto del chat que escribió el código.

## Qué hizo el asistente y qué hizo el equipo

- El asistente leyó el enunciado oficial y detectó la diferencia con el prompt inicial (Scheme en
  lugar de Python).
- El asistente escribió el contrato, la función matemática, los tests y el código en Haskell y
  Racket; instaló las herramientas necesarias (GHC y Racket) con aprobación del usuario.
- El equipo definió los requisitos, revisó los resultados contra el Proyecto 1 y decidió las
  alternativas (lenguajes, un solo repositorio, nivel de harness, entrada de tres datos).
- La revisión crítica encontró un error del asistente (un beta inestable aceptado en el modo
  simular, con un aterrizaje falso) y huecos de tests y documentación; se corrigieron y quedaron
  registrados en `docs/harness/LESSONS.md`.
- Todo el código se verificó ejecutándolo: tests rackunit, tests de Haskell, comparación de la
  salida de texto entre ambos lenguajes y comparación con la referencia documentada del Proyecto 1.
  El Proyecto 1 no se ejecutó en esta máquina (faltan bibliotecas de `gcc` y `gfortran`).

## Alcance de esta nota

Cubre el Proyecto 2. El enunciado del Proyecto 1 exige una nota técnica igual; el Proyecto 1 no
tiene una, y debe escribirla quien lo programó con el consumo de su propio asistente.

## Secuencia de prompts

Ver `docs/prompt-proyecto-2.md` (Proyecto 2) y `docs/prompts-proyecto-1.md` (Proyecto 1).
