# Prompts del Proyecto 1

Secuencia de prompts suministrados al asistente en el Proyecto 1. El enunciado la exige: «La secuencia
de prompts suministrados, ya sea para programar o para corregir el resultado de la programación».

## Cómo se armó este archivo

- Los prompts están **textuales**, copiados de los registros de los chats con los asistentes, sin
  corregir ortografía ni muletillas. Gran parte se dictó por voz, por eso suenan hablados.
- Fechas y horas en UTC-6 (Costa Rica).
- Los mensajes marcados **automático** no los escribió el autor: los genera el editor (botón
  «Build» de un plan, o aviso de que terminó una tarea).
- Las respuestas del asistente no se incluyen, solo un renglón de **Resultado** por prompt.
- **Asistentes:** los prompts 1 a 10 son del chat de Cursor de Matias (9 y 10 de noviembre); el
  registro C y el prompt 11 son de Claude Code (Diego). La nota técnica está en
  [`nota-tecnica/nota-tecnica-ia-p1.md`](nota-tecnica/nota-tecnica-ia-p1.md).
- **Por qué faltan prompts:** el enunciado original del P1 (`docs/instrucciones/enunciado.md`, «Condiciones de
  elaboración y entrega») no pedía registrar los prompts; el requisito llegó con el enunciado oficial.
  Para entonces dos sesiones ya no tenían registro: la del scaffold (registro A) y la del 9 de noviembre
  (registro B). En esos casos se describe lo que se hizo, a partir del commit, **sin inventar el texto
  del prompt**. La sesión del 10 de noviembre (registro C) sí se recuperó del registro local de Claude
  Code.
- **Registros A, B y C:** se agregaron después de numerar los prompts 1 a 11; se usan letras para no
  cambiar los números que ya se citan en otros documentos. Van en su lugar cronológico.
- Si alguien del grupo conserva más prompts (con este u otro asistente), debe agregarlos aquí.
- Los prompts del 17 de noviembre, donde se pidió el prompt grande del Proyecto 2, están en
  [`prompt-proyecto-2.md`](prompt-proyecto-2.md) (prompts 1 y 2).

## Índice

| # | Fecha | Tipo | Resumen |
|---|---|---|---|
| A | 7 nov | programar | Scaffold del repositorio con Cursor (Matias); **prompt no conservado** |
| B | 9 nov, antes de las 10:30 | documentar | Conceptos de programación estructurada con Claude Code (Diego); **prompt no conservado** |
| 1 | 9 nov, 19:32 | programar | Revisar el plan y avanzar |
| 2 | 9 nov, 19:35 | corregir | «No» |
| 3 | 9 nov, 19:35 | programar | Planear primero qué hacer |
| 4 | 9 nov, 19:35 | corregir | Aclara: antes de hacer nada |
| 5 | 9 nov, 19:35 | automático | Aviso de tarea terminada |
| 6 | 9 nov, 21:05 | programar | Qué se puede hacer de forma independiente; código base estructurado |
| 7 | 9 nov, 21:15 | decisión | Diseño y C completo |
| 8 | 9 nov, 21:16 | programar | Ejecutar el plan: diseño NS y C completo como referencia |
| 9 | 9 nov, 21:23 | programar | Hacer los otros dos lenguajes y subir todo para que el equipo revise |
| C | 10 nov, 01:25 | revisar | Verificar el proyecto con los criterios de revisión del grupo (Claude Code, Diego) |
| 10 | 10 nov, 19:20 | operar | Traer los cambios (pull) |
| 11 | 4 dic | corregir | Corregir los seis errores confirmados del P1 (Claude Code) |
| 12 | 5 dic | documentar | Preparar las fórmulas matemáticas de `algoritmo.md` para renderizarse en GitHub |
| 13 | 5 dic | documentar | Normalizar las fórmulas matemáticas de los documentos Markdown |

## Registro A — 7 nov 2026 — programar (Cursor, Matias) — prompt no conservado

**El texto del prompt no se conserva.** El chat de Cursor donde se armó el scaffold no está en el
registro local, y en ese momento el enunciado del P1 no pedía guardar los prompts. Lo que sigue
describe el resultado a partir del commit; no es el prompt.

- Commit: `e5b23e2` (7 nov 2026, 18:34), autor Matias, con Cursor como coautor en el mensaje del commit.
- Qué se pidió, en términos generales (reconstruido a partir del resultado, no textual): preparar el
  repositorio del proyecto para el equipo a partir del enunciado en Word.
- Resultado: el enunciado pasado a Markdown (`docs/enunciado.md`) con sus figuras, `README.md`,
  `CONTRIBUTING.md`, `docs/equipo.md`, una primera versión de `docs/algoritmo.md` y de
  `docs/modelo-matematico.md`, el índice de los diagramas NS y esqueletos vacíos de C, Pascal y Fortran.

## Registro B — 9 nov 2026 — documentar (Claude Code, Diego) — prompt no conservado

**El texto del prompt no se conserva.** Según el grupo, Diego usó Claude Code, pero en su computadora no
hay ningún registro de Claude Code anterior al 10 de noviembre. Lo que sigue describe el resultado a
partir del commit; no es el prompt.

- Commit: `d9a45ff` (9 nov 2026, 10:30), autor DiegoBS07.
- Qué se pidió, en términos generales (reconstruido a partir del resultado, no textual): resumir los
  conceptos de programación estructurada vistos en el curso, para usarlos como referencia del diseño.
- Resultado: `docs/ProgramacionEstructurada.md` (modularidad, coupling y binding).

## Prompt 1 — 9 nov 2026, 19:32 — programar

~~~text
Analiza el plan de proyecto [`planes/p1-plan-diseno-y-c-referencia.md`](planes/p1-plan-diseno-y-c-referencia.md) y realiza los cambios necesarios en el repositorio para implementarlo. Asegúrate de que los defaults estén congelados en `docs/algoritmo.md` y que la referencia en C esté escrita antes de proceder con la planificación.
~~~

Resultado: el asistente revisó el plan y empezó a congelar defaults en `docs/algoritmo.md` y a
escribir la referencia en C, antes de que se pidiera planear.

## Prompt 2 — 9 nov 2026, 19:35 — corregir y programar

~~~text
No, no realices cambios en el repositorio todavia. Antes de realizar cambios quiero que planeemos bien lo que vamos a realizar.
~~~

Resultado: el asistente paró y revisó qué había tocado y pasó a modo plan y no hizo más cambios. Quedaron cambios locales previos en `docs/algoritmo.md` y `src/c/main.c`.

## Prompt 3 — 9 nov 2026, 19:35 — automático

~~~text
Briefly inform the user about the task result and perform any follow-up actions (if needed). If there's no follow-ups needed, don't explicitly say that.
~~~

## Prompt 6 — 9 nov 2026, 21:05 — programar

~~~text
Analiza la carpeta Rounge-Kutta-Orden4, el archivo Metodo-Runge-Kutta-Orden4.md posee la implementación del método de Runge-Kutta de orden 4 tomada desde un libro oficial de metodos numericos de mi universidad, las capturas de la fuente original se encuentran en Capturas-Metodo-Runge-Kutta-Orden4.md, sin embargo prefiero que veas el documento Metodo-Runge-Kutta-Orden4.md porque está todo en formato markdown y es más fácil y barato en tokens de analizar, debes basarte en este algoritmo para este proyecto, existe una implementación en código R que sirve como ejemplificación, sin embargo este lenguaje no
será el que se utilizará, se debe utilizar C, Fortran y Pascal. Debe de realizarse con correcta modularidad, desacoplamiento y enlace de funciones, además de que debe de ser estructurado. Se debe poder tener separado las impresiones del cálculo, porque permite cambiar la forma en que se presenta el programa
al usuario sin modificar el cálculo, además de que permite cambiar la forma en que se presenta el programa al usuario sin modificar el cálculo. Se debe de tener un contrato para cada módulo, además de que se debe de tener un diagrama Nassi-Schneiderman para cada módulo.
~~~

Resultado: el asistente dio su opinión (diagrama, revisión del grupo y luego código) y preguntó el
rol y qué tipo de código base se quería.

## Prompt 7 — 9 nov 2026, 21:15 — decisión tomada

~~~text
Me parece la decisión correcta, primero se hace el diseño y la versión en C como referencia, luego se hacen las versiones en Pascal y Fortran. Esto permite que el equipo pueda revisar el diseño y la versión en C antes de hacer las otras dos versiones.
~~~

## Prompt 8 — 9 nov 2026, 21:16 — programar (automático al pulsar Build)

~~~text
Diseño NS + C completo como referencia

Implement the plan as specified, it is attached for your reference. Do NOT edit the plan file itself.

To-do's from the plan have already been created. Do not create them again. Mark them as in_progress as you work, starting with the first one. Don't stop until you have completed all the to-dos.
~~~

El plan que se ejecutó, textual: [`planes/p1-plan-diseno-y-c-referencia.md`](planes/p1-plan-diseno-y-c-referencia.md).

Resultado: contrato con defaults congelados, borradores de los diagramas Nassi-Schneiderman y la
versión en C como referencia.

## Prompt 9 — 9 nov 2026, 21:23 — programar

~~~text
Realiza las versiones en Pascal y Fortran alineadas con la versión en C, asegurando que el comportamiento y los resultados sean equivalentes. Una vez completadas, realiza un commit con el titulo "Implementar caida amortiguada en C, Pascal y Fortran con contrato y borradores NS." y la descripcion "Deja un paquete revisable para que el equipo confirme diseno, modulos y resultados del caso 80/50/1500." y haz push a la rama `main`.
~~~

Resultado: versiones en Pascal y Fortran alineadas con C, commit `2e309ac` y push a `main`.

## Registro C — 10 nov 2026, 01:25 — revisar (Claude Code, Diego)

Recuperado del registro local de Claude Code de Diego (sesión del 10 de noviembre, de 01:17 a 01:43).
Antes hubo un `/effort` que se canceló; no es un prompt.

~~~text
Quiero que verifiques el proyecto presente en la ubicacion ".\proyecto-uno-caida-amortiguada" utilizando las indicaciones en el documento: ".\CriteriosDeRevision\CriteriosDeRevision.md", contiene los datos para la revision del proyecto y su completacion.
~~~

El documento que cita el prompt, con las instrucciones detalladas (escrito por Diego), está copiado
textual en [`planes/p1-criterios-de-revision.md`](planes/p1-criterios-de-revision.md).

Resultado: revisión del diseño contra el enunciado y los criterios, diagramas en Markdown ajustados,
código de Structorizer para cada módulo y los tres programas comentados (funcionalidad, entradas y
salidas). Commit `679ea5c` (10 nov 2026, 01:49). Consumo en la nota técnica.

## Prompt 10 — 10 nov 2026, 19:20 — operar

~~~text
Realiza un pull de los cambios del equipo en el repositorio remoto y actualiza tu copia local. Asegúrate de que tu rama principal esté sincronizada con la rama remota correspondiente.
~~~

Resultado: `main` quedó en `679ea5c` con los cambios del equipo (diagramas Structorizer y código
más comentado).

## Prompt 11 — 4 dic 2026 — corregir (otro asistente: Claude Code)

Se envió a Claude Code (aplicación de escritorio), no a Cursor, desde la cuenta de DiegoBS07.

~~~~text
# Correciones en el proyecto1

## Objetivo

Revisa y corrige los errores confirmados del Proyecto 1 en las implementaciones C, Pascal y Fortran:

- `proyecto-uno-caida-amortiguada/src/c/main.c`
- `proyecto-uno-caida-amortiguada/src/pascal/main.pas`
- `proyecto-uno-caida-amortiguada/src/fortran/main.f90`

Antes de cambiar código, inspecciona las implementaciones y las instrucciones de compilación existentes. Mantén el comportamiento correcto, la programación estructurada y la paridad entre los tres lenguajes. Limita los cambios a los errores descritos y a las pruebas o documentación directamente relacionadas.

> No hagas commits. Los cambios se revisarán y, una vez verificados, se aplicarán manualmente al repositorio.

## Errores confirmados y posibles soluciones

### 1. Fórmula incorrecta en la columna `x_anal`

La función analítica de distancia omite el factor exterior \(W/\beta\) en los términos exponencial y constante. La fórmula que deben implementar las tres versiones es:

$$
x(t)=\frac{W}{\beta}\left(t+\frac{W}{\beta g}e^{-\beta gt/W}-\frac{W}{\beta g}\right).
$$

En el caso del enunciado, el resultado actual se desvía 0.283 m en todas las filas; con \(\beta=50\), se desvía 63.7 m.

**Posibles soluciones:**

- Implementa la fórmula anterior en las funciones `x_analitica` de C, Pascal y Fortran, y actualiza sus comentarios para que describan la misma expresión.
- Comprueba si la misma fórmula incorrecta aparece en el diagrama de Nassi-Schneiderman y en `docs/modelo-matematico.md`; si está dentro del alcance, corrígela allí también para que la documentación y el código coincidan.

### 2. El modo 1 acepta un valor de \(\beta\) que vuelve inestable la integración

Con \(\beta=5000\), las tres versiones imprimen `v_suelo: -6572.416867 m/s`, marcan `[suelo]` y terminan con código 0.

**Posibles soluciones:**

- Opción sencilla: valida el límite conservador de estabilidad que ya usa la búsqueda de \(\beta\), `Z_ESTABLE * W / (g * h)`. Si el valor ingresado supera el límite, informa el error claramente y termina con código distinto de cero, sin presentar resultados como exitosos.
- Alternativa: reduce el paso de integración en función de \(\beta\) para mantener la estabilidad. Si eliges esta opción, aplica la misma política en los tres lenguajes y verifica que no se altere el criterio de llegada al suelo.

Elige una política coherente para los tres programas; no limites silenciosamente \(\beta\) ni aceptes una velocidad de aterrizaje inválida.

### 3. La búsqueda informa un \(\beta\) que nunca evaluó si no hay bracket

Con una altura de 0.2 m, las tres versiones muestran `beta encontrado: 1300.500000`, aunque la búsqueda no evaluó ese valor porque los extremos no encierran la meta.

**Posibles soluciones:**

- Distingue entre “hay bracket” y “se alcanzó la tolerancia”; no presentes un \(\beta\) como encontrado si no hubo bracket ni convergencia.
- Si no hay bracket, informa que la meta no se pudo resolver dentro del intervalo evaluado y termina con error, o devuelve solo el extremo evaluado más cercano como **aproximación**, claramente etiquetada como tal.
- Si se devuelve una aproximación, asegúrate de que corresponda a un valor que realmente se integró; no uses un punto medio sin evaluar.

Para la altura de 0.2 m, la meta de 8 km/h es físicamente inalcanzable: incluso en caída libre, la rapidez máxima es \(\sqrt{2gH}\approx1.98\) m/s, menor que \(8/3.6\approx2.22\) m/s. El mensaje debe dejar claro que no existe solución para esos datos.

### 4. Se solicita el modo antes de los tres datos del problema

Si el profesor ingresa `80` esperando proporcionar primero la masa del paracaidista, el programa interpreta ese dato como modo y responde `Valor invalido: modo`. El Proyecto 2 solicita primero los tres datos.

**Posible solución:**

Solicita primero la masa del paracaidista, la masa de la impedimenta y la altura. Después solicita el modo; pide \(\beta\) solo si se selecciona el modo 1. Conserva los dos modos existentes y aplica el mismo orden en C, Pascal y Fortran.

### 5. Formato y salida de error de Fortran

Fortran omite el cero inicial en valores menores que 1, por ejemplo `.8440 s` y `H = .20 m`. Además, imprime `STOP 1` cuando termina con error.

**Posibles soluciones:**

- Para el cero inicial, sustituye los formatos de ancho cero, como `F0.2` y `F0.4`, por formatos de ancho fijo suficientemente amplios, y comprueba que el resultado incluya `0` antes del separador decimal.
- Conserva el código de salida distinto de cero en los errores. Para suprimir el texto `STOP 1`, utiliza una opción silenciosa compatible con el estándar y el compilador del proyecto; si requiere cambiar el estándar o usar una extensión del compilador, justifica y documenta esa decisión.

### 6. Pascal redondea distinto que C

Pascal imprime `80.125` como `80.13` y `80.675` como `80.68`, mientras que C imprime `80.12` y `80.67`.

**Posible solución:**

Define una política de redondeo común para las tres versiones y aplícala explícitamente al formatear la salida, en lugar de depender de reglas distintas de `Format` y `printf`. Conserva la precisión interna de los cálculos y verifica que `80.125` y `80.675` produzcan el mismo texto en C, Pascal y Fortran.

## Verificación requerida

1. Compila las tres implementaciones con las instrucciones existentes en sus respectivos `README.md`.
2. Prueba los casos reportados: fórmula de `x_anal`, modo 1 con \(\beta=5000\), búsqueda con altura de 0.2 m, orden inicial de los datos, formatos Fortran menores que 1 y los valores de redondeo de Pascal.
3. Comprueba que los errores se informen claramente, que los códigos de salida sean correctos y que ningún resultado inválido se presente como éxito.
4. Verifica que las tres versiones mantengan resultados y comportamiento equivalentes. Informa qué alternativa elegiste para cada posible solución y cualquier limitación que no pudieras resolver.
5. Por ultimo vuelve a realizar una verificación del proyecto uno para confirmar que los errores han sido corregidos y el codigo actual cumpla con los criterios definidos en el enunciado.
~~~~

Resultado: los seis errores corregidos en C, Pascal y Fortran (los archivos están en `proyecto1/`,
no en `src/`): `x_analitica` con la fórmula del enunciado; `beta_hi` como módulo y rechazo de
beta > beta_hi; `buscar_beta` con `hay_bracket` y error "Sin solucion" sin bracket; orden masas,
altura, modo, beta; `formatear_real` como política de redondeo común (valor binario exacto, empate
al par, cero inicial) y Fortran 2018 por `stop 1, quiet=.true.`. Diagramas NS (`.md` y `.nsd`),
`algoritmo.md` y `modelo-matematico.md` actualizados. Nueva prueba `tests/proyecto1.ps1`: 16/16
casos, texto idéntico en los tres. Sin commits.

## Prompt 12 — 5 dic 2026 — documentar

~~~text
[algoritmo.md](file:///c%3A/Users/corde/OneDrive/Documentos/TEC/IV%20Semestre/Lenguajes%20de%20Programaci%C3%B3n/Proyecto/proyecto-uno-caida-amortiguada/docs/algoritmo.md) Analiza el documento [algoritmo.md](file:///c%3A/Users/corde/OneDrive/Documentos/TEC/IV%20Semestre/Lenguajes%20de%20Programaci%C3%B3n/Proyecto/proyecto-uno-caida-amortiguada/docs/algoritmo.md) y las partes que corresponden a formulas matematicas deben estar con $$, u algun otro metodo para que pueda ser reconocido, por ejemplo en github no se muestra la formula matematica, solo algunos visualizadores lo muestran, entonces debe quedar para todos.
~~~

Resultado: los delimitadores matemáticos se ajustaron a los compatibles con GitHub.

## Prompt 13 — 5 dic 2026 — documentar

~~~text
Analiza los documentos mark down, las partes que corresponden a formulas matematicas deben estar con $$, u algun otro metodo para que pueda ser reconocido por la mayoría de visualizadores, por ejemplo en github no se muestra la formula matematica, solo algunos visualizadores lo muestran, entonces debe quedar visible para todos.
~~~

Resultado: los documentos Markdown se ajustaron a delimitadores matemáticos compatibles con GitHub y otros visualizadores comunes.
