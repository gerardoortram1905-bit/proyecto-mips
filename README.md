# Datapath monociclo MIPS de 32 bits

Proyecto final de **Arquitectura de Computadoras (Informática, 2026B)**.
Implementación en Verilog del datapath monociclo MIPS (Patterson y Hennessy, cap. 4) con las 13 instrucciones obligatorias, sus testbenches y el reporte técnico web.

- **Reporte web:** https://gerardoortram1905-bit.github.io/proyecto-mips/
- **Repositorio:** https://github.com/gerardoortram1905-bit/proyecto-mips
- **Integrantes:**
  - Integrante A — Gerardo de Jesús Ortiz Ramírez — tipo R, tipo J e integración del datapath
  - Integrante B — *Alejandro Topete Hernández* — tipo I, memorias de datos, extensores y branch

## Instrucciones implementadas

| Formato | Instrucciones | Cantidad |
|---|---|---|
| R | add, sub, and, or, slt | 5 |
| I | addi, slti, andi, ori, lw, sw, beq | 7 |
| J | j | 1 |

## Estructura del repositorio

```
src/   Módulos del datapath (Verilog)
tb/    Testbenches con comprobación automática
mem/   Archivos de inicialización para $readmemb (instrucciones, registros, datos)
asm/   Programa de prueba en ensamblador y ensamblador en Python
sim/   Scripts .do para ModelSim
tablas/validacion.csv   Tabla de validación (se abre en Excel)
docs/  Página web del reporte técnico (GitHub Pages)
```

| Archivo | Módulo | Responsable |
|---|---|---|
| `src/PC.v` | Contador de programa | A |
| `src/Sumador.v` | Sumador de 32 bits (PC+4 y destino de beq) | A |
| `src/MemInstrucciones.v` | Memoria de instrucciones, 32 palabras, índice PC/4 | A |
| `src/BancoRegistros.v` | 32 registros de 32 bits, `$zero` fijo en 0 | A |
| `src/alu.v` | ALU: AND, OR, suma, resta, SLT con signo, bandera zero | A |
| `src/ALUControl.v` | Control de ALU (ALUOp + funct) | A |
| `src/UnidadControl.v` | Unidad de control principal (opcode) | A |
| `src/Concatenador.v` | Dirección de salto `{PC+4[31:28], target, 00}` | A |
| `src/Datapath.v` | Módulo principal que conecta todo | A |
| `src/Mux2a1.v` | Multiplexor 2 a 1 parametrizable | B |
| `src/sign_extend.v` | Extensión con signo (16 → 32) | B |
| `src/zero_extend.v` | Extensión con ceros (16 → 32) para andi/ori | B |
| `src/ShiftLeft2.v` | Corrimiento de 2 bits para beq | B |
| `src/MemDatos.v` | Memoria de datos con MemRead/MemWrite | B |
| `tb/tb_tipoR_J.v` | Pruebas tipo R y J | A |
| `tb/tb_tipoI.v` | Pruebas tipo I | B |
| `tb/tb_programa.v` | Programa completo (recorrido R, I y J) | A y B |

## Herramientas y versiones

- **ModelSim - Intel FPGA Starter Edition 10.5b** (simulación oficial del curso).
- Verificado también con **Icarus Verilog 12.0** (opcional).
- **Python 3.8 o superior** solo para regenerar `mem/instrucciones.mem` desde ensamblador (opcional, sin librerías externas).

## Cómo reproducir las simulaciones

### ModelSim (recomendado)

1. Abre ModelSim.
2. En la ventana **Transcript**, ve a la carpeta del repositorio (las rutas de los `.mem` son relativas a ella):
   ```
   cd C:/ruta/a/proyecto-mips
   ```
3. Ejecuta el script de la prueba que quieras:
   ```
   do sim/run_tipoR_J.do      # tipo R y J
   do sim/run_tipoI.do        # tipo I
   do sim/run_programa.do     # programa completo
   ```
   Cada script compila los módulos, simula, agrega las señales a la ventana Wave y corre hasta el final.
   El resultado sale en el Transcript (`PASS` / `FAIL` por caso y un resumen al final).

> El script usa `vsim -onfinish stop` para que `$finish` no cierre ModelSim.
> Si se usa un proyecto gráfico (.mpf), crear el proyecto **dentro de la carpeta del repositorio**; si no, `$readmemb` no encuentra los archivos y las memorias quedan en `x`.

### Icarus Verilog (opcional)

```
iverilog -g2005 -o sim_tipoR_J src/*.v tb/tb_tipoR_J.v && vvp sim_tipoR_J
iverilog -g2005 -o sim_tipoI   src/*.v tb/tb_tipoI.v   && vvp sim_tipoI
iverilog -g2005 -o sim_prog    src/*.v tb/tb_programa.v && vvp sim_prog
```

### Resultados esperados

```
Parte A (tipo R y J): 9 PASS / 0 FAIL
Parte B (tipo I): 11 PASS / 0 FAIL
Programa de integración: 11 PASS / 0 FAIL
```

## Cómo están hechas las pruebas

- **Pruebas por instrucción (`tb_tipoR_J`, `tb_tipoI`):** cada caso recarga el estado inicial documentado (`mem/registros.mem` y `mem/datos.mem`), coloca una sola instrucción en la memoria de instrucciones, fija el PC, da un flanco de reloj y compara controles, registros, memoria y siguiente PC con lo esperado. Se pueden repetir las veces que sea necesario porque siempre parten del mismo estado.
- **Programa completo (`tb_programa`):** ejecuta `asm/programa.asm` (suma 5+4+3+2+1 con un ciclo `beq`/`j` y luego usa las 13 instrucciones), imprime el recorrido ciclo por ciclo y revisa los resultados finales.
- La tabla de validación completa está en `tablas/validacion.csv` y en el reporte web.

### Estado inicial (`mem/registros.mem`)

| Registro | Valor | Registro | Valor |
|---|---|---|---|
| $0 | 0 | $7 | 0x0F0F00FF |
| $1 | 15 | $10 | -5 |
| $2 | 27 | $20 | 16 (base para lw/sw) |
| $6 | 0x12345678 | $21 | 15 |

Los demás registros valen `100 + número de registro`. La memoria de datos (`mem/datos.mem`) tiene en la palabra *i* el valor `100 × (i + 1)`.

## Regenerar el programa desde ensamblador

```
python3 asm/ensamblador.py asm/programa.asm mem/instrucciones.mem
```

El ensamblador imprime cada instrucción con su PC y su código máquina en hexadecimal y binario.

## Uso de IA

Ver la sección **Declaración de uso de IA** del reporte web (`docs/index.html`).

## Referencias

- D. A. Patterson y J. L. Hennessy, *Computer Organization and Design: The Hardware/Software Interface*, 5.ª ed., cap. 4 y apéndice B.
- Material, diagramas y videos de clase de Arquitectura de Computadoras, 2026B.
