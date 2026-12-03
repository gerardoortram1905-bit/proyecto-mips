// Programa de integración: suma 5+4+3+2+1 = 15 con un ciclo
// y después usa el resultado con las demás instrucciones.
        addi $8, $0, 0        // suma = 0
        addi $9, $0, 5        // i = 5
ciclo:  beq  $9, $0, fin      // si i == 0, sale del ciclo
        add  $8, $8, $9       // suma = suma + i
        addi $9, $9, -1       // i = i - 1
        j    ciclo            // repite
fin:    sw   $8, 0($0)        // memoria[0] = suma
        lw   $11, 0($0)       // $11 = memoria[0]
        slt  $12, $0, $11     // $12 = (0 < $11) = 1
        ori  $13, $0, 0x8001  // $13 = 0x00008001 (extensión con ceros)
        andi $14, $13, 0xFFFF // $14 = 0x00008001
        sub  $15, $11, $8     // $15 = 15 - 15 = 0
        or   $16, $11, $12    // $16 = 15 | 1 = 15
        and  $18, $11, $13    // $18 = 15 & 0x8001 = 1
        slti $17, $11, 16     // $17 = (15 < 16) = 1
alto:   j    alto             // se queda aquí (fin del programa)
