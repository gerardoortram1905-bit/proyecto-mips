`timescale 1ns/1ps
// Testbench de la Parte B: instrucciones tipo I (addi, slti, andi, ori, lw, sw, beq).
// Cada caso parte del estado inicial documentado (mem/registros.mem y mem/datos.mem),
// carga UNA instrucción en la memoria de instrucciones, da un flanco de reloj y
// compara el resultado esperado contra el obtenido.
//
// Orden de los controles mostrados:
// RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch Jump ExtOp ALUOp[2:0]
module tb_tipoI;
    reg clk = 0;
    reg reset = 0;

    wire [31:0] pc_actual, instruccion, resultado_alu;

    Datapath dut (
        .clk(clk), .reset(reset),
        .pc_actual(pc_actual), .instruccion(instruccion), .resultado_alu(resultado_alu)
    );

    wire [11:0] controles = {dut.RegDst, dut.ALUSrc, dut.MemtoReg, dut.RegWrite,
                             dut.MemRead, dut.MemWrite, dut.Branch, dut.Jump,
                             dut.ExtOp, dut.ALUOp};

    localparam [11:0] CTRL_ADDI = 12'b0101_0000_1000, CTRL_SLTI = 12'b0101_0000_1101;
    localparam [11:0] CTRL_ANDI = 12'b0101_0000_0011, CTRL_ORI  = 12'b0101_0000_0100;
    localparam [11:0] CTRL_LW   = 12'b0111_1000_1000, CTRL_SW   = 12'b0100_0100_1000;
    localparam [11:0] CTRL_BEQ  = 12'b0000_0010_1001;
    localparam [11:0] TODO      = 12'b1111_1111_1111, MASK_SW_BEQ = 12'b0101_1111_1111;

    integer pasan = 0, fallan = 0;
    reg     caso_ok;

    function [8*12-1:0] bits_x(input [11:0] valor, input [11:0] mascara);
        integer i;
        begin
            for (i = 0; i < 12; i = i + 1)
                bits_x[8*i +: 8] = mascara[i] ? (valor[i] ? "1" : "0") : "x";
        end
    endfunction

    task estado_inicial;
        begin
            $readmemb("mem/registros.mem", dut.u_banco.regs);
            $readmemb("mem/datos.mem", dut.u_dmem.mem);
        end
    endtask

    task caso(input [8*4-1:0] id, input [8*20-1:0] asm, input [31:0] pc0,
              input [31:0] instr, input [11:0] ctrl_esp, input [11:0] mascara);
        begin
            caso_ok = 1'b1;
            clk = 0;
            estado_inicial;
            dut.u_imem.mem[pc0[6:2]] = instr;
            dut.u_pc.pc_out = pc0;
            #10;
            $display("------------------------------------------------------------------");
            $display("[%0s] %0s   codigo=0x%08h   PC inicial=0x%08h", id, asm, instr, pc0);
            if ((controles & mascara) === (ctrl_esp & mascara))
                $display("     controles  esperado=%0s  obtenido=%b  OK", bits_x(ctrl_esp, mascara), controles);
            else begin
                $display("     controles  esperado=%0s  obtenido=%b  ERROR", bits_x(ctrl_esp, mascara), controles);
                caso_ok = 1'b0;
            end
            $display("     ALU=0x%08h  zero=%b  siguiente PC=0x%08h", resultado_alu, dut.zero, dut.pc_next);
            clk = 1;
            #10;
            clk = 0;
            #10;
        end
    endtask

    task revisar_reg(input [4:0] n, input [31:0] esperado);
        reg [31:0] obtenido;
        begin
            obtenido = dut.u_banco.regs[n];
            if (obtenido === esperado)
                $display("     $%0d  esperado=%0d (0x%08h)  obtenido=%0d (0x%08h)  OK",
                         n, $signed(esperado), esperado, $signed(obtenido), obtenido);
            else begin
                $display("     $%0d  esperado=%0d (0x%08h)  obtenido=%0d (0x%08h)  ERROR",
                         n, $signed(esperado), esperado, $signed(obtenido), obtenido);
                caso_ok = 1'b0;
            end
        end
    endtask

    task revisar_mem(input [31:0] direccion, input [31:0] esperado);
        reg [31:0] obtenido;
        begin
            obtenido = dut.u_dmem.mem[direccion[6:2]];
            if (obtenido === esperado)
                $display("     Mem[%0d] (palabra %0d)  esperado=%0d  obtenido=%0d  OK",
                         direccion, direccion[6:2], $signed(esperado), $signed(obtenido));
            else begin
                $display("     Mem[%0d] (palabra %0d)  esperado=%0d  obtenido=%0d  ERROR",
                         direccion, direccion[6:2], $signed(esperado), $signed(obtenido));
                caso_ok = 1'b0;
            end
        end
    endtask

    task revisar_cero;
        begin
            if (dut.u_banco.regs[0] === 32'd0)
                $display("     $0  esperado=0  obtenido=%0d  OK (la escritura se descarta)", dut.u_banco.regs[0]);
            else begin
                $display("     $0  esperado=0  obtenido=%0d  ERROR", dut.u_banco.regs[0]);
                caso_ok = 1'b0;
            end
        end
    endtask

    task revisar_pc(input [31:0] esperado);
        begin
            if (pc_actual === esperado)
                $display("     PC  esperado=0x%08h  obtenido=0x%08h  OK", esperado, pc_actual);
            else begin
                $display("     PC  esperado=0x%08h  obtenido=0x%08h  ERROR", esperado, pc_actual);
                caso_ok = 1'b0;
            end
        end
    endtask

    task cerrar;
        begin
            if (caso_ok) begin
                pasan = pasan + 1;
                $display("     >>> PASS");
            end else begin
                fallan = fallan + 1;
                $display("     >>> FAIL");
            end
        end
    endtask

    initial begin
        $dumpfile("tb_tipoI.vcd");
        $dumpvars(0, tb_tipoI);

        reset = 1; #5; reset = 0; #5;

        caso("B1", "addi $12, $0, 10", 32'd0, 32'h200C000A, CTRL_ADDI, TODO);
        revisar_reg(12, 32'd10); revisar_pc(32'd4); cerrar;

        caso("B2", "addi $13, $1, -3", 32'd0, 32'h202DFFFD, CTRL_ADDI, TODO);
        revisar_reg(13, 32'd12); revisar_pc(32'd4); cerrar;

        caso("B3", "slti $14, $10, -1", 32'd0, 32'h294EFFFF, CTRL_SLTI, TODO);
        revisar_reg(14, 32'd1); revisar_pc(32'd4); cerrar;

        caso("B4", "slti $15, $1, -1", 32'd0, 32'h282FFFFF, CTRL_SLTI, TODO);
        revisar_reg(15, 32'd0); revisar_pc(32'd4); cerrar;

        caso("B5", "andi $16, $6, 0x8F0F", 32'd0, 32'h30D08F0F, CTRL_ANDI, TODO);
        revisar_reg(16, 32'h00000608); revisar_pc(32'd4); cerrar;

        caso("B6", "ori $17, $6, 0x8000", 32'd0, 32'h34D18000, CTRL_ORI, TODO);
        revisar_reg(17, 32'h1234D678); revisar_pc(32'd4); cerrar;

        caso("B7", "lw $18, 8($20)", 32'd0, 32'h8E920008, CTRL_LW, TODO);
        revisar_reg(18, 32'd700); revisar_pc(32'd4); cerrar;

        caso("B8", "sw $2, 4($20)", 32'd0, 32'hAE820004, CTRL_SW, MASK_SW_BEQ);
        revisar_mem(32'd20, 32'd27); revisar_reg(2, 32'd27); revisar_pc(32'd4); cerrar;

        caso("B9", "beq $1, $21, 3", 32'd12, 32'h10350003, CTRL_BEQ, MASK_SW_BEQ);
        revisar_pc(32'd28); cerrar;

        caso("B10", "beq $1, $2, 3", 32'd12, 32'h10220003, CTRL_BEQ, MASK_SW_BEQ);
        revisar_pc(32'd16); cerrar;

        caso("B11", "beq $1, $21, -2", 32'd40, 32'h1035FFFE, CTRL_BEQ, MASK_SW_BEQ);
        revisar_pc(32'd36); cerrar;

        $display("==================================================================");
        $display("Parte B (tipo I): %0d PASS / %0d FAIL", pasan, fallan);
        $display("==================================================================");
        $finish;
    end
endmodule
