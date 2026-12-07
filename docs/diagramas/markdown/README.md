# Diagramas Nassi-Shneiderman

Diagramas del algoritmo **sin especificar lenguaje**: son la plantilla única para C, Pascal y Fortran. Hay **un diagrama por módulo** de [`../algoritmo.md`](../../algoritmo.md) y cada programa tiene un procedimiento/función por diagrama, con el mismo nombre y parámetros.

Cada módulo está en tres formatos con **el mismo contenido**, en `docs/diagramas/`:

- `<módulo>.png` y [`diagramas-ns.pdf`](../diagramas-ns.pdf): el diagrama dibujado, para ver o presentar.
- `markdown/ns-*.md` (esta carpeta): el diagrama en texto, con entradas, salidas y llamadas.
- `structorizer/*.nsd`: código de [Structorizer](https://structorizer.fisch.lu) (abrir con *Archivo → Abrir*).

| Módulo | Imagen | Texto | Structorizer |
|--------|--------|-------|--------------|
| Constantes y registros | [`tipos_y_constantes.png`](../tipos_y_constantes.png) | — (ver `algoritmo.md`) | [`tipos_y_constantes.nsd`](../structorizer/tipos_y_constantes.nsd) |
| Programa principal | [`main.png`](../main.png) | [`ns-main.md`](ns-main.md) | [`main.nsd`](../structorizer/main.nsd) |
| `leer_entrada` | [`leer_entrada.png`](../leer_entrada.png) | [`ns-leer-entrada.md`](ns-leer-entrada.md) | [`leer_entrada.nsd`](../structorizer/leer_entrada.nsd) |
| `peso_total` | [`peso_total.png`](../peso_total.png) | [`ns-peso-total.md`](ns-peso-total.md) | [`peso_total.nsd`](../structorizer/peso_total.nsd) |
| `f_velocidad` | [`f_velocidad.png`](../f_velocidad.png) | [`ns-f-velocidad.md`](ns-f-velocidad.md) | [`f_velocidad.nsd`](../structorizer/f_velocidad.nsd) |
| `paso_rk4` | [`paso_rk4.png`](../paso_rk4.png) | [`ns-paso-rk4.md`](ns-paso-rk4.md) | [`paso_rk4.nsd`](../structorizer/paso_rk4.nsd) |
| `registrar_fila` | [`registrar_fila.png`](../registrar_fila.png) | [`ns-registrar-fila.md`](ns-registrar-fila.md) | [`registrar_fila.nsd`](../structorizer/registrar_fila.nsd) |
| `integrar_caida` | [`integrar_caida.png`](../integrar_caida.png) | [`ns-integrar-caida.md`](ns-integrar-caida.md) | [`integrar_caida.nsd`](../structorizer/integrar_caida.nsd) |
| `beta_hi` | [`beta_hi.png`](../beta_hi.png) | [`ns-beta-hi.md`](ns-beta-hi.md) | [`beta_hi.nsd`](../structorizer/beta_hi.nsd) |
| `buscar_beta` | [`buscar_beta.png`](../buscar_beta.png) | [`ns-buscar-beta.md`](ns-buscar-beta.md) | [`buscar_beta.nsd`](../structorizer/buscar_beta.nsd) |
| `v_analitica` | [`v_analitica.png`](../v_analitica.png) | [`ns-v-analitica.md`](ns-v-analitica.md) | [`v_analitica.nsd`](../structorizer/v_analitica.nsd) |
| `x_analitica` | [`x_analitica.png`](../x_analitica.png) | [`ns-x-analitica.md`](ns-x-analitica.md) | [`x_analitica.nsd`](../structorizer/x_analitica.nsd) |
| `formatear_real` | [`formatear_real.png`](../formatear_real.png) | [`ns-formatear-real.md`](ns-formatear-real.md) | [`formatear_real.nsd`](../structorizer/formatear_real.nsd) |
| `mostrar_tabla` | [`mostrar_tabla.png`](../mostrar_tabla.png) | [`ns-mostrar-tabla.md`](ns-mostrar-tabla.md) | [`mostrar_tabla.nsd`](../structorizer/mostrar_tabla.nsd) |
| `mostrar_salida` | [`mostrar_salida.png`](../mostrar_salida.png) | [`ns-mostrar-salida.md`](ns-mostrar-salida.md) | [`mostrar_salida.nsd`](../structorizer/mostrar_salida.nsd) |

## Autoría

El diseño de los diagramas lo hicieron los integrantes del grupo: Diego, Matias, Andres y Mathias. Los asistentes de programación ayudaron a escribirlos (los `ns-*.md` con Cursor y los `.nsd` de Structorizer con Claude Code) y el grupo los revisó; detalle en [`../nota-tecnica/nota-tecnica-ia-p1.md`](../../nota-tecnica/nota-tecnica-ia-p1.md).

## Convenciones

- `←` / `<-` asignación; `LEER` entrada; `ESCRIBIR` salida; `devolver` valor de una función (sólo como **última** instrucción).
- `MIENTRAS cond` repite mientras `cond` sea verdadera; `PARA k ← a HASTA b` ciclo con contador.
- Selección: triángulo con la condición, rama **V** (verdadero) a la izquierda y **F** a la derecha; `∅` = rama vacía.
- Parámetros de salida: se indican como “por referencia” en la tabla de cada diagrama (en C son punteros, en Pascal `var`, en Fortran `intent(out)`/`intent(inout)`).
- **Programación estructurada estricta**: sólo secuencia, selección e iteración; una entrada y una salida por módulo (sin `return`/`exit`/`break` intermedios).
- Los archivos `.nsd` declaran las palabras clave en español (`mientras`, `para … hasta`, `LEER`, `ESCRIBIR`, `devolver`) en sus atributos de raíz; los subprogramas incluyen `tipos_y_constantes`.

## Exportación para la entrega

Los 15 diagramas ya exportados están en `docs/diagramas/`:
