# Test D: paridad Haskell <-> Racket Scheme <-> Scheme R7RS (Proyecto 2).
# Compila el programa Haskell (en una carpeta temporal), ejecuta los tres programas con la misma entrada y compara la salida COMPLETA (texto) y el codigo de salida contra la de Haskell.
# Solo se normalizan los fines de linea (Haskell escribe CRLF en Windows; Racket y Gauche, LF) y el nombre del lenguaje de la primera linea.
# Incluye un empate exacto de redondeo (80.125 kg con %.2f): los tres deben dar 80.12, como printf de C.
# Uso (desde la raiz del repo):
#   powershell -ExecutionPolicy Bypass -File tests/paridad.ps1
# Solo ASCII: Windows PowerShell 5.1 lee los .ps1 sin BOM como ANSI.

$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot

# --- herramientas: deben estar en el PATH (ver docs/harness/TESTING.md). Solo si faltan se
# prueban las rutas de instalacion de Matias, por comodidad.
$rutasDeRespaldo = @(
    'C:\Users\Matias\ghc\ghc-9.8.2-x86_64-unknown-mingw32\bin',
    'C:\Users\Matias\Racket',
    (Join-Path $env:USERPROFILE 'Gauche\Gauche\bin')
)
foreach ($herramienta in 'ghc', 'racket', 'raco', 'gosh') {
    if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) {
        foreach ($ruta in $rutasDeRespaldo) {
            if (Test-Path $ruta) { $env:Path = "$ruta;$env:Path" }
        }
    }
    if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) {
        Write-Error "No se encontro '$herramienta' en el PATH (ver docs/harness/TESTING.md)"
    }
}

# --- construir ----------------------------------------------------------------------------
$tmp = Join-Path $env:TEMP 'caida-paridad'
New-Item -ItemType Directory -Force $tmp | Out-Null
$exeHaskell = Join-Path $tmp 'caida.exe'
$dirHaskell = Join-Path $raiz 'proyecto2\haskell'
$mainRkt = Join-Path $raiz 'proyecto2\racket-scheme\main.rkt'
$dirScheme = Join-Path $raiz 'proyecto2\scheme'
$mainScm = Join-Path $dirScheme 'main.scm'
# Argumentos de Gauche para la version R7RS: modo R7RS y la carpeta de las bibliotecas caida/.
$argsScheme = @('-r7', '-I', $dirScheme, $mainScm)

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
    # Start-Process une los argumentos con espacios y sin comillas: una ruta con espacios
    # (p. ej. la de main.rkt) llegaria partida. Se citan los que tienen espacios.
    if ($Argumentos.Count -gt 0) {
        $parametros.ArgumentList = @($Argumentos | ForEach-Object {
            if ($_ -match '\s') { '"' + $_ + '"' } else { $_ }
        })
    }
    $proceso = Start-Process @parametros
    [pscustomobject]@{
        Salida = [System.IO.File]::ReadAllText($archivoSalida)
        Errores = [System.IO.File]::ReadAllText($archivoErrores).Trim()
        Codigo = $proceso.ExitCode
    }
}

# Fines de linea a LF y el nombre del lenguaje de la primera linea a "(X)".
function ConvertTo-Normalizado {
    param([string]$Texto)
    ($Texto -replace "`r`n", "`n") -replace '^(Proyecto dos: caida amortiguada) \((Haskell|Racket Scheme|Scheme)\)', '$1 (X)'
}

# Primera linea que difiere, para el mensaje de error.
function Get-PrimeraDiferencia {
    param([string]$A, [string]$B, [string]$NombreB)
    $la = $A -split "`n"
    $lb = $B -split "`n"
    $n = [math]::Max($la.Count, $lb.Count)
    for ($i = 0; $i -lt $n; $i++) {
        $x = if ($i -lt $la.Count) { $la[$i] } else { '<falta>' }
        $y = if ($i -lt $lb.Count) { $lb[$i] } else { '<falta>' }
        if ($x -ne $y) { return "linea $($i + 1): Haskell=[$x] $NombreB=[$y]" }
    }
    'sin diferencia de lineas'
}

# Ejecuta los tres programas con la misma entrada; el primero (Haskell) es la referencia.
function Invoke-Todos {
    param([string[]]$Argumentos, [string]$Entrada)
    @(
        [pscustomobject]@{ Nombre = 'Haskell';       R = (Invoke-Programa $exeHaskell $Argumentos $Entrada) },
        [pscustomobject]@{ Nombre = 'Racket Scheme'; R = (Invoke-Programa 'racket' (@($mainRkt) + $Argumentos) $Entrada) },
        [pscustomobject]@{ Nombre = 'Scheme R7RS';   R = (Invoke-Programa 'gosh' ($argsScheme + $Argumentos) $Entrada) }
    )
}

# --- casos ------------------------------------------------------------------------------
# Validos: ambos salen con codigo 0 y la salida completa es igual.
$casos = @(
    @{ Nombre = 'buscar beta, 80/50/1500 (referencia)'; Argumentos = @();                   Entrada = "80`n50`n1500`n" },
    @{ Nombre = 'simular, 80/50/1500, --beta 569.53';   Argumentos = @('--beta', '569.53'); Entrada = "80`n50`n1500`n" },
    @{ Nombre = 'simular, 70/10/1000, --beta 400';      Argumentos = @('--beta', '400');    Entrada = "70`n10`n1000`n" },
    @{ Nombre = 'buscar beta, 60/0/500';                Argumentos = @();                   Entrada = "60`n0`n500`n" },
    @{ Nombre = 'buscar beta, 100/20/3000';             Argumentos = @();                   Entrada = "100`n20`n3000`n" },
    @{ Nombre = 'simular con beta cerca de beta_hi (2599)';    Argumentos = @('--beta', '2599');   Entrada = "80`n50`n1500`n" },
    @{ Nombre = 'empate exacto de redondeo, 80.125/0.125/1500'; Argumentos = @();                  Entrada = "80.125`n0.125`n1500`n"; Contiene = 'masas: 80.12 + 0.12 kg' },
    # Valor binario exacto: 80.675 se guarda como 80.67499..., 1.015 como 1.01499...; -0 sin signo.
    @{ Nombre = 'valor binario exacto, 80.675/50/1500';  Argumentos = @(); Entrada = "80.675`n50`n1500`n"; Contiene = 'masas: 80.67 + 50.00 kg' },
    @{ Nombre = 'valor binario exacto, 1.015/50/1500';   Argumentos = @(); Entrada = "1.015`n50`n1500`n";  Contiene = 'masas: 1.01 + 50.00 kg' },
    @{ Nombre = 'cero negativo sin signo, 80/-0/1500';   Argumentos = @(); Entrada = "80`n-0`n1500`n";     Contiene = 'masas: 80.00 + 0.00 kg' },
    # Racket lee "-0" como el entero 0, pero "-0.0" como el flotante -0.0.
    @{ Nombre = 'cero negativo sin signo, 80/-0.0/1500'; Argumentos = @(); Entrada = "80`n-0.0`n1500`n";   Contiene = 'masas: 80.00 + 0.00 kg' }
)
# Invalidos: ambos salen con codigo 1, el mismo texto en stdout y el mismo mensaje en stderr.
$invalidos = @(
    @{ Nombre = 'altura 0';         Argumentos = @();                   Entrada = "80`n50`n0`n";      Mensaje = 'Valor invalido: altura' },
    @{ Nombre = 'masa negativa';    Argumentos = @();                   Entrada = "-80`n50`n1500`n";  Mensaje = 'Valor invalido: masa del paracaidista' },
    @{ Nombre = 'impedimenta negativa'; Argumentos = @();               Entrada = "80`n-1`n1500`n";   Mensaje = 'Valor invalido: masa de la impedimenta' },
    @{ Nombre = 'beta no numerica'; Argumentos = @('--beta', 'abc');   Entrada = "80`n50`n1500`n";   Mensaje = 'Valor invalido: beta' },
    @{ Nombre = 'beta inestable (5000)'; Argumentos = @('--beta', '5000'); Entrada = "80`n50`n1500`n"; Mensaje = 'Valor invalido: beta debe ser <= beta_hi = 2600.00 N*s/m (limite de estabilidad de RK4)' },
    @{ Nombre = 'sin bracket (salto de 0.2 m)'; Argumentos = @();       Entrada = "80`n50`n0.2`n";    Mensaje = 'Sin solucion: ningun beta en [1.00, 2600.00] alcanza la velocidad meta' },
    @{ Nombre = 'argumento desconocido'; Argumentos = @('-x');          Entrada = "80`n50`n1500`n";   Mensaje = 'Argumentos invalidos: use sin argumentos o --beta <valor>' }
)

$fallos = 0

foreach ($caso in $casos) {
    $todos = Invoke-Todos $caso.Argumentos $caso.Entrada
    $referencia = ConvertTo-Normalizado $todos[0].R.Salida
    $problemas = @()
    foreach ($p in $todos) {
        $texto = ConvertTo-Normalizado $p.R.Salida
        if ($p.R.Codigo -ne 0) { $problemas += "$($p.Nombre) salio con codigo $($p.R.Codigo): $($p.R.Errores)" }
        if ($texto -cne $referencia) { $problemas += "$($p.Nombre): salida distinta, " + (Get-PrimeraDiferencia $referencia $texto $p.Nombre) }
        # Ademas de ser iguales, deben seguir la politica de redondeo comun (texto esperado).
        if ($caso.Contiene -and -not $texto.Contains($caso.Contiene)) { $problemas += "$($p.Nombre) no contiene [$($caso.Contiene)]" }
    }
    if ($referencia.Length -lt 100) { $problemas += 'la salida es demasiado corta: no se comparo nada' }
    if ($problemas.Count -eq 0) {
        Write-Host ("OK    {0}  ({1} lineas identicas en los 3)" -f $caso.Nombre, ($referencia -split "`n").Count)
    } else {
        $fallos++
        Write-Host "FALLO $($caso.Nombre)"
        $problemas | ForEach-Object { Write-Host "      $_" }
    }
}

foreach ($caso in $invalidos) {
    $todos = Invoke-Todos $caso.Argumentos $caso.Entrada
    $referencia = ConvertTo-Normalizado $todos[0].R.Salida
    $malos = @($todos | Where-Object {
        -not (($_.R.Codigo -eq 1) -and ($_.R.Errores -ceq $caso.Mensaje) -and
              ((ConvertTo-Normalizado $_.R.Salida) -ceq $referencia))
    })
    if ($malos.Count -eq 0) {
        Write-Host ("OK    entrada invalida ({0}): codigo 1, stdout igual y '{1}'" -f $caso.Nombre, $caso.Mensaje)
    } else {
        $fallos++
        Write-Host ("FALLO entrada invalida ({0})" -f $caso.Nombre)
        $malos | ForEach-Object { Write-Host ("      {0}: codigo {1}, error [{2}]" -f $_.Nombre, $_.R.Codigo, $_.R.Errores) }
    }
}

if ($fallos -eq 0) {
    Write-Host "`nTest D: paridad Haskell <-> Racket Scheme <-> Scheme R7RS correcta ($($casos.Count + $invalidos.Count) casos, texto completo)."
    exit 0
}
Write-Host "`nTest D: $fallos caso(s) con diferencias."
exit 1
