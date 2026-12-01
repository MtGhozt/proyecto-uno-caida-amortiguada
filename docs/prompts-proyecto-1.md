# Prompts del Proyecto 1

Secuencia de prompts suministrados al asistente en el Proyecto 1. El enunciado la exige: «La secuencia
de prompts suministrados, ya sea para programar o para corregir el resultado de la programación».

## Cómo se armó este archivo

- Los prompts están **textuales**, copiados del registro del chat con el asistente, sin corregir
  ortografía ni muletillas. Gran parte se dictó por voz, por eso suenan hablados.
- Fechas y horas en UTC-6 (Costa Rica).
- Los mensajes marcados **automático** no los escribió el autor: los genera el editor (botón
  «Build» de un plan, o aviso de que terminó una tarea).
- Las respuestas del asistente no se incluyen, solo un renglón de **Resultado** por prompt.
- **Alcance:** solo el chat del 9 al 10 de noviembre que se conserva. El chat donde se creó el plan
  inicial del P1 y cualquier otro chat que no esté en el registro local no se pudieron recuperar. Si
  alguien del grupo conserva más prompts (con este u otro asistente), debe agregarlos aquí.
- **Pendiente del grupo:** los prompts con los que se armó el scaffold inicial (commit `e5b23e2`) y
  los de DiegoBS07 (commits `d9a45ff` y `679ea5c`) no están en el registro local. Los aporta el grupo.
- Los prompts del 17 de noviembre, donde se pidió el prompt grande del Proyecto 2, están en
  [`prompt-proyecto-2.md`](prompt-proyecto-2.md) (prompts 1 y 2).

## Índice

| # | Fecha | Tipo | Resumen |
|---|---|---|---|
| 1 | 9 nov, 19:32 | programar | Revisar el plan y avanzar |
| 2 | 9 nov, 19:35 | corregir | «No» |
| 3 | 9 nov, 19:35 | programar | Planear primero qué hacer |
| 4 | 9 nov, 19:35 | corregir | Aclara: antes de hacer nada |
| 5 | 9 nov, 19:35 | automático | Aviso de tarea terminada |
| 6 | 9 nov, 21:05 | programar | Qué se puede hacer de forma independiente; código base estructurado |
| 7 | 9 nov, 21:15 | decisión | Diseño y C completo |
| 8 | 9 nov, 21:16 | programar | Ejecutar el plan: diseño NS y C completo como referencia |
| 9 | 9 nov, 21:23 | programar | Hacer los otros dos lenguajes y subir todo para que el equipo revise |
| 10 | 10 nov, 19:20 | operar | Traer los cambios (pull) |

## Prompt 1 — 9 nov 2026, 19:32 — programar

~~~text
Mira el plan y avancemos algo
~~~

Resultado: el asistente revisó el plan y empezó a congelar defaults en `docs/algoritmo.md` y a
escribir la referencia en C, antes de que se pidiera planear.

## Prompt 2 — 9 nov 2026, 19:35 — corregir

~~~text
No
~~~

Resultado: el asistente paró y revisó qué había tocado.

## Prompt 3 — 9 nov 2026, 19:35 — programar

~~~text
Planeemos primero qeu ahcer
~~~

## Prompt 4 — 9 nov 2026, 19:35 — corregir

~~~text
antes de hacer nada
~~~

Resultado: el asistente pasó a modo plan y no hizo más cambios. Quedaron cambios locales previos en
`docs/algoritmo.md` y `src/c/main.c`.

## Prompt 5 — 9 nov 2026, 19:35 — automático

~~~text
Briefly inform the user about the task result and perform any follow-up actions (if needed). If there's no follow-ups needed, don't explicitly say that.
~~~

## Prompt 6 — 9 nov 2026, 21:05 — programar

~~~text
Okey, ¿qué sería como lo más independiente que podemos hacer, nosotros? Eh, por lo menos, ¿tú ya sabes como qué sería la, la manera de aplicar esto en código? Porque si ya sabes podríamos como definir un código base en el cual se basarían todos. El profe nos pide que sea programación estructurada, si no me equivoco, o sea, que no sea como todo el mismo bloque. Ni nada así, que esté bien subdividido, los trabajos y todo eso. Eh, si sabes cómo hacerlo y todo, y podríamos como hacer un modelo, maybe, no sé si lo pide. El diagrama exacto. Y como hacer parte de, bueno, ya teníamos como una división, si no me equivoco, como agarrar el que tiene que hacer el diagrama y eso para mandarlo a revisar a nuestros compañeros. Y basado en ese diagrama hacer un código y, okey, decir como, okey, el diagrama es este, el que hice fue este, el código generado en ese lenguaje es este. Em Y di, eso lo charlamos con el grupo a ver qué opinan y todo eso, no sé qué, qué opinas, qué, qué prefieres. No digas sí, ya, eso está perfecto, ni nada así, simplemente como, ¿qué opinas y qué?
~~~

Resultado: el asistente dio su opinión (diagrama, revisión del grupo y luego código) y preguntó el
rol y qué tipo de código base se quería.

## Prompt 7 — 9 nov 2026, 21:15 — decisión

~~~text
disenno y C
C completo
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
hazle a los 2 mas y pusheamos todo para que el equipo revise y confirme todo
~~~

Resultado: versiones en Pascal y Fortran alineadas con C, commit `2e309ac` y push a `main`.

## Prompt 10 — 10 nov 2026, 19:20 — operar

~~~text
pulea todo
~~~

Resultado: `main` quedó en `679ea5c` con los cambios del equipo (diagramas Structorizer y código
más comentado).
