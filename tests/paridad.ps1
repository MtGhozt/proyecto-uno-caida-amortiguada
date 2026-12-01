# Test D: paridad Haskell <-> Racket (Proyecto 2).
# Compila el programa Haskell (en una carpeta temporal), ejecuta los dos programas con la
# misma entrada y compara los valores clave: beta, t_suelo, x_suelo, v_suelo, pasos y la
# ultima fila de la tabla. La tolerancia es 1.5 unidades del ultimo decimal impreso
# (1.5e-6 con 6 decimales, 1.5e-4 con 4, 1.5e-2 con 2); los enteros deben ser iguales.
# Uso (desde la raiz del repo):
#   powershell -ExecutionPolicy Bypass -File tests/paridad.ps1
# Solo ASCII: Windows PowerShell 5.1 lee los .ps1 sin BOM como ANSI.

$ErrorActionPreference = 'Stop'
# tolerancia por valor, segun los decimales con que lo imprimen los programas
$tolerancias = @{
    beta = 1.5e-6; t_suelo = 1.5e-4; x_suelo = 1.5e-6; v_suelo = 1.5e-6; pasos = 0.0; filas = 0.0
    ult_t = 1.5e-2; ult_v = 1.5e-6; ult_x = 1.5e-6; ult_va = 1.5e-6; ult_xa = 1.5e-6
}
$raiz = Split-Path -Parent $PSScriptRoot
$culturaInvariante = [System.Globalization.CultureInfo]::InvariantCulture

# --- herramientas: usar el PATH y, si faltan, las rutas conocidas -------------------------
$rutasConocidas = @(
    'C:\Users\Matias\ghc\ghc-9.8.2-x86_64-unknown-mingw32\bin',
    'C:\Users\Matias\Racket'
)
foreach ($ruta in $rutasConocidas) {
    if (Test-Path $ruta) { $env:Path = "$ruta;$env:Path" }
}
foreach ($herramienta in 'ghc', 'racket', 'raco') {
    if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) {
        Write-Error "No se encontro '$herramienta' en el PATH (ver docs/harness/TESTING.md)"
    }
}

# --- construir ----------------------------------------------------------------------------
$tmp = Join-Path $env:TEMP 'caida-paridad'
New-Item -ItemType Directory -Force $tmp | Out-Null
$exeHaskell = Join-Path $tmp 'caida.exe'
$dirHaskell = Join-Path $raiz 'src\haskell'
$mainRkt = Join-Path $raiz 'src\scheme\main.rkt'

Write-Host 'Compilando Haskell...'
& ghc -O2 "-i$dirHaskell" -outputdir $tmp -o $exeHaskell (Join-Path $dirHaskell 'Main.hs') | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Error 'Fallo la compilacion de Haskell' }

Write-Host 'Compilando Racket...'
& raco make $mainRkt
if ($LASTEXITCODE -ne 0) { Write-Error 'Fallo la compilacion de Racket' }

# --- ejecutar un programa con stdin y capturar salida, errores y codigo ---------------
function Invoke-Programa {
    param([string]$Exe, [string[]]$Argumentos, [string]$Entrada)
    # Archivos temporales en vez de StandardInput: este puede anteponer un BOM UTF-8
    # (segun la consola) y los programas lo leerian como parte del primer dato.
    $archivoEntrada = Join-Path $tmp 'entrada.txt'
    $archivoSalida = Join-Path $tmp 'salida.txt'
    $archivoErrores = Join-Path $tmp 'errores.txt'
    [System.IO.File]::WriteAllBytes($archivoEntrada, [System.Text.Encoding]::ASCII.GetBytes($Entrada))
    $parametros = @{
        FilePath = $Exe
        RedirectStandardInput = $archivoEntrada
        RedirectStandardOutput = $archivoSalida
        RedirectStandardError = $archivoErrores
        NoNewWindow = $true
        Wait = $true
        PassThru = $true
    }
    if ($Argumentos.Count -gt 0) { $parametros.ArgumentList = $Argumentos }
    $proceso = Start-Process @parametros
    [pscustomobject]@{
        Salida = [System.IO.File]::ReadAllText($archivoSalida)
        Errores = [System.IO.File]::ReadAllText($archivoErrores).Trim()
        Codigo = $proceso.ExitCode
    }
}

function Get-Numero {
    param([string]$Texto, [string]$Patron)
    $m = [regex]::Match($Texto, $Patron, 'Multiline')
    if (-not $m.Success) { return $null }
    [double]::Parse($m.Groups[1].Value, $culturaInvariante)
}

function Get-Claves {
    param([string]$Salida)
    $filas = [regex]::Matches($Salida, '^\s*(\d+\.\d+)\s+(-?\d+\.\d+)\s+(-?\d+\.\d+)\s+(-?\d+\.\d+)\s+(-?\d+\.\d+)', 'Multiline')
    $ultima = $filas[$filas.Count - 1]
    [ordered]@{
        beta    = Get-Numero $Salida '^beta (?:usado|encontrado): (-?\d+\.\d+)'
        t_suelo = Get-Numero $Salida '^t_suelo: (-?\d+\.\d+)'
        x_suelo = Get-Numero $Salida '^x_suelo: (-?\d+\.\d+)'
        v_suelo = Get-Numero $Salida '^v_suelo: (-?\d+\.\d+)'
        pasos   = Get-Numero $Salida '^pasos RK4: (\d+)'
        filas   = [double]$filas.Count
        ult_t   = [double]::Parse($ultima.Groups[1].Value, $culturaInvariante)
        ult_v   = [double]::Parse($ultima.Groups[2].Value, $culturaInvariante)
        ult_x   = [double]::Parse($ultima.Groups[3].Value, $culturaInvariante)
        ult_va  = [double]::Parse($ultima.Groups[4].Value, $culturaInvariante)
        ult_xa  = [double]::Parse($ultima.Groups[5].Value, $culturaInvariante)
    }
}

# --- casos: (nombre, entrada) -----------------------------------------------------------
$casos = @(
    @{ Nombre = 'modo 2, 80/50/1500 (referencia)'; Entrada = "2`n80`n50`n1500`n" },
    @{ Nombre = 'modo 1, 80/50/1500, beta 569.53'; Entrada = "1`n80`n50`n1500`n569.53`n" },
    @{ Nombre = 'modo 1, 70/10/1000, beta 400';    Entrada = "1`n70`n10`n1000`n400`n" },
    @{ Nombre = 'modo 2, 60/0/500';                Entrada = "2`n60`n0`n500`n" },
    @{ Nombre = 'modo 2, 100/20/3000';             Entrada = "2`n100`n20`n3000`n" }
)
$invalidos = @(
    @{ Nombre = 'altura 0';        Entrada = "2`n80`n50`n0`n";    Mensaje = 'Valor invalido: altura' },
    @{ Nombre = 'modo 3';          Entrada = "3`n80`n50`n1500`n"; Mensaje = 'Valor invalido: modo' },
    @{ Nombre = 'masa negativa';   Entrada = "2`n-80`n50`n1500`n"; Mensaje = 'Valor invalido: masa del paracaidista' },
    @{ Nombre = 'beta no numerica'; Entrada = "1`n80`n50`n1500`nabc`n"; Mensaje = 'Valor invalido: beta' }
)

$fallos = 0

foreach ($caso in $casos) {
    $hs = Invoke-Programa $exeHaskell @() $caso.Entrada
    $rkt = Invoke-Programa 'racket' @($mainRkt) $caso.Entrada
    $problemas = @()
    if ($hs.Codigo -ne 0) { $problemas += "Haskell salio con codigo $($hs.Codigo): $($hs.Errores)" }
    if ($rkt.Codigo -ne 0) { $problemas += "Racket salio con codigo $($rkt.Codigo): $($rkt.Errores)" }
    if ($problemas.Count -eq 0) {
        $a = Get-Claves $hs.Salida
        $b = Get-Claves $rkt.Salida
        foreach ($clave in $a.Keys) {
            $difiere = ($null -eq $a[$clave]) -or ($null -eq $b[$clave]) -or
                       ([math]::Abs($a[$clave] - $b[$clave]) -gt $tolerancias[$clave])
            if ($difiere) { $problemas += "$clave : Haskell=$($a[$clave]) Racket=$($b[$clave])" }
        }
        if ($problemas.Count -eq 0) {
            Write-Host ("OK    {0}  beta={1} v_suelo={2} t_suelo={3} pasos={4}" -f $caso.Nombre, $a.beta, $a.v_suelo, $a.t_suelo, $a.pasos)
        }
    }
    if ($problemas.Count -gt 0) {
        $fallos++
        Write-Host "FALLO $($caso.Nombre)"
        $problemas | ForEach-Object { Write-Host "      $_" }
    }
}

foreach ($caso in $invalidos) {
    $hs = Invoke-Programa $exeHaskell @() $caso.Entrada
    $rkt = Invoke-Programa 'racket' @($mainRkt) $caso.Entrada
    $ok = ($hs.Codigo -eq 1) -and ($rkt.Codigo -eq 1) -and
          ($hs.Errores -eq $caso.Mensaje) -and ($rkt.Errores -eq $caso.Mensaje)
    if ($ok) {
        Write-Host ("OK    entrada invalida ({0}): ambos salen con codigo 1 y '{1}'" -f $caso.Nombre, $caso.Mensaje)
    } else {
        $fallos++
        Write-Host ("FALLO entrada invalida ({0}): Haskell=[{1}] {2} Racket=[{3}] {4}" -f $caso.Nombre, $hs.Codigo, $hs.Errores, $rkt.Codigo, $rkt.Errores)
    }
}

if ($fallos -eq 0) {
    Write-Host "`nTest D: paridad Haskell <-> Racket correcta ($($casos.Count + $invalidos.Count) casos)."
    exit 0
}
Write-Host "`nTest D: $fallos caso(s) con diferencias."
exit 1
