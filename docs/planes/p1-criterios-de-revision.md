<!--
Copia textual del documento `CriteriosDeRevision/CriteriosDeRevision.md` (fuera del repositorio,
última modificación: 10 nov 2026, 01:08), escrito por Diego. Es la instrucción que recibió Claude Code
en el registro C de `docs/prompts-proyecto-1.md`: el prompt pedía verificar el proyecto «utilizando las
indicaciones en el documento». Las rutas `../proyecto-uno-caida-amortiguada/` son relativas a la carpeta
donde estaba el documento. Se copia sin corregir la ortografía.
-->

# Critertios De revision para asegurar la calidad del proyecto
**Objetivo:** Asegurar que el proyecto cumpla con los criterios de calidad y consistencia establecidos.

## Instrucciones del proyecto Desarrollado

**Verificar**: las instrucciones del proyecto se encuentran en la ubicacion `../proyecto-uno-caida-amortiguada/docs/enunciado.md` estas corrsponden a la version en markdown del enunciado original. El enunciado original se encuentra en la ubicacion `../proyecto-uno-caida-amortiguada/docs/original/` y es un archivo de Word con extension `.docx`. Esta revision se realiza para asegurar que se sepa el contexto de desarrollo del proyecto.

## Apartado de diseño del algoritmo

**Verificar**: Corresponde al diseño para la solucion del problema, haciendo uso de diagramas Nassi-Shneiderman se encuentran en la ubicacion `../proyecto-uno-caida-amortiguada/docs/nassi-schneiderman/`. Debes verificar la consistencia de los diagrmas. El diseño del algoritmo basado en Runge-Kutta de 4to orden (RK4) para la simulacion de la caida amortiguada del paracaidista. El diseño del algoritmo se encuentra en la ubicacion `../proyecto-uno-caida-amortiguada/docs/algoritmo.md` y contiene informacion acerca de la entrada, salida, modulos y notas de diseño del algoritmo. Este documento es una referencia para el desarrollo del codigo del proyecto, quiero que verifiques que el diseño del algoritmo presente en este documento sea consistente con el enunciado del proyecto y que cumpla con los criterios de calidad establecidos, ademas que los diagramas de Nassi-Schneiderman sean consistentes con el diseño del algoritmo.

**Forma de proceder en caso de que el diseño del algoritmo no cumpla con los criterios de calidad establecidos**: Se debe realizar una revision del diseño del algoritmo y realizar las correcciones necesarias para que cumpla con los criterios de calidad establecidos. Una vez realizadas las correcciones, se debe volver a verificar el diseño del algoritmo.

**Cuales son estos criterios de calidad?**

- Diagramas de Nassi-Schneiderman elaborados con el diseño del algoritmo, sin especificar lenguaje. **Se supone que el Diagrama es la plantilla para llevar a cabo todos los programas.** 
- Es obligatorio que el algoritmo esté bien estructurado:
   - Se pondrá especial énfasis en el coupling y binding del diseño.
   El algoritmo deberá aceptar tres parámetros del usuario: peso del paracaidista, peso de la impedimenta, y altura de salto.

**Verificar**: el documento que contiene informacion acerca de `../proyecto-uno-caida-amortiguada/docs/ProgramacionEstructurada.md` contiene informacion acerca de la programacion estructurada. Este documento es una referencia para el proyecto y debe ser consultado para asegurar que se sigan las buenas practicas de programacion. Verificar la modularizacion del codigo en los distintos lenguajes de programacion solicitados por el profesor: `C`, `Pascal` y `Fortran`.

**Para finalizar esta seccion:** Utiliza los diagramas de Nassi-Schneiderman ya existentes (Y arreglados anteriormente en el inicio de la seccion) en los distintos documentos `.md` presentes en la ubicacion `../proyecto-uno-caida-amortiguada/docs/nassi-schneiderman/` y que correspondan a los modulos del algoritmo, y haz para cada uno de los modulos del algoritmo un diagrama de Nassi-Schneiderman en codigo de `Structorizer`.

## Apartado de Codigo (C, Pascal, Fortran)

**Una vez el diseño sea completamente verificado y se cumplan los criterios de calidad**, se procede a la verificacion de los codigos desarrollados, que cada uno sea consistente con el diseño del algoritmo creado a partir de los diagramas de Nassi-Schneiderman. Codigo comprensible y bien documentado, con comentarios que indiquen claramente lo siguiente:
- Funcionalidad del modulo.
- Parametros de entrada.
- Parametros de salida.

## Es posible solucionar la pregunta de investigacion del proyecto?

La pregunta de investigacion del proyecto corresponde a la siguiente: 

`Mediante el uso de los programas, de manera experimental, encuentre el valor de proporción de la resistencia del paracaídas tal que, desde una altura de 1 500 m, una persona de 80kg de peso con un equipamiento de 50 kg, llegue al suelo a una velocidad de aproximadamente 8km/hora. El valor deberá ser encontrado por el algoritmo.`

**Verifique si los algoritmos desarrollados en los distintos lenguajes de programacion cumplen con la pregunta de investigacion del proyecto.**
