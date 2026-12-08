# Nota técnica: asistentes de programación (Proyecto 2)

Documento exigido por el enunciado del Proyecto 2: nombre del asistente, condición de uso
(libre o suscripción), desglose de tokens y costo en colones, y justificación si hubo más de un
asistente. Se usaron dos: **Cursor** (Matias), que escribió el Proyecto 2, y **Claude Code**
(Diego, Mathias y Andrés, con la misma cuenta), que lo verificó y corrigió. Los datos que solo
conoce Matias están marcados **pendiente**.

## Asistentes usados

### Cursor

| Campo | Valor |
|---|---|
| Asistente de programación | Cursor (agente de código integrado al editor) |
| Modelo | Auto (selección automática de modelo de Cursor); subagentes de exploración con Composer 2.5 |
| Modo de trabajo | Modo Plan para diseñar y revisar el enunciado; modo Agent para implementar |
| Herramientas del entorno | Herramientas de archivos y terminal de Cursor, `gh` para leer el harness de Ankar |
| Versión libre o suscripción | Con suscripción: plan Cursor Premium (ahora llamado Grok Build Premium); el uso aparece como incluido en el plan |
| Precio del plan en colones | US\$30 al mes, ₡13 321.50 al tipo de cambio de esta nota. Fecha de cobro: **pendiente** |

### Claude Code

| Campo | Valor |
|---|---|
| Quién lo usó | Diego, Mathias y Andrés (los tres usan la misma cuenta de Claude Code) |
| Producto | Claude Code (asistente de Anthropic; aplicación de escritorio) |
| Modelo | Claude Opus 5.5 (`claude-opus-5-5`); un subagente de consulta web con Claude Haiku 5.5 |
| Versión libre o suscripción | Con suscripción: plan Claude Pro |
| Precio del plan en colones | ₡8 881.00 (US\$20 al mes, facturación mensual) o ₡7 548.85 (US\$17 al mes, facturación anual), sin impuestos |

## Consumo y costo de Cursor

Cifras del chat que produjo este proyecto. Fuente: exportación de uso de Cursor
(`personal-unified-usage-2026-12-01 (1).csv`, eventos del 1 de diciembre de 2026 desde las 00:01 UTC
hasta las 06:10:57 UTC). El CSV no está en el repositorio porque mezcla el uso de otras
conversaciones de la cuenta.

| Concepto | Valor |
|---|---|
| Peticiones atribuidas a este chat | 106 (97 con Auto, 9 con Composer 2.5) |
| Tokens de entrada (sin caché) | 32,184 |
| Tokens en caché (lectura) | 14,226,987 |
| Tokens en caché (escritura) | 484,192 |
| Tokens de salida | 113,788 |
| Costo en dólares (tarifa de lista) | US\$3.3881 (cota baja) |
| Cota alta del costo en dólares | US\$8.7129 |
| Tipo de cambio usado (colones por dólar) | 444.05, dado por Matias el 30 de noviembre de 2026. Fuente: BCCR, 30 nov 2026 (compra ₡440.18, venta ₡447.41) |
| Costo total en colones (cota baja) | ₡1,504.47 (US\$3.3881 × 444.05) |
| Costo total en colones (cota alta) | ₡3,868.94 (US\$8.7129 × 444.05) |

### Desglose por categoría (cota baja)

| Categoría | Tokens | Tarifa (US\$ por millón) | US\$ | Colones |
|---|---|---|---|---|
| Entrada (sin caché) | 32,184 | 0.50 | 0.0161 | ₡7.15 |
| Caché (lectura) | 14,226,987 | 0.20 | 2.8454 | ₡1,263.50 |
| Caché (escritura, cobrada como entrada) | 484,192 | 0.50 | 0.2421 | ₡107.50 |
| Salida | 113,788 | 2.50 | 0.2845 | ₡126.32 |
| **Total** | | | **3.3881** | **₡1,504.47** |

Las tarifas son las de Composer 2.5 (listadas en `cursor.com/docs/models-and-pricing`, consultado el
1 de diciembre de 2026).

### Cómo se obtuvieron y qué limitaciones tienen

- **Atribución:** la exportación no trae identificador de chat, y esa noche había otros tres
  proyectos corriendo en la misma cuenta. Cada petición guarda en caché el contexto acumulado de su
  chat, que solo crece, así que las peticiones de un mismo chat forman una curva ascendente de tokens
  en caché. La de este chat es la que arranca en 0 a las 03:44:29 UTC (9:44 p. m. del 30 de noviembre,
  hora local) y crece hasta 225,967 tokens a las 05:04:46 UTC: 97 peticiones de Auto. Las 9 de
  Composer 2.5 caen entre las 04:26 y las 04:32 UTC, que es cuando este chat lanzó sus subagentes de
  exploración, y no hay otro chat activo en ese intervalo. Todo lo demás de la exportación queda
  fuera.
- **Ventana:** **no incluye** los prompts 1 a 3 del 17 de noviembre, ni el uso posterior a las
  05:04:46 UTC (la conversación siguió y la exportación llega hasta las 06:10:57 UTC), ni el trabajo
  del Proyecto 1. La cifra es una cota baja del Proyecto 2.
- **Chat de revisión crítica:** corrió en paralelo desde las 05:21:07 UTC (18 peticiones de Auto,
  contexto hasta 78,822 tokens). No entra en la cifra de arriba. A las mismas tarifas da US\$0.3427
  (₡152.19) de cota baja y US\$1.0826 (₡480.72) de cota alta.
- **Tarifa:** la exportación marca todas las filas como incluidas en el plan (costo 0.00 USD). El
  costo de lista usa las tarifas publicadas por Cursor. Las 97 peticiones de **Auto** se cobraron
  con la tarifa de Composer 2.5 (cota baja) o la de Grok 4.7 (entrada \$2, caché de lectura \$0.50,
  salida \$6 por millón; cota alta); no hay una tarifa publicada propia para Auto. El caché de
  escritura no tiene tarifa publicada para esos modelos y se cobró como entrada (en la cota alta,
  a la tarifa de entrada de Grok 4.7).
- **Costo real:** lo que el enunciado llama «el costo que representó» es el precio de la
  suscripción, no la tarifa de lista. El plan cuesta US\$30 al mes, ₡13 321.50 a este tipo de cambio.
  Las cifras de arriba son una estimación a precio de lista y no un cargo real.
- **Tipo de cambio:** 444.05 colones por dólar, dado por Matias el 30 de noviembre de 2026. Fuente
  oficial: tipo de cambio de referencia del BCCR del 30 de noviembre de 2026 (compra ₡440.18, venta
  ₡447.41). El 444.05 queda entre compra y venta.
- **Reproducción:** el desglose se calcula como tokens × tarifa / 1,000,000 por categoría y se
  convierte con el tipo de cambio. La misma fórmula reproduce las cifras de la exportación anterior
  para la ventana de 03:44 a 04:55 UTC (160 peticiones, US\$5.1823 y US\$13.78), así que el método es
  el mismo.

## Consumo y costo de Claude Code

El uso de Claude Code del 4 de diciembre hasta las 05:26 UTC del 5 de diciembre (verificación de los
dos proyectos, arreglo de `tests/paridad.ps1` y correcciones del P1) está declarado en la
[nota del Proyecto 1](nota-tecnica-ia-p1.md), porque esa conversación mezcla los dos proyectos. Aquí
va el resto de la misma conversación, del 5 al 7 de diciembre: la política de redondeo común de
Haskell y Racket, la reparación de las rutas del gate del P2, el bloque Markdown del prompt 18, las
verificaciones de los dos proyectos, las notas técnicas y la exportación de los diagramas del P1.
También mezcla los dos proyectos y se declara completa aquí, sin repetir lo de la nota del P1.

Fuente: los registros locales de Claude Code (un archivo por sesión en `.claude/projects/`); cada
respuesta del modelo trae su consumo y se cuenta una sola vez.

| Concepto | Valor |
|---|---|
| Período (UTC) | 5 dic, 05:26 – 7 dic, 20:10 |
| Peticiones a Claude Opus 5.5 | 135 |
| Tokens de entrada (sin caché) | 302 |
| Tokens en caché (escritura, 1 hora) | 948,030 |
| Tokens en caché (lectura) | 89,319,885 |
| Tokens de salida | 156,677 |
| Subagente de consulta de precios (Claude Haiku 5.5) | 2 peticiones, menos de US\$0.01 |

Costo a precio de lista de la API de Claude Opus 5.5 (US\$ por millón de tokens: entrada 4, escritura de
caché de 1 hora 8, lectura de caché 0.20, salida 20), al tipo de cambio de 444.05:

| Categoría | US\$ | Colones |
|---|---|---|
| Entrada | 0.0012 | ₡0.53 |
| Caché (escritura) | 7.5842 | ₡3,367.76 |
| Caché (lectura) | 17.8640 | ₡7,932.51 |
| Salida | 3.1335 | ₡1,391.43 |
| **Total** | **28.5830** | **₡12,692.28** |

**Costo de Claude Code atribuido (suscripción): ₡405.58** con facturación mensual (₡344.74 con
facturación anual). Con Claude Pro el uso está incluido en el plan; el costo real es la parte de la
suscripción que corresponde a este uso. El plan limita el uso por semana, pero esa semana también
trabajaron otros proyectos en la misma cuenta, así que su porcentaje no se puede atribuir. Se estima
en proporción al costo de lista, con el mismo método de la nota del P1: 12 % de la semana para
US\$17.2730 de lista (4–5 dic), por lo tanto 12 % × 28.5830 / 17.2730 ≈ 19.86 % de una semana; fórmula
precio mensual × (7 / 30.4375 días) × 0.1986 × 444.05. Corta a las 20:10 UTC del 7 de diciembre.

## Justificación del uso de asistentes

Se usaron dos asistentes. **Cursor** (Matias) diseñó, implementó y probó el Proyecto 2; sus
subagentes de exploración leyeron el código del Proyecto 1 sin saturar el contexto principal (no son
un asistente distinto, sino instancias del mismo), y la revisión crítica de solo lectura se hizo en
otro chat de Cursor. **Claude Code** (Diego, Mathias y Andrés, con la misma cuenta) se usó después
para verificar los dos proyectos contra el enunciado oficial y corregir lo que encontró. Cada
integrante trabajó con la suscripción que tenía, y un asistente distinto dio una revisión
independiente del que escribió el código: encontró, por ejemplo, que Haskell y Racket redondeaban
distinto (80.675 daba `80.68` en Haskell y `80.67` en Racket) y que el Test D fallaba en una carpeta
con espacios.

## Qué hizo el asistente y qué hizo el equipo

- El asistente leyó el enunciado oficial y lo comparó con el prompt inicial (documentación
  obligatoria extra y un solo repositorio).
- El asistente escribió el contrato, la función matemática, los tests y el código en Haskell y
  Racket; instaló las herramientas necesarias (GHC y Racket) con aprobación del usuario.
- El equipo definió los requisitos, revisó los resultados contra el Proyecto 1 y decidió las
  alternativas (lenguajes, un solo repositorio, nivel de harness, entrada de tres datos).
- La revisión crítica encontró un error del asistente (un beta inestable aceptado en el modo
  simular, con un aterrizaje falso) y huecos de tests y documentación; se corrigieron y quedaron
  registrados en `docs/harness/LESSONS.md`.
- Claude Code reparó el Test D para rutas con espacios, las rutas del gate tras la reorganización
  del repositorio, y la política de redondeo común (`Formato.hs` / `formato.rkt`) con sus pruebas.
- A pedido del equipo, Claude Code renombró la versión Racket a «Racket Scheme»
  (`proyecto2/racket-scheme`) y escribió una segunda versión en Scheme estándar R7RS
  (`proyecto2/scheme`), traducida de la de Racket y de los diagramas, con sus pruebas y el Test D
  ampliado a los tres programas. Instaló Gauche 0.9.15 para ejecutarla, con aprobación del usuario.
- Todo el código se verificó ejecutándolo: tests rackunit, tests de Haskell y comparación de la
  salida de texto entre ambos lenguajes (Test D). Desde el 4 de diciembre el Proyecto 1 también se
  compila y se ejecuta (`tests/proyecto1.ps1`), y la salida del P2 coincide línea por línea con la de
  la versión en C del P1 en el caso del enunciado y en los casos de redondeo.

## Alcance de esta nota

Cubre el Proyecto 2 y el uso de Claude Code posterior al 5 de diciembre a las 05:26 UTC. La nota del
Proyecto 1 está en [`nota-tecnica-ia-p1.md`](nota-tecnica-ia-p1.md), con el uso de Cursor del P1 y el
de Claude Code hasta ese corte.

## Secuencia de prompts

Ver `docs/prompt-proyecto-2.md` (Proyecto 2) y `docs/prompts-proyecto-1.md` (Proyecto 1).
