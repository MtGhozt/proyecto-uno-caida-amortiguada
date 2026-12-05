# Implementación Fortran

Misma estructura que la referencia C / contrato NS.

## Requisitos

- `gfortran` (GCC) con soporte de Fortran 2018 (GCC 9 o posterior)

## Compilar y ejecutar

```bash
gfortran -std=f2018 -Wall -O2 -o caida main.f90
./caida
```

En Windows (PowerShell):

```powershell
gfortran -std=f2018 -Wall -O2 -o caida.exe main.f90
.\caida.exe
```

Se usa Fortran 2018 sólo por `stop 1, quiet=.true.`: el programa termina con código 1 sin imprimir `STOP 1`. Fortran 2008 no tiene una forma estándar y silenciosa de fijar el código de salida. El resto del código es Fortran 2008.

gfortran avisa que el registro `r` de `buscar_beta` pasa a memoria estática por su tamaño; no afecta porque ningún subprograma es recursivo.

## Uso

Igual que C: primero masa del paracaidista, masa de la impedimenta y altura; después el modo `1` (beta dado) o `2` (buscar beta). Caso del enunciado: `80` / `50` / `1500` / `2`.

## Contrato

[`docs/algoritmo.md`](../../docs/algoritmo.md) y [`docs/nassi-schneiderman/`](../../docs/nassi-schneiderman/).
