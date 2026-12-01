`timescale 1ns/1ps
module alu(
    input      [31:0] a,
    input      [31:0] b,
    input      [2:0]  alu_control,
    output reg [31:0] alu_out,
    output            zero
);
    assign zero = (alu_out == 32'd0);

    always @(*) begin
        case (alu_control)
            3'b000: alu_out = a & b;
            3'b001: alu_out = a | b;
            3'b010: alu_out = a + b;
            3'b110: alu_out = a - b;
            3'b111: alu_out = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            default: alu_out = 32'd0;
        endcase
    end
endmodule
