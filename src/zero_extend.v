`timescale 1ns/1ps
module zero_extend(
    input  [15:0] in16,
    output [31:0] out32
);
    assign out32 = {16'b0000000000000000, in16};
endmodule
