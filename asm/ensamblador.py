"""
Ensamblador MIPS (13 instrucciones del proyecto) -> archivo .mem para $readmemb.

Uso:
    python3 asm/ensamblador.py asm/programa.asm mem/instrucciones.mem

Formato aceptado:
    etiqueta:                    # las etiquetas sirven para beq y j
    add  $rd, $rs, $rt
    addi $rt, $rs, inmediato     # el inmediato puede llevar # (notación del profe): #100
    lw   $rt, offset($rs)
    beq  $rs, $rt, etiqueta      # o un número (offset en instrucciones)
    j    etiqueta                # o un número de instrucción
Comentarios: lo que sigue a // o a un # que no va pegado a un número.
"""
import re
import sys

PALABRAS = 32

TIPO_R = {"add": "100000", "sub": "100010", "and": "100100", "or": "100101", "slt": "101010"}
TIPO_I = {"addi": "001000", "slti": "001010", "andi": "001100", "ori": "001101",
          "lw": "100011", "sw": "101011", "beq": "000100"}
TIPO_J = {"j": "000010"}

NOMBRES = {"zero": 0, "at": 1, "v0": 2, "v1": 3, "a0": 4, "a1": 5, "a2": 6, "a3": 7,
           "t0": 8, "t1": 9, "t2": 10, "t3": 11, "t4": 12, "t5": 13, "t6": 14, "t7": 15,
           "s0": 16, "s1": 17, "s2": 18, "s3": 19, "s4": 20, "s5": 21, "s6": 22, "s7": 23,
           "t8": 24, "t9": 25, "k0": 26, "k1": 27, "gp": 28, "sp": 29, "fp": 30, "ra": 31}


def registro(texto):
    nombre = texto.strip().lstrip("$")
    if nombre.isdigit():
        numero = int(nombre)
    elif nombre in NOMBRES:
        numero = NOMBRES[nombre]
    else:
        raise ValueError(f"Registro no válido: {texto}")
    if not 0 <= numero <= 31:
        raise ValueError(f"Registro fuera de rango: {texto}")
    return format(numero, "05b")


def numero(texto):
    return int(texto.strip().lstrip("#"), 0)


def binario(valor, bits):
    minimo, maximo = -(1 << (bits - 1)), (1 << bits) - 1
    if not minimo <= valor <= maximo:
        raise ValueError(f"El valor {valor} no cabe en {bits} bits")
    return format(valor & ((1 << bits) - 1), f"0{bits}b")


def limpiar(linea):
    linea = linea.split("//")[0]
    linea = re.sub(r"#(?=[-+]?\d)", "", linea)
    linea = linea.split("#")[0]
    return linea.strip()


def leer(ruta):
    instrucciones, etiquetas = [], {}
    with open(ruta, encoding="utf-8") as archivo:
        for linea in archivo:
            linea = limpiar(linea)
            while ":" in linea:
                etiqueta, linea = linea.split(":", 1)
                etiquetas[etiqueta.strip()] = len(instrucciones)
                linea = linea.strip()
            if linea:
                instrucciones.append(linea)
    return instrucciones, etiquetas


def ensamblar(texto, indice, etiquetas):
    partes = texto.replace(",", " ").split()
    nemonico, args = partes[0].lower(), partes[1:]

    if nemonico in TIPO_R:
        rd, rs, rt = args
        return "000000" + registro(rs) + registro(rt) + registro(rd) + "00000" + TIPO_R[nemonico]

    if nemonico in ("lw", "sw"):
        rt, memoria = args[0], "".join(args[1:])
        coincide = re.fullmatch(r"#?(-?\w+)\((\$?\w+)\)", memoria)
        if not coincide:
            raise ValueError(f"Formato offset($rs) no válido: {texto}")
        offset, rs = int(coincide.group(1), 0), coincide.group(2)
        return TIPO_I[nemonico] + registro(rs) + registro(rt) + binario(offset, 16)

    if nemonico == "beq":
        rs, rt, destino = args
        offset = etiquetas[destino] - (indice + 1) if destino in etiquetas else numero(destino)
        return TIPO_I[nemonico] + registro(rs) + registro(rt) + binario(offset, 16)

    if nemonico in TIPO_I:
        rt, rs, inmediato = args
        valor = numero(inmediato)
        if nemonico in ("andi", "ori") and valor < 0:
            raise ValueError(f"{nemonico} usa inmediato sin signo: {texto}")
        return TIPO_I[nemonico] + registro(rs) + registro(rt) + binario(valor, 16)

    if nemonico in TIPO_J:
        destino = args[0]
        indice_destino = etiquetas[destino] if destino in etiquetas else numero(destino)
        return TIPO_J[nemonico] + format(indice_destino, "026b")

    raise ValueError(f"Instrucción no soportada: {texto}")


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(1)
    entrada, salida = sys.argv[1], sys.argv[2]
    instrucciones, etiquetas = leer(entrada)
    if len(instrucciones) > PALABRAS:
        raise SystemExit(f"El programa tiene más de {PALABRAS} instrucciones")

    lineas = []
    for indice, texto in enumerate(instrucciones):
        codigo = ensamblar(texto, indice, etiquetas)
        lineas.append(codigo)
        print(f"{indice:2d}  PC={indice * 4:3d}  0x{int(codigo, 2):08X}  {codigo}  {texto}")

    lineas += ["0" * 32] * (PALABRAS - len(lineas))
    with open(salida, "w", encoding="utf-8") as archivo:
        archivo.write("\n".join(lineas) + "\n")
    print(f"\n{len(instrucciones)} instrucciones -> {salida}")


if __name__ == "__main__":
    main()
