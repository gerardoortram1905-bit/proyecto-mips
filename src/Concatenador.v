`timescale 1ns/1ps
module Concatenador(
    input  [25:0] target,
    input  [31:0] pc_plus4,
    output [31:0] jump_address
);
    wire [27:0] target_sl2;

    assign target_sl2   = {target, 2'b00};
    assign jump_address = {pc_plus4[31:28], target_sl2};
endmodule
