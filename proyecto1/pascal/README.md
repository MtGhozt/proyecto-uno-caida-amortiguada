# Implementación Pascal (Free Pascal)

Misma estructura que la referencia C / contrato NS.

## Requisitos

- Free Pascal (`fpc`)

## Compilar y ejecutar

```bash
fpc -O2 main.pas
./main
```

En Windows (PowerShell):

```powershell
fpc -O2 main.pas
.\main.exe
```

En una instalación de Free Pascal de 32 bits, `fpc` genera un ejecutable i386 (FPU x87). El programa fija la precisión de la FPU a doble (`SetPrecisionMode(pmDouble)`) para redondear igual que C y Fortran; con `fpc -Px86_64 -O2 main.pas` se obtiene un ejecutable de 64 bits con la misma salida.

## Uso

Igual que C: primero masa del paracaidista, masa de la impedimenta y altura; después el modo `1` (beta dado) o `2` (buscar beta). Caso del enunciado: `80` / `50` / `1500` / `2`.

## Contrato

[`docs/algoritmo.md`](../../docs/algoritmo.md) y [`docs/nassi-schneiderman/`](../../docs/nassi-schneiderman/).
