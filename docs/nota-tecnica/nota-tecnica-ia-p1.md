# Nota técnica: asistentes de programación (Proyecto 1)

Documento exigido por el enunciado oficial para el Proyecto 1: nombre de la IA usada como asistente
de programación, condición de uso (libre o suscripción), desglose de tokens y costo en colones, y
justificación del uso de asistentes diferentes. La nota del Proyecto 2 está en
[`nota-tecnica-ia.md`](nota-tecnica-ia.md). Los datos que el grupo todavía debe aportar están
marcados **pendiente**.

## Asistentes usados

| Campo | Cursor | Claude Code |
|---|---|---|
| Quién lo usó | Matias | Diego |
| Producto | Cursor (agente de código integrado al editor) | Claude Code (asistente de Anthropic; aplicación de escritorio) |
| Modelo | Auto (selección automática de Cursor); modos Plan y Agent | Claude Opus 5.5 (`claude-opus-5-5`), según los registros locales |
| Condición de uso | Suscripción: plan Cursor Premium, US$30 al mes (ver la nota del P2) | Suscripción: plan Claude Pro (así figura en la aplicación el 4 de diciembre de 2026) |
| Precio del plan en colones | ₡13 321.50 (US$30 × 444.05) | ₡8 881.00 (US$20 al mes, facturación mensual) o ₡7 548.85 (US$17 al mes, facturación anual), sin impuestos|
| Cuándo | 7 de noviembre (scaffold) y 9 a 10 de noviembre (diseño y las tres versiones) | 9 y 10 de noviembre (revisión, Structorizer, comentarios) y 4 de diciembre (verificación y correcciones) |

## Qué hizo el equipo y qué hicieron los asistentes

- **Diseño de los diagramas Nassi-Shneiderman:** lo hicieron los integrantes del grupo, Diego,
  Matias, Andres y Mathias. Los asistentes ayudaron a escribirlos: los borradores en texto
  (`docs/diagramas/ns-*.md`) se generaron con Cursor y su versión en código de Structorizer
  (`structorizer/*.nsd`) con Claude Code, y el grupo los revisó y corrigió.
- **El equipo** definió los requisitos, el reparto de trabajo, los criterios de revisión
  ([`planes/p1-criterios-de-revision.md`](../planes/p1-criterios-de-revision.md), escrito por Diego) y
  revisó los resultados.
- **Cursor** (Matias) armó el scaffold del repositorio (enunciado en Markdown, documentos y
  esqueletos), congeló el contrato (`docs/algoritmo.md`), escribió la versión en C como referencia y
  después las de Pascal y Fortran (commits `e5b23e2` y `2e309ac`).
- **Claude Code** (Diego):
  - 10 de noviembre: revisó el proyecto contra los criterios de revisión, ajustó los diagramas en
    Markdown, generó el código de Structorizer y comentó cada módulo de los tres programas (funcionalidad,
    entradas y salidas) (commit `679ea5c`).
  - 4 de diciembre: verificó el P1 y el P2 contra el enunciado oficial, instaló los compiladores,
    ejecutó los tres programas y corrigió seis errores confirmados (la `x(t)` analítica, el beta inestable
    en modo 1, el beta no evaluado sin bracket, el orden de entrada, el formato de Fortran y el redondeo
    distinto entre lenguajes), con la prueba `tests/proyecto1.ps1`.

## Justificación del uso de dos asistentes

Cada integrante trabajó con el asistente de su propia suscripción: Matias con Cursor y Diego con
Claude Code. Además, usar un asistente distinto para revisar dio una segunda lectura independiente: el
chat que escribió el código no fue el mismo que lo revisó contra los criterios del grupo y contra el
enunciado. La revisión del 4 de diciembre ejecutó los tres programas, confirmó errores del P1 que
seguían sin corregir (la `x(t)` analítica sin el factor W/β y el aterrizaje falso con un beta
inestable, que ya se habían visto al hacer el P2) y encontró otros nuevos (Fortran sin el cero inicial
y Pascal redondeando distinto que C).

## Consumo y costo

### Cursor (Matias)

**Pendiente.** Se obtiene igual que en la nota del P2: Matias exporta el uso de Cursor (CSV) de los
días 7, 9 y 10 de noviembre de 2026 y se separan las peticiones de los chats del P1. Hasta entonces, el
único costo conocido es el del plan (₡13 321.50 al mes), compartido con el P2 y con otros proyectos de
la misma cuenta.

### Claude Code (Diego, Mathias y Andrés)

Fuente: los registros locales de Claude Code de la computadora de Diego (un archivo por sesión en
`.claude/projects/`). Cada respuesta del modelo trae su consumo de tokens; se cuenta una sola vez aunque
aparezca en varios archivos (una conversación retomada copia lo anterior).

| Concepto | Sesión del 10 nov | Conversación del 4–5 dic |
|---|---|---|
| Período (UTC) | 10 nov, 07:17 – 07:43 | 4 dic, 20:11 – 5 dic, 05:26 |
| Peticiones al modelo | 41 | 131 |
| Tokens de entrada (sin caché) | 84 | 274 |
| Tokens en caché (escritura, 1 hora) | 145,381 | 701,111 |
| Tokens en caché (lectura) | 5,266,766 | 37,895,724 |
| Tokens de salida | 78,963 | 204,196 |

Costo a precio de lista de la API de Claude Opus 5.5 (US$ por millón de tokens: entrada 4, escritura de
caché de 1 hora 8, lectura de caché 0.20, salida 20), al tipo de cambio de 444.05 colones por dólar:

| Categoría | 10 nov (US$) | 10 nov (₡) | 4–5 dic (US$) | 4–5 dic (₡) |
|---|---|---|---|---|
| Entrada | 0.0003 | 0.15 | 0.0011 | 0.49 |
| Caché (escritura) | 1.1630 | 516.45 | 5.6089 | 2,490.63 |
| Caché (lectura) | 1.0534 | 467.74 | 7.5791 | 3,365.52 |
| Salida | 1.5793 | 701.27 | 4.0839 | 1,813.46 |
| **Total** | **3.7960** | **₡1,685.61** | **17.2730** | **₡7,670.10** |

### Costo de Claude Code atribuido al P1

**Costo de Claude Code atribuido al P1: ₡304.34** con facturación mensual (₡258.69 con facturación
anual). A precio de lista de la API, el mismo consumo valdría ₡9,524.27.

| Sesión | Origen | Fracción del límite semanal | Suscripción, mensual (US$20) | Suscripción, anual (US$17) | Precio de lista |
|---|---|---|---|---|---|
| 9 nov (`d9a45ff`) | estimado | ≈ 0.26 % | ₡5.39 | ₡4.58 | ₡168.56 |
| 10 nov (`679ea5c`) | medido (tokens) | ≈ 2.6 % | ₡53.86 | ₡45.78 | ₡1,685.61 |
| 4–5 dic (correcciones finales) | medido | 12 % | ₡245.09 | ₡208.33 | ₡7,670.10 |
| **Total** | | | **₡304.34** | **₡258.69** | **₡9,524.27** |

Método: el costo de la suscripción se reparte según el uso del límite semanal del plan Pro, con la
fórmula precio mensual × (7 / 30.4375 días) × fracción de la semana × 444.05. Precios del plan
publicados en `claude.com/pricing` (consultado el 5 de diciembre de 2026), sin impuestos.

- **4–5 dic:** la aplicación de Claude Code marcaba, el 5 de diciembre a las 05:55 UTC, el 12 % del límite semanal usado en la semana del 2 al 9 de diciembre. Ese porcentaje incluye también otros proyectos de la cuenta en esa semana, así que la cifra es una cota alta.
- **10 nov:** de esa semana no queda el porcentaje del plan; se calcula en proporción a su costo por tokens medido (3.7960 / 17.2730 × 12 %).
- **9 nov:** Se estima como una décima parte de la sesión del 10 de noviembre, porque produjo un solo documento de 11 líneas (`docs/ProgramacionEstructurada.md`) frente a la revisión completa, los diagramas de Structorizer y los comentarios del 10 de noviembre.

### Notas

- **Costo real y precio de lista:** lo que el enunciado llama «el costo que representó» es la
  suscripción. Con Claude Pro el uso está incluido en el plan; el precio de lista de las tablas de
  tokens es lo que costaría el mismo consumo pagado por tokens, y se da como referencia.
- **Alcance de la conversación del 4–5 dic:** incluye trabajo de los dos proyectos (la revisión de P1 y
  P2, el arreglo de `tests/paridad.ps1` del P2 y las correcciones del P1). No se puede separar por
  proyecto con precisión, así que se declara completa aquí. Corta a las 05:26 UTC del 5 de diciembre;
  lo posterior no está incluido.
- **Sesión del 9 de noviembre:** según el grupo, el commit `d9a45ff` también se hizo con Claude Code,
  pero en esa computadora no hay ningún registro de Claude Code anterior al 10 de noviembre. Por eso
  su fila es estimada y no tiene desglose de tokens.
- **Precios:** tabla de modelos de la referencia oficial de la API de Claude (copia del 3 de noviembre
  de 2026, consultada el 4 de diciembre). La escritura de caché se cobra a 2 veces la entrada por ser de
  1 hora; los registros no muestran escrituras de 5 minutos.
- **Tipo de cambio:** 444.05 colones por dólar, el mismo de la nota del P2 (dado por Matias el 30 de
  noviembre de 2026); fuente y fecha oficiales **pendiente**.
- **Reproducción:** tokens × tarifa / 1,000,000 por categoría, convertido con el tipo de cambio.

## Secuencia de prompts

Ver [`prompts-proyecto-1.md`](../prompts-proyecto-1.md). El enunciado original del Proyecto 1
(`docs/instrucciones/enunciado.md`, sección «Condiciones de elaboración y entrega») no pedía registrar
los prompts ni escribir esta nota; el requisito llegó con el enunciado oficial
(`docs/instrucciones/Proyectos_Proyecto_2026-2-1.pdf`).
Por eso dos de los registros del P1 no tienen el texto original y se describen sin inventarlo.
