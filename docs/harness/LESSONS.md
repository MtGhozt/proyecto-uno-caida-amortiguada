# Lessons

Una entrada por error que costó tiempo: síntoma, causa raíz, fix, guard.

## P1 — `beta_hi = 5000` fijo divergía
Síntoma: la integración daba v ≈ -6572 m/s y un aterrizaje falso a los 0.84 s.
Causa raíz: con $m = 130$ kg, $h\beta g/W = 3.85$, fuera de la zona estable de RK4 explícito
($|h\lambda| \lesssim 2.785$).
Fix: $\beta_{hi} = Z_{\mathrm{ESTABLE}} \cdot W / (g \cdot h)$ con $Z_{\mathrm{ESTABLE}} = 2$
(2600 para $W = 1275.3$).
Guard: Test C ($\beta_{hi} \approx 2600$ y la integración con `beta_hi` aterriza con $v_{\mathrm{suelo}} > 0$).

## P2 — El modo 1 aceptaba un beta inestable y reportaba un aterrizaje falso
Síntoma: con `beta = 5000` el programa imprimía `v_suelo: -6572.416867 m/s`, `x_suelo = 171 m`
(H = 1500) y salía con código 0. Lo encontró la revisión crítica.
Causa raíz: el Test C documentaba la inestabilidad como esperada, pero nada impedía que el usuario
diera ese beta: la validación solo pedía `beta > 0`, y `integrarCaida` daba por aterrizado todo
cruce de `x >= H`, aunque el estado recortado viniera de una trayectoria divergente.
Fix: `resolverCaida` rechaza `beta > beta_hi` (`Left`), y un aterrizaje exige `v >= 0`.
Guard: tests en `test-beta-hi.rkt` y `TestMain.hs`, y casos inválidos de `tests/paridad.ps1`.
Regla: un test que *documenta* un comportamiento malo no lo arregla; hay que cerrar el camino.

## P2 — Una "búsqueda sin bracket" devolvía un beta que nunca se evaluó
Síntoma: con altura 0.2 m el programa decía `beta encontrado: 1300.5` con $v_{\mathrm{suelo}} = 0.93$ m/s.
Causa raíz: sin bracket se devolvía el punto medio de `[betaLo, betaHi]`, que no se evaluó.
Fix: `BusquedaBeta` es un tipo suma (`BetaEncontrada`, `BetaAproximada`, `SinBracket`); sin
bracket es un error (`Sin solucion: ...`).
Guard: `buscarBeta ... == SinBracket` y el caso inválido "salto de 0.2 m" de la paridad.

## P2 — Racket redondeaba los empates exactos distinto que C y Haskell
Síntoma: con masa 80.125, Haskell imprimía `80.12` y Racket `80.13`.
Causa raíz: `~r` redondea el empate hacia arriba; `printf` de C y de Haskell dejan el par.
Fix: `real->decimal-string` (redondea el valor binario exacto, empate al par).
Guard: `test-presentacion.rkt`, `TestMain.hs` y el caso `80.125/0.125/1500` de la paridad.
Además, `~r #:min-width` separaba el signo menos (`- 6572.4`): se rellena después de formatear.

## P2 — Un empate exacto en la paridad no prueba la política de redondeo
Síntoma: con 80.675 Haskell imprimía `80.68` y Racket `80.67`; con 1.015, `1.02` frente a `1.01`;
con `-0`, `-0.00` frente a `0.00`. Con `-0.0` los dos imprimían `-0.00`. El Test D pasaba 14/14.
Causa raíz: `printf "%.2f"` de Haskell redondea los dígitos decimales más cortos del `Double`
(80.675 parece un empate) y no su valor binario exacto (80.67499…); el caso 80.125 es un empate
exacto en binario, así que no distinguía las dos reglas. `real->decimal-string` de Racket escribe
`-0.00`, y Racket lee `-0` como el entero 0 pero `-0.0` como el flotante -0.0.
Fix: `formatearReal` (`Formato.hs`) y `formatear-real` (`formato.rkt`): valor exacto como racional
(`toRational` / `inexact->exact`), `round` con empate al par, cero negativo sin signo.
Guard: los 4 casos en `tests/paridad.ps1` con el texto esperado (`Contiene`), no solo la igualdad
entre lenguajes (con `-0.0` los dos estaban mal e iguales); pruebas directas de la función en
`TestMain.hs` y `test-presentacion.rkt`; comparación contra `printf` de C en 100 063 valores.

## P2 — Una paridad que compara solo algunos números no ve el texto
Síntoma: la paridad pasaba con 9 casos mientras ambos programas imprimían el aterrizaje falso.
Causa raíz: comparaba beta, t_suelo, pasos y la última fila, con tolerancias; los casos válidos
nunca cubrían beta inestable.
Fix: comparar el **texto completo** y el código de salida (normalizando CRLF y el nombre del
lenguaje), con casos inválidos que también comparan stdout.

## P2 — Cuatro ediciones y una compilación en la misma tanda
Síntoma: GHC avisó que `pruebasIntegracion` no se usaba, aunque la edición ya estaba hecha.
Causa raíz: la compilación se lanzó en paralelo con la última edición (ya pasó una vez).
Fix: recompilar en una llamada posterior. Edits al mismo archivo en paralelo también se abortan.
Guard: ediciones primero, compilar y probar después; un archivo por tanda de ediciones.

## P1/P2 — La `x(t)` analítica del repo no cumple dx/dt = v
Síntoma: en el primer test A, `x` de RK4 era 0.0427 en t = 0.1 y la "analítica" daba 0.1429.
Causa raíz: `docs/modelo-matematico.md` (y `x_analitica` en C, Pascal y Fortran) escribe
$x = (W/\beta)t + (W/(\beta g))e^{-\beta gt/W} - W/(\beta g)$: falta el factor $W/\beta$ en los dos últimos términos.
Su derivada numérica en $t = 0.1$ es 1.594, no $v = 0.794$. La forma del PDF oficial,
$x = (W/\beta)(t + (W/(\beta g))e^{-\beta gt/W} - W/(\beta g))$, sí cumple $dx/dt = v$. La física (RK4, beta, t_suelo)
no cambia; solo la columna `x_anal` de la tabla y su verificación.
Fix: P2 usa la forma del PDF (`x-analitica` / `xAnalitica`). El 4 de diciembre se corrigieron
también `docs/modelo-matematico.md`, el diagrama NS y las tres `x_analitica` del P1.
Guard: test A compara la derivada numérica de `x-analitica` con `v-analitica` ($t = 0.1, 1, 10, 100$)
y cada fila de la tabla de RK4 contra la analítica; `tests/proyecto1.ps1` hace lo mismo con las
tablas de C, Pascal y Fortran (incluido $\beta = 50$, donde el error era de 63.7 m).

## P1 — Cada lenguaje redondeaba a su manera
Síntoma: con 80.125 y 80.675, C y Fortran imprimían 80.12 y 80.67, Pascal 80.13 y 80.68; Fortran
escribía `.8440` sin cero (formatos `F0.d`) y `STOP 1` al salir con error.
Causa raíz: `printf`, `Format` de Free Pascal y los formatos `F` de gfortran tienen reglas propias.
Fix: `formatear_real`, una sola política en los tres (valor binario exacto, empate al par, cero
inicial), con el producto exacto de Dekker. Fortran pasa a `-std=f2018` por `stop 1, quiet=.true.`.
Al compararla con `printf` en 4.5 millones de valores apareció un error: con 0 decimales el
empate miraba la parte fraccionaria en vez del último dígito entero.
Guard: comparar contra `printf` en valores aleatorios, empates y decimales cortos antes de usar una
rutina de formato propia; `tests/proyecto1.ps1` (casos 80.125, 80.675 y H = 0.5).
Ojo: el `fpc` de 32 bits usa la FPU x87 en precisión extendida; el programa la fija a doble
(`SetPrecisionMode(pmDouble)`) para que Dekker y RK4 redondeen igual que en C.

## P1 — beta = 2600 se rechaza aunque el mensaje dice "<= 2600.00"
Síntoma: con 80 + 50 kg, `beta_hi` vale 2599.9999999999995, no 2600.
Causa raíz: 9.81 * 0.1 = 0.9810000000000001 en punto flotante.
Decisión: se mantiene la comparación exacta `beta <= beta_hi`, igual que el P2; la prueba usa 2599.99.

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

## P2 — El Test D falla entero si la ruta del repo tiene espacios
Síntoma: los 14 casos fallan con `open-input-file: cannot open module file ... C:\...\Lenguajes`
en Racket; Haskell sí corre.
Causa raíz: `Start-Process -ArgumentList` une el arreglo con espacios sin comillas, así que la ruta
de `main.rkt` llega partida. En la máquina de Matias la ruta no tiene espacios.
Fix: `Invoke-Programa` pone comillas a cada argumento con espacios antes de pasarlo a
`-ArgumentList`. Con eso los 14 casos pasan desde una carpeta con espacios.
Guard: el Test D corre en verde desde `...\Lenguajes de Programacion\...`.

## P2 — Una advertencia que parecía vieja era una carrera entre herramientas
Síntoma: GHC avisaba un `head` que ya había corregido.
Causa raíz: dos ediciones y la compilación se lanzaron en la misma tanda; la compilación leyó el
archivo antes de la segunda edición.
Fix: volver a compilar (limpio).
Guard: compilar y probar en una llamada posterior a las ediciones.

## P1 — `gcc` del PATH no compila C, y a MSYS2 le faltaban archivos en disco
Síntoma: `gcc -std=c11` moría con "cannot execute 'cc1'", y `gfortran` con "cannot find -lgcc" y
"cannot find -ladvapi32".
Causa raíz: el `gcc` del PATH es el de Free Pascal (2.95), sin `cc1`. El `gcc` real es
`C:\msys64\mingw64\bin\gcc.exe`, pero la instalación de MSYS2 tenía los paquetes
`mingw-w64-x86_64-gcc` y `mingw-w64-x86_64-crt-git` marcados como instalados mientras sus archivos
(`gcc.exe`, `libgcc.a`, `libadvapi32.a`) no estaban en disco. Las librerías de Windows sí estaban
completas en el entorno `ucrt64`.
Fix: `pacman -S --noconfirm mingw-w64-x86_64-gcc mingw-w64-x86_64-gcc-fortran mingw-w64-x86_64-crt-git`
(reinstala y repone los archivos). Compilar C con `C:\msys64\mingw64\bin\gcc.exe`, no con el `gcc`
del PATH.
Guard: verificar `gcc --version` (tiene que decir MSYS2, no 2.95) antes de compilar el Proyecto 1.

## P2 — El instalador de Racket en winget no coincide con su hash
Síntoma: `winget install Racket.Racket` falla con "Installer hash does not match".
Causa raíz: el manifiesto de winget quedó desactualizado respecto del instalador publicado.
Fix: instalador oficial de racket-lang.org con aprobación explícita del usuario; GHC desde
downloads.haskell.org verificando el `SHA256SUMS` publicado.
Guard: no saltarse la verificación de integridad; verificar con el checksum del propio sitio
cuando exista.

## P2 — En Gauche, `exact` de un flotante no da su valor binario exacto
Síntoma: al pasar `formatear-real` a R7RS con `(round (* (exact x) escala))`, 80.675 daba `80.68`
en Gauche y `80.67` en Racket, Haskell y el P1.
Causa raíz: R7RS no obliga a que `exact` devuelva el valor binario exacto. Gauche devuelve el
racional más simple dentro de la precisión del flotante: `(exact 80.675)` = `3227/40`, mientras el
flotante vale 80.67499...; `(exact 0.1)` = `1/10`. Racket (`inexact->exact`) y Haskell
(`toRational`) dan el valor exacto.
Fix: `flotante->exacto` en `proyecto2/scheme/caida/formato.sld`: multiplica (o divide) el flotante
por 2, que es exacto, hasta que es un entero menor que 2^53, y solo entonces usa `exact`.
Guard: `tests/scheme/pruebas.scm` compara `flotante->exacto` de 80.675, 0.1, 1e20 y 2^60 contra el
valor que da Racket, y el Test D incluye 80.675 y 1.015.

## P2 — Gauche se instala sin permisos de administrador
Síntoma: el `.msi` de Gauche instala para todo el sistema.
Fix: extraerlo con `msiexec /a <msi> /qn TARGETDIR=%USERPROFILE%\Gauche` (instalación
administrativa: solo copia los archivos). La firma `.asc` se verificó con `gpg` contra la llave de
Shiro Kawai (B156 37B1 D597 2758 634E 8B7A 029E B124 FDDC 5F0F).
Guard: `gosh -V` debe decir `(languages scheme r5rs r7rs)`.

## P2 — `.gitignore` escondía la carpeta `proyecto2/scheme/caida/`
Síntoma: las pruebas pasaban, pero `git status` no mostraba las bibliotecas `caida/*.sld`.
Causa raíz: la regla `caida` del `.gitignore` (para el ejecutable del P1) también ignora cualquier
carpeta llamada `caida`, y R7RS exige que la biblioteca `(caida nucleo)` esté en `caida/nucleo.sld`.
Fix: excepción `!proyecto2/scheme/caida/` justo después de la regla.
Guard: tras crear archivos nuevos, `git status --untracked-files=all` y `git check-ignore -v`.
