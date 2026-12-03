`timescale 1ns/1ps
// Testbench de integración: ejecuta el programa completo de mem/instrucciones.mem
// (generado desde asm/programa.asm). Muestra el recorrido ciclo por ciclo y al
// final compara registros y memoria con lo esperado.
module tb_programa;
    reg clk = 0;
    reg reset = 1;

    wire [31:0] pc_actual, instruccion, resultado_alu;

    Datapath dut (
        .clk(clk), .reset(reset),
        .pc_actual(pc_actual), .instruccion(instruccion), .resultado_alu(resultado_alu)
    );

    always #5 clk = ~clk;

    localparam [31:0] PC_ALTO = 32'd60;

    integer ciclo = 0, pasan = 0, fallan = 0;

    task revisar(input [8*10-1:0] nombre, input [31:0] obtenido, input [31:0] esperado);
        begin
            if (obtenido === esperado) begin
                pasan = pasan + 1;
                $display("  %0s  esperado=%0d (0x%08h)  obtenido=%0d  PASS", nombre, $signed(esperado), esperado, $signed(obtenido));
            end else begin
                fallan = fallan + 1;
                $display("  %0s  esperado=%0d (0x%08h)  obtenido=%0d  FAIL", nombre, $signed(esperado), esperado, $signed(obtenido));
            end
        end
    endtask

    always @(posedge clk) begin
        if (!reset) begin
            ciclo = ciclo + 1;
            $display("%3d | PC=%3d | 0x%08h | RegDst=%b ALUSrc=%b MemtoReg=%b RegWrite=%b MemRead=%b MemWrite=%b Branch=%b Jump=%b | ALU=%0d zero=%b | sig PC=%0d",
                     ciclo, pc_actual, instruccion, dut.RegDst, dut.ALUSrc, dut.MemtoReg, dut.RegWrite,
                     dut.MemRead, dut.MemWrite, dut.Branch, dut.Jump, $signed(resultado_alu), dut.zero, dut.pc_next);
        end
    end

    initial begin
        $dumpfile("tb_programa.vcd");
        $dumpvars(0, tb_programa);

        $display("ciclo |  PC  |  instrucción | controles | ALU | siguiente PC");
        #12 reset = 0;

        wait (pc_actual == PC_ALTO);
        @(posedge clk); #1;

        $display("------------------------------------------------------------------");
        $display("Programa terminado en %0d ciclos. Resultados:", ciclo);
        revisar("$8  suma",  dut.u_banco.regs[8],  32'd15);
        revisar("$9  i",     dut.u_banco.regs[9],  32'd0);
        revisar("Mem[0]",    dut.u_dmem.mem[0],    32'd15);
        revisar("$11 lw",    dut.u_banco.regs[11], 32'd15);
        revisar("$12 slt",   dut.u_banco.regs[12], 32'd1);
        revisar("$13 ori",   dut.u_banco.regs[13], 32'h00008001);
        revisar("$14 andi",  dut.u_banco.regs[14], 32'h00008001);
        revisar("$15 sub",   dut.u_banco.regs[15], 32'd0);
        revisar("$16 or",    dut.u_banco.regs[16], 32'd15);
        revisar("$18 and",   dut.u_banco.regs[18], 32'd1);
        revisar("$17 slti",  dut.u_banco.regs[17], 32'd1);
        $display("==================================================================");
        $display("Programa de integración: %0d PASS / %0d FAIL", pasan, fallan);
        $display("==================================================================");
        $finish;
    end

    initial begin
        #2000;
        $display("ERROR: el programa no llegó a la instrucción final (PC=%0d)", pc_actual);
        $finish;
    end
endmodule
