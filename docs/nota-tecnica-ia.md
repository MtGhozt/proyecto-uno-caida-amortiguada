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
| Precio del plan en colones | US$30 al mes, aprox. ₡15 000 (dato de Matias). Fecha de cobro: **pendiente** |
| Prorrateo al proyecto | **pendiente** (decisión del equipo; ver «Costo real») |

## Consumo y costo

Cifras del chat que produjo este proyecto. Fuente: exportación de uso de Cursor
(`personal-unified-usage-2026-12-01 (1).csv`, eventos del 1 de diciembre de 2026 desde las 00:01 UTC
hasta las 06:10:57 UTC). El CSV no está en el repositorio porque mezcla el uso de otras
conversaciones de la cuenta.

| Concepto | Valor |
|---|---|
| Peticiones atribuidas a este chat | 445 (392 con Auto, 45 con Composer 2.5, 8 con Composer 2.5 Fast) |
| Tokens de entrada (sin caché) | 931,307 |
| Tokens en caché (lectura) | 56,281,520 |
| Tokens en caché (escritura) | 2,953,255 |
| Tokens de salida | 507,453 |
| Costo en dólares (tarifa de lista) | US$14.6999 (cota baja) |
| Cota alta del costo en dólares | US$38.4199 |
| Tipo de cambio usado (colones por dólar) | 444.05, dado por Matias el 30 de noviembre de 2026; fuente y fecha oficial **pendiente** |
| Costo total en colones (cota baja) | ₡6,527.51 (US$14.6999 × 444.05) |
| Costo total en colones (cota alta) | ₡17,060.34 (US$38.4199 × 444.05) |

### Desglose por categoría (cota baja)

| Categoría | Tokens | Tarifa (US$ por millón) | US$ | Colones |
|---|---|---|---|---|
| Entrada (sin caché) | 931,307 | 0.50 | 0.6217 | ₡276.07 |
| Caché (lectura) | 56,281,520 | 0.20 | 11.3201 | ₡5,026.69 |
| Caché (escritura, cobrada como entrada) | 2,953,255 | 0.50 | 1.4766 | ₡655.70 |
| Salida | 507,453 | 2.50 | 1.2815 | ₡569.04 |
| **Total** | | | **14.6999** | **₡6,527.51** |

Las tarifas son las de Composer 2.5 (listadas en `cursor.com/docs/models-and-pricing`, consultado el
1 de diciembre de 2026). Las 8 peticiones de Composer 2.5 Fast usan su tarifa propia (entrada $3,
caché de lectura $0.50, caché de escritura $3, salida $15 por millón).

### Cómo se obtuvieron y qué limitaciones tienen

- **Atribución:** se cuentan las peticiones de Auto, Composer 2.5 y Composer 2.5 Fast desde las
  03:44 UTC del 1 de diciembre (9:44 p. m. del 30 de noviembre, hora local). En esa misma ventana hay
  188 peticiones de Grok 4.7 y Grok Bot (129 `grok-4.7-medium`, 14 `grok-4.7-high-fast`, 45
  `grok-bot-default`) que **no** se atribuyen: el autor no las usó en este chat y probablemente vienen
  de otras conversaciones de Cursor que corrían al mismo tiempo.
- **Mezcla de chats:** la exportación no trae identificador de chat. La ventana incluye el chat de
  revisión crítica (prompt 17), que corrió en paralelo desde las 05:21 UTC, y cualquier otro uso de
  Auto o Composer de la cuenta en esas horas. La cifra no separa esos usos.
- **Ventana:** termina en la última fila de la exportación (06:10:57 UTC). **No incluye** los prompts
  1 a 3 del 17 de noviembre, ni el uso posterior a esa hora (incluido el de la conversación después de
  la exportación), ni el trabajo del Proyecto 1. Por eso la cifra mezcla una parte que falta (lo
  anterior y lo posterior) con una parte que sobra (el chat de revisión).
- **Tarifa:** la exportación marca todas las filas como incluidas en el plan (costo 0.00 USD). El
  costo de lista usa las tarifas publicadas por Cursor. Las 392 peticiones de **Auto** se cobraron
  con la tarifa de Composer 2.5 (cota baja) o la de Grok 4.7 (entrada $2, caché de lectura $0.50,
  salida $6 por millón; cota alta); no hay una tarifa publicada propia para Auto. El caché de
  escritura no tiene tarifa publicada para esos modelos y se cobró como entrada (en la cota alta,
  a la tarifa de entrada de Grok 4.7).
- **Costo real:** lo que el enunciado llama «el costo que representó» es el precio de la
  suscripción, no la tarifa de lista. El plan cuesta US$30 al mes (≈ ₡15 000 según Matias). El
  prorrateo a este proyecto está **pendiente**; mientras tanto las cifras de arriba son una
  estimación a precio de lista y no un cargo real.
- **Tipo de cambio:** con 444.05 colones por dólar, US$30 son ₡13 321.50, no ₡15 000. La cifra de
  ₡15 000 implica unos ₡500 por dólar. El tipo de cambio oficial (fuente y fecha) está **pendiente**.
- **Reproducción:** el desglose se calcula como tokens × tarifa / 1,000,000 por categoría y se
  convierte con el tipo de cambio. La misma fórmula reproduce las cifras de la exportación anterior
  para la ventana de 03:44 a 04:55 UTC (160 peticiones, US$5.1823 y US$13.78), así que el método es
  el mismo.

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
