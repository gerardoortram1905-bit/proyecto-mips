`timescale 1ns/1ps
module Datapath #(
    parameter ARCHIVO_INSTR = "mem/instrucciones.mem",
    parameter ARCHIVO_REGS  = "mem/registros.mem",
    parameter ARCHIVO_DATOS = "mem/datos.mem"
)(
    input         clk,
    input         reset,
    output [31:0] pc_actual,
    output [31:0] instruccion,
    output [31:0] resultado_alu
);
    wire [31:0] pc, pc_plus4, pc_next, pc_branch_mux;
    wire [31:0] instr;
    wire [5:0]  opcode = instr[31:26];
    wire [4:0]  rs     = instr[25:21];
    wire [4:0]  rt     = instr[20:16];
    wire [4:0]  rd     = instr[15:11];
    wire [15:0] imm    = instr[15:0];
    wire [5:0]  funct  = instr[5:0];
    wire [25:0] target = instr[25:0];

    wire RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, Jump, ExtOp;
    wire [2:0] ALUOp;
    wire [2:0] alu_control;

    wire [4:0]  write_reg;
    wire [31:0] read_data1, read_data2, write_data;
    wire [31:0] imm_sign, imm_zero, imm_ext;
    wire [31:0] alu_b, alu_result;
    wire        zero;
    wire [31:0] mem_read_data;
    wire [31:0] branch_offset, branch_target, jump_address;
    wire        PCSrc;

    PC u_pc (
        .clk(clk), .reset(reset), .pc_in(pc_next), .pc_out(pc)
    );

    Sumador u_sum_pc4 (
        .a(pc), .b(32'd4), .y(pc_plus4)
    );

    MemInstrucciones #(.ARCHIVO(ARCHIVO_INSTR)) u_imem (
        .address(pc), .instruccion(instr)
    );

    UnidadControl u_control (
        .opcode(opcode),
        .RegDst(RegDst), .ALUSrc(ALUSrc), .MemtoReg(MemtoReg), .RegWrite(RegWrite),
        .MemRead(MemRead), .MemWrite(MemWrite), .Branch(Branch), .Jump(Jump),
        .ExtOp(ExtOp), .ALUOp(ALUOp)
    );

    Mux2a1 #(.N(5)) u_mux_regdst (
        .in0(rt), .in1(rd), .sel(RegDst), .out(write_reg)
    );

    BancoRegistros #(.ARCHIVO(ARCHIVO_REGS)) u_banco (
        .clk(clk), .RegWrite(RegWrite),
        .RA1(rs), .RA2(rt), .WA(write_reg), .DI(write_data),
        .DO1(read_data1), .DO2(read_data2)
    );

    sign_extend u_sign_ext (
        .in16(imm), .out32(imm_sign)
    );

    zero_extend u_zero_ext (
        .in16(imm), .out32(imm_zero)
    );

    Mux2a1 #(.N(32)) u_mux_extop (
        .in0(imm_zero), .in1(imm_sign), .sel(ExtOp), .out(imm_ext)
    );

    Mux2a1 #(.N(32)) u_mux_alusrc (
        .in0(read_data2), .in1(imm_ext), .sel(ALUSrc), .out(alu_b)
    );

    ALUControl u_alu_control (
        .ALUOp(ALUOp), .funct(funct), .alu_control(alu_control)
    );

    alu u_alu (
        .a(read_data1), .b(alu_b), .alu_control(alu_control),
        .alu_out(alu_result), .zero(zero)
    );

    MemDatos #(.ARCHIVO(ARCHIVO_DATOS)) u_dmem (
        .clk(clk), .read(MemRead), .write(MemWrite),
        .address(alu_result), .write_data(read_data2), .read_data(mem_read_data)
    );

    Mux2a1 #(.N(32)) u_mux_memtoreg (
        .in0(alu_result), .in1(mem_read_data), .sel(MemtoReg), .out(write_data)
    );

    ShiftLeft2 u_sl2_branch (
        .in(imm_sign), .out(branch_offset)
    );

    Sumador u_sum_branch (
        .a(pc_plus4), .b(branch_offset), .y(branch_target)
    );

    assign PCSrc = Branch & zero;

    Mux2a1 #(.N(32)) u_mux_branch (
        .in0(pc_plus4), .in1(branch_target), .sel(PCSrc), .out(pc_branch_mux)
    );

    Concatenador u_concat_jump (
        .target(target), .pc_plus4(pc_plus4), .jump_address(jump_address)
    );

    Mux2a1 #(.N(32)) u_mux_jump (
        .in0(pc_branch_mux), .in1(jump_address), .sel(Jump), .out(pc_next)
    );

    assign pc_actual     = pc;
    assign instruccion   = instr;
    assign resultado_alu = alu_result;
endmodule
