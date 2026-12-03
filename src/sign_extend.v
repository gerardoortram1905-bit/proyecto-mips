`timescale 1ns/1ps
module sign_extend(
    input      [15:0] in16,
    output reg [31:0] out32
);
    always @(*) begin
        if (in16[15])
            out32 = {16'b1111111111111111, in16};
        else
            out32 = {16'b0000000000000000, in16};
    end
endmodule
