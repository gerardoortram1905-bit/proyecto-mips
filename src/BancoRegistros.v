`timescale 1ns/1ps
module BancoRegistros #(
    parameter ARCHIVO = "mem/registros.mem"
)(
    input         clk,
    input         RegWrite,
    input  [4:0]  RA1,
    input  [4:0]  RA2,
    input  [4:0]  WA,
    input  [31:0] DI,
    output [31:0] DO1,
    output [31:0] DO2
);
    reg [31:0] regs [0:31];

    initial $readmemb(ARCHIVO, regs);

    assign DO1 = (RA1 == 5'd0) ? 32'd0 : regs[RA1];
    assign DO2 = (RA2 == 5'd0) ? 32'd0 : regs[RA2];

    always @(posedge clk) begin
        if (RegWrite && WA != 5'd0)
            regs[WA] <= DI;
    end
endmodule
