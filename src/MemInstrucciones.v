`timescale 1ns/1ps
module MemInstrucciones #(
    parameter ARCHIVO = "mem/instrucciones.mem"
)(
    input  [31:0] address,
    output [31:0] instruccion
);
    reg [31:0] mem [0:31];

    initial $readmemb(ARCHIVO, mem);

    assign instruccion = mem[address[6:2]];
endmodule
