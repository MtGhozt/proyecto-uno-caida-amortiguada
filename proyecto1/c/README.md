# Implementación C (referencia)

Referencia estructurada del contrato para el equipo. Pascal y Fortran deben seguir el mismo diseño NS.

## Requisitos

- Compilador C11 (p. ej. `gcc`)

## Compilar y ejecutar

```bash
gcc -std=c11 -Wall -Wextra -O2 -o caida main.c -lm
./caida
```

En Windows (PowerShell):

```powershell
gcc -std=c11 -Wall -Wextra -O2 -o caida.exe main.c -lm
.\caida.exe
```

## Uso

El programa pide primero los tres datos del enunciado (masa del paracaidista, masa de la impedimenta y altura) y después el modo:

1. Modo `1`: simular con \(\beta\) dado (pide además \(\beta\)). Se rechaza un \(\beta\) mayor que `beta_hi = 2W/(g·h)` porque RK4 diverge.
2. Modo `2`: buscar \(\beta\) para aterrizar ≈ 8 km/h. Si ningún \(\beta\) en \([1, \beta_{hi}]\) alcanza la meta, informa que no hay solución.

Caso del enunciado: `80`, `50`, `1500`, `2`. Los errores van a la salida de errores con código 1.

Prueba de las tres versiones (desde la raíz del repo): `powershell -ExecutionPolicy Bypass -File tests/proyecto1.ps1`.

## Contrato

Seguir [`docs/algoritmo.md`](../../docs/algoritmo.md) y los diagramas en [`docs/nassi-schneiderman/`](../../docs/nassi-schneiderman/).
