`timescale 1ns/1ps
// Testbench de la Parte A: instrucciones tipo R (add, sub, and, or, slt) y tipo J (j).
// Cada caso parte del estado inicial documentado (mem/registros.mem y mem/datos.mem),
// carga UNA instrucción en la memoria de instrucciones, da un flanco de reloj y
// compara el resultado esperado contra el obtenido.
//
// Orden de los controles mostrados:
// RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch Jump ExtOp ALUOp[2:0]
module tb_tipoR_J;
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

    localparam [11:0] CTRL_R = 12'b1001_0000_0010, MASK_R = 12'b1111_1111_0111;
    localparam [11:0] CTRL_J = 12'b0000_0001_0000, MASK_J = 12'b0001_1111_0000;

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
        $dumpfile("tb_tipoR_J.vcd");
        $dumpvars(0, tb_tipoR_J);

        reset = 1; #5; reset = 0; #5;

        caso("A1", "add $3, $1, $2", 32'd0, 32'h00221820, CTRL_R, MASK_R);
        revisar_reg(3, 32'd42); revisar_pc(32'd4); cerrar;

        caso("A2", "sub $4, $1, $2", 32'd0, 32'h00222022, CTRL_R, MASK_R);
        revisar_reg(4, -32'd12); revisar_pc(32'd4); cerrar;

        caso("A3", "and $5, $6, $7", 32'd0, 32'h00C72824, CTRL_R, MASK_R);
        revisar_reg(5, 32'h02040078); revisar_pc(32'd4); cerrar;

        caso("A4", "or $8, $6, $7", 32'd0, 32'h00C74025, CTRL_R, MASK_R);
        revisar_reg(8, 32'h1F3F56FF); revisar_pc(32'd4); cerrar;

        caso("A5", "slt $9, $10, $1", 32'd0, 32'h0141482A, CTRL_R, MASK_R);
        revisar_reg(9, 32'd1); revisar_pc(32'd4); cerrar;

        caso("A6", "slt $11, $1, $10", 32'd0, 32'h002A582A, CTRL_R, MASK_R);
        revisar_reg(11, 32'd0); revisar_pc(32'd4); cerrar;

        caso("A7", "add $0, $1, $2", 32'd0, 32'h00220020, CTRL_R, MASK_R);
        revisar_cero; revisar_pc(32'd4); cerrar;

        caso("A8", "j 10", 32'd8, 32'h0800000A, CTRL_J, MASK_J);
        revisar_pc(32'd40); revisar_reg(1, 32'd15); cerrar;

        caso("A9", "j 3", 32'h10000004, 32'h08000003, CTRL_J, MASK_J);
        revisar_pc(32'h1000000C); cerrar;

        $display("==================================================================");
        $display("Parte A (tipo R y J): %0d PASS / %0d FAIL", pasan, fallan);
        $display("==================================================================");
        $finish;
    end
endmodule
