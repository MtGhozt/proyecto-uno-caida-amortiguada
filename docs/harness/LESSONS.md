# Lessons

Una entrada por error que costó tiempo: síntoma, causa raíz, fix, guard.

## P1 — `beta_hi = 5000` fijo divergía
Síntoma: la integración daba v ≈ -6572 m/s y un aterrizaje falso a los 0.84 s.
Causa raíz: con m = 130 kg, h·beta·g/W = 3.85, fuera de la zona estable de RK4 explícito
(|hλ| ≲ 2.785).
Fix: `beta_hi = Z_ESTABLE * W / (g * h)` con `Z_ESTABLE = 2` (2600 para W = 1275.3).
Guard: Test C (beta_hi ≈ 2600 y la integración con beta_hi aterriza con v_suelo > 0).

## P1/P2 — La `x(t)` analítica del repo no cumple dx/dt = v
Síntoma: en el primer test A, `x` de RK4 era 0.0427 en t = 0.1 y la "analítica" daba 0.1429.
Causa raíz: `docs/modelo-matematico.md` (y `x_analitica` en C, Pascal y Fortran) escribe
`x = (W/β)t + (W/(βg))e^(-βgt/W) - W/(βg)`: falta el factor W/β en los dos últimos términos.
Su derivada numérica en t = 0.1 es 1.594, no v = 0.794. La forma del PDF oficial,
`x = (W/β)(t + (W/(βg))e^(-βgt/W) - W/(βg))`, sí cumple dx/dt = v. La física (RK4, beta, t_suelo)
no cambia; solo la columna `x_anal` de la tabla y su verificación.
Fix: P2 usa la forma del PDF (`x-analitica` / `xAnalitica`). P1 no se tocó: queda como pendiente
del equipo corregir `docs/modelo-matematico.md` y las tres `x_analitica`.
Guard: test A compara la derivada numérica de `x-analitica` con `v-analitica` (t = 0.1, 1, 10, 100)
y cada fila de la tabla de RK4 contra la analítica.

## P2 — El enunciado oficial pedía Scheme, no Python
Síntoma: el prompt inicial hablaba de Haskell y Python; el PDF oficial dice Haskell y Scheme.
Causa raíz: se trabajó con la especificación antes de tener el enunciado.
Fix: Python fuera de alcance; Racket como dialecto de Scheme (`docs/prompt-proyecto-2.md`).
Guard: leer el PDF en `docs/` antes de fijar lenguajes.

## P1/P2 — La secuencia de prompts se resumió en vez de guardarse textual
Síntoma: `docs/prompt-proyecto-2.md` solo tenía el prompt 1 completo; los demás eran resúmenes, y
el P1 no tenía ningún registro.
Causa raíz: el enunciado exige «la secuencia de prompts suministrados» y nadie la fue guardando.
Fix: recuperar los prompts textuales de los registros de los chats y escribir `docs/prompt-proyecto-2.md`
y `docs/prompts-proyecto-1.md`.
Guard: regla en `AGENTS.md` (agregar los prompts nuevos al terminar cada tarea). Los chats que no
estén en el registro local no se pueden recuperar.

## P2 — `StandardInput` de .NET rompía la paridad (todos los casos "Valor invalido: modo")
Síntoma: `tests/paridad.ps1` fallaba en los 9 casos con "Valor invalido: modo" en ambos programas,
aunque a mano con la misma entrada daban la respuesta correcta.
Causa raíz: con `Process.StandardInput`, en un `powershell -File` hijo la consola es UTF-8 y .NET
Framework antepone un BOM; el programa lee `\xEF\xBB\xBF2` como primer dato. (Los bytes que escribía
el script eran correctos: 50,10,56,48,...)
Fix: `Start-Process -RedirectStandardInput <archivo>` con el archivo escrito en bytes ASCII.
Guard: `tests/paridad.ps1`; nunca usar `StandardInput.Write` para alimentar los programas.

## P2 — Una advertencia que parecía vieja era una carrera entre herramientas
Síntoma: GHC avisaba un `head` que ya había corregido.
Causa raíz: dos ediciones y la compilación se lanzaron en la misma tanda; la compilación leyó el
archivo antes de la segunda edición.
Fix: volver a compilar (limpio).
Guard: compilar y probar en una llamada posterior a las ediciones.

## P2 — El instalador de Racket en winget no coincide con su hash
Síntoma: `winget install Racket.Racket` falla con "Installer hash does not match".
Causa raíz: el manifiesto de winget quedó desactualizado respecto del instalador publicado.
Fix: instalador oficial de racket-lang.org con aprobación explícita del usuario; GHC desde
downloads.haskell.org verificando el `SHA256SUMS` publicado.
Guard: no saltarse la verificación de integridad; verificar con el checksum del propio sitio
cuando exista.
