`timescale 1ns/1ps
module MemDatos #(
    parameter ARCHIVO = "mem/datos.mem"
)(
    input         clk,
    input         read,
    input         write,
    input  [31:0] address,
    input  [31:0] write_data,
    output [31:0] read_data
);
    reg [31:0] mem [0:31];

    initial $readmemb(ARCHIVO, mem);

    assign read_data = read ? mem[address[6:2]] : 32'd0;

    always @(posedge clk) begin
        if (write)
            mem[address[6:2]] <= write_data;
    end
endmodule
