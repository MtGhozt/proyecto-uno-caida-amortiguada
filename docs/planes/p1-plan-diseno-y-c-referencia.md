---
name: Diseno y C referencia
overview: Congelar el contrato, redactar el diseño NS modular, implementar C completo como referencia compartida, y preparar un paquete de revisión para el grupo antes de Pascal/Fortran.
todos:
  - id: congelar-contrato
    content: Congelar defaults y notas de integración en docs/algoritmo.md
    status: completed
  - id: borrador-ns
    content: Armar diagramas/borrador NS de main + módulos en docs/nassi-schneiderman/
    status: completed
  - id: c-completo
    content: Implementar C estructurado completo alineado al contrato/NS y probar 80/50/1500
    status: completed
  - id: paquete-revision
    content: Preparar resumen de revisión para el grupo (contrato + NS + C + ejemplo)
    status: completed
isProject: false
---

# Diseño NS + C completo como referencia

## Enfoque elegido

Matias: **diseño (contrato + NS) + implementación C completa**. Ese C es la referencia del equipo. Pascal/Fortran se portan **después** del OK del grupo al diagrama y al contrato — no en paralelo ciego.

Hay cambios locales previos sin terminar en [`docs/algoritmo.md`](docs/algoritmo.md) y [`src/c/main.c`](src/c/main.c). Al ejecutar: **revisarlos contra este plan**; si no calzan con el NS acordado, regenerar limpio desde el contrato (no “seguir parcheando” el intento anterior).

## Flujo

```mermaid
flowchart TD
  contrato[Congelar algoritmo.md] --> ns[Borrador NS modular]
  ns --> cRef[C completo alineado]
  cRef --> pack[Paquete revision grupo]
  pack --> ok{Grupo OK?}
  ok -->|si| ports[Pascal y Fortran]
  ok -->|ajustes| contrato
```

## Paso 1 — Congelar contrato

En [`docs/algoritmo.md`](docs/algoritmo.md):

- Fijar defaults: `g=9.81`, `h=0.1`, `v_meta=20/9`, `tol_v=0.05`, intervalo/iters de bisección, frecuencia de tabla.
- Dejar explícito el sistema acoplado \(v'=f(t,v)\), \(x'=v\) con RK4, e interpolación al cruzar \(x=H\).
- Mantener módulos del contrato (una responsabilidad, paso por parámetros): `leer_entrada`, `peso_total`, `f_velocidad`, `paso_rk4`, `integrar_caida`, `v_analitica`/`x_analitica`, `buscar_beta`, `mostrar_salida`.

## Paso 2 — Diseño NS (entregable de revisión)

En [`docs/nassi-schneiderman/`](docs/nassi-schneiderman/):

- Diagrama/borrador de `main` y de cada módulo listado en el contrato (nombres del README de esa carpeta).
- Formato pragmático primero: descripción estructurada clara o export PNG/SVG si ya tienen herramienta; lo crítico es que el grupo pueda validar **cohesión y coupling** sin mirar C.
- Criterio: si borrás los nombres de lenguaje, el diagrama sigue siendo la plantilla única.

## Paso 3 — C completo (referencia)

En [`src/c/main.c`](src/c/main.c), programación estructurada (no un solo bloque):

- Modo 1: simular con \(\beta\) dado; modo 2: buscar \(\beta\) (bisección) para 8 km/h.
- Entrada: masas + altura (+ \(\beta\) en modo 1).
- Integración hasta el suelo; tabla + \(v_{\mathrm{suelo}}\) en m/s y km/h; en modo 2, \(\beta\) encontrado.
- Verificación opcional vs analítica en la tabla (refuerza el entregable científico).
- Compilar/probar con el caso del enunciado: 80 / 50 / 1500.

## Paso 4 — Paquete para el grupo

Mensaje/PR corto con:

1. Contrato congelado (`algoritmo.md`)
2. Diagramas NS
3. C de referencia + comando de build
4. Una corrida ejemplo (entrada → \(\beta\) o \(v_{\mathrm{suelo}}\))

Pregunta explícita al grupo: ¿OK de módulos y flujo? Sin ese OK, no se congela Pascal/Fortran.

## Fuera de alcance de esta etapa

- Implementar Pascal/Fortran
- Validación cruzada final entre los tres lenguajes
- Asignar nombres en [`docs/equipo.md`](docs/equipo.md) salvo que el grupo ya los tenga
