# Pruebas del Proyecto 1: compila C, Pascal y Fortran con los comandos de sus README, los
# ejecuta con la misma entrada y comprueba:
#   - la paridad: los tres dan el mismo texto, el mismo stderr y el mismo codigo de salida;
#   - la columna analitica (v_anal, x_anal) contra RK4 en cada fila de la tabla;
#   - que beta > beta_hi se rechace y que una busqueda sin bracket sea un error;
#   - el orden de entrada (masas, altura, modo, beta), los ceros iniciales y el redondeo.
# Uso (desde la raiz del repo):
#   powershell -ExecutionPolicy Bypass -File tests/proyecto1.ps1
# Solo ASCII: Windows PowerShell 5.1 lee los .ps1 sin BOM como ANSI.

$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot

# --- herramientas: se anteponen al PATH las rutas habituales de Free Pascal y MSYS2.
# La carpeta de Free Pascal trae su propio gcc (2.95, sin cc1): MSYS2 se antepone despues para
# que su gcc gane (ver LESSONS). MSYS2 tambien aporta las DLL que necesita el ejecutable Fortran.
$rutasDeRespaldo = @('C:\FPC\3.2.2\bin\i386-win32', 'C:\msys64\mingw64\bin', 'C:\msys64\ucrt64\bin')
foreach ($ruta in $rutasDeRespaldo) {
    if (Test-Path $ruta) { $env:Path = "$ruta;$env:Path" }
}
foreach ($herramienta in 'gcc', 'gfortran', 'fpc') {
    if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) {
        Write-Error "No se encontro '$herramienta' (ver docs/harness/TESTING.md)"
    }
}

# --- compilar en una carpeta temporal con los comandos de los README ----------------------
$tmp = Join-Path $env:TEMP 'caida-proyecto1'
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
$compilaciones = [ordered]@{
    C       = @{ Fuente = 'proyecto1\c\main.c';         Exe = 'caida.exe'; Comando = { & gcc -std=c11 -Wall -Wextra -O2 -o caida.exe main.c -lm 2>&1 } }
    Pascal  = @{ Fuente = 'proyecto1\pascal\main.pas';  Exe = 'main.exe';  Comando = { & fpc -O2 main.pas 2>&1 } }
    Fortran = @{ Fuente = 'proyecto1\fortran\main.f90'; Exe = 'caida.exe'; Comando = { & gfortran -std=f2018 -Wall -O2 -o caida.exe main.f90 2>&1 } }
}
$exes = [ordered]@{}
foreach ($leng in $compilaciones.Keys) {
    $c = $compilaciones[$leng]
    $dir = Join-Path $tmp $leng
    New-Item -ItemType Directory -Force $dir | Out-Null
    Copy-Item (Join-Path $raiz $c.Fuente) $dir
    Push-Location $dir
    # Los avisos del compilador llegan por stderr: no deben cortar el script.
    $ErrorActionPreference = 'Continue'
    $salidaCompilador = @(& $c.Comando | ForEach-Object { "$_" })
    $codigo = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    Pop-Location
    if ($codigo -ne 0) { $salidaCompilador | Write-Host; Write-Error "Fallo la compilacion de $leng" }
    $avisos = @($salidaCompilador | Where-Object { "$_" -match '(?i)warning' })
    Write-Host ("Compilado {0} ({1} avisos)" -f $leng, $avisos.Count)
    $avisos | ForEach-Object { Write-Host "      $_" }
    $exes[$leng] = Join-Path $dir $c.Exe
}

# --- ejecutar con stdin desde archivo (StandardInput puede anteponer un BOM, ver LESSONS) ---
function Invoke-Programa {
    param([string]$Exe, [string]$Entrada)
    $archivoEntrada = Join-Path $tmp 'entrada.txt'
    $archivoSalida = Join-Path $tmp 'salida.txt'
    $archivoErrores = Join-Path $tmp 'errores.txt'
    [System.IO.File]::WriteAllBytes($archivoEntrada, [System.Text.Encoding]::ASCII.GetBytes($Entrada))
    $p = Start-Process -FilePath $Exe -RedirectStandardInput $archivoEntrada `
        -RedirectStandardOutput $archivoSalida -RedirectStandardError $archivoErrores `
        -NoNewWindow -Wait -PassThru
    $texto = [System.IO.File]::ReadAllText($archivoSalida) -replace "`r`n", "`n"
    [pscustomobject]@{
        Salida  = $texto -replace 'caida amortiguada \((C|Pascal|Fortran)\)', 'caida amortiguada (X)'
        Errores = ([System.IO.File]::ReadAllText($archivoErrores) -replace "`r`n", "`n").Trim()
        Codigo  = $p.ExitCode
    }
}

# Filas de la tabla: t v x v_anal x_anal
function Get-Filas {
    param([string]$Texto)
    $num = '(-?\d+\.\d+)'
    foreach ($linea in $Texto -split "`n") {
        if ($linea -match "^\s*$num\s+$num\s+$num\s+$num\s+$num") {
            [pscustomobject]@{ T = [double]$Matches[1]; V = [double]$Matches[2]; X = [double]$Matches[3]
                               VA = [double]$Matches[4]; XA = [double]$Matches[5] }
        }
    }
}

$fallos = 0
function Test-Caso {
    param([string]$Nombre, [string]$Entrada, [int]$Codigo, [string[]]$Contiene = @(),
          [string[]]$NoContiene = @(), [string]$Error = '', [switch]$Analitica)
    $r = [ordered]@{}
    foreach ($leng in $exes.Keys) { $r[$leng] = Invoke-Programa $exes[$leng] $Entrada }
    $problemas = @()
    foreach ($leng in $exes.Keys) {
        $x = $r[$leng]
        if ($x.Codigo -ne $Codigo) { $problemas += "$leng salio con codigo $($x.Codigo) (se esperaba $Codigo)" }
        if ($x.Errores -cne $Error) { $problemas += "$leng stderr=[$($x.Errores)] (se esperaba [$Error])" }
        foreach ($t in $Contiene) { if (-not $x.Salida.Contains($t)) { $problemas += "$leng no contiene [$t]" } }
        foreach ($t in $NoContiene) { if ($x.Salida.Contains($t)) { $problemas += "$leng contiene [$t]" } }
        if ($x.Salida -match '(?m)(^|[ (+=:\[,-])\.\d') { $problemas += "$leng imprime un numero sin cero inicial: [$($Matches[0])]" }
        if ($Analitica) {
            $filas = @(Get-Filas $x.Salida)
            if ($filas.Count -lt 2) { $problemas += "$leng no imprimio la tabla" }
            $malas = @($filas | Where-Object { [math]::Abs($_.V - $_.VA) -gt 1e-4 -or [math]::Abs($_.X - $_.XA) -gt 1e-2 })
            if ($malas.Count -gt 0) {
                $m = $malas[0]
                $problemas += "$leng analitica distinta de RK4 en $($malas.Count) filas (t=$($m.T): x=$($m.X) x_anal=$($m.XA))"
            }
        }
    }
    foreach ($leng in 'Pascal', 'Fortran') {
        if ($r[$leng].Salida -cne $r['C'].Salida) {
            $a = $r['C'].Salida -split "`n"; $b = $r[$leng].Salida -split "`n"
            for ($i = 0; $i -lt [math]::Max($a.Count, $b.Count); $i++) {
                if ($a[$i] -cne $b[$i]) { $problemas += "salida C/$leng distinta, linea $($i + 1): C=[$($a[$i])] $leng=[$($b[$i])]"; break }
            }
        }
    }
    if ($problemas.Count -eq 0) {
        Write-Host ("OK    {0}" -f $Nombre)
    } else {
        $script:fallos++
        Write-Host "FALLO $Nombre"
        $problemas | ForEach-Object { Write-Host "      $_" }
    }
}

# --- casos (orden de entrada: masa paracaidista, masa impedimenta, altura, modo, [beta]) -----
Test-Caso 'buscar beta, 80/50/1500 (caso del enunciado)' "80`n50`n1500`n2`n" 0 -Analitica `
    -Contiene 'beta encontrado: 569.531250 N*s/m', 't_suelo: 670.1074 s', 'x_suelo: 1500.000000 m',
              'v_suelo: 2.239210 m/s (8.061 km/h)', 'pasos RK4: 6702 (h = 0.10 s)', '   [suelo]'
Test-Caso 'simular, beta 569.53' "80`n50`n1500`n1`n569.53`n" 0 -Analitica -Contiene 'beta usado: 569.530000 N*s/m'
Test-Caso 'simular, beta 50 (x_anal con W/beta grande)' "80`n50`n1500`n1`n50`n" 0 -Analitica
Test-Caso 'buscar beta, 60/0/500' "60`n0`n500`n2`n" 0 -Analitica
# beta_hi calculado vale 2599.9999999999995 (no 2600 exacto): el ultimo valor aceptado es menor.
Test-Caso 'simular con beta 2599.99 (justo bajo beta_hi) se acepta' "80`n50`n1500`n1`n2599.99`n" 0 -Analitica
Test-Caso 'simular con beta 5000 (> beta_hi) se rechaza' "80`n50`n1500`n1`n5000`n" 1 `
    -NoContiene '[suelo]', '=== Resultado ===' `
    -Error 'Valor invalido: beta debe ser <= beta_hi = 2600.00 N*s/m (limite de estabilidad de RK4)'
Test-Caso 'simular con beta 2600.01 (justo sobre beta_hi) se rechaza' "80`n50`n1500`n1`n2600.01`n" 1 `
    -NoContiene '[suelo]' `
    -Error 'Valor invalido: beta debe ser <= beta_hi = 2600.00 N*s/m (limite de estabilidad de RK4)'
Test-Caso 'buscar beta sin bracket (altura 0.2 m) es un error' "80`n50`n0.2`n2`n" 1 `
    -NoContiene 'beta encontrado', '[suelo]', 'Aviso' `
    -Error 'Sin solucion: ningun beta en [1.00, 2600.00] alcanza la velocidad meta'
# Sin -Analitica: con tau = W/(beta*g) = 0.26 s y h = 0.1 s el error propio de RK4 en la fila
# de aterrizaje (~2e-4 m/s) supera la tolerancia de la tabla; el caso solo prueba el formato.
Test-Caso 'ceros iniciales: H = 0.50 m y t_suelo < 1 s' "80`n50`n0.5`n1`n500`n" 0 `
    -Contiene 'H = 0.50 m', 't_suelo: 0.4002 s'
Test-Caso 'redondeo de empate exacto: 80.125 -> 80.12, 0.125 -> 0.12' "80.125`n0.125`n1500`n2`n" 0 `
    -Contiene 'masas: 80.12 + 0.12 kg'
Test-Caso 'redondeo del valor binario: 80.675 -> 80.67' "80.675`n50`n1500`n2`n" 0 -Contiene 'masas: 80.67 + 50.00 kg'
Test-Caso 'primer dato no numerico' "abc`n50`n1500`n2`n" 1 -Error 'Valor invalido: masa del paracaidista'
Test-Caso 'altura cero' "80`n50`n0`n2`n" 1 -Error 'Valor invalido: altura'
Test-Caso 'impedimenta negativa' "80`n-1`n1500`n2`n" 1 -Error 'Valor invalido: masa de la impedimenta'
Test-Caso 'modo fuera de rango' "80`n50`n1500`n3`n" 1 -Error 'Valor invalido: modo'
Test-Caso 'beta cero en modo 1' "80`n50`n1500`n1`n0`n" 1 -Error 'Valor invalido: beta'

if ($fallos -eq 0) {
    Write-Host "`nProyecto 1: C, Pascal y Fortran correctos y con salida identica."
    exit 0
}
Write-Host "`nProyecto 1: $fallos caso(s) fallaron."
exit 1
