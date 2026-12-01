`timescale 1ns/1ps
module ALUControl(
    input      [2:0] ALUOp,
    input      [5:0] funct,
    output reg [2:0] alu_control
);
    always @(*) begin
        case (ALUOp)
            3'b000: alu_control = 3'b010;
            3'b001: alu_control = 3'b110;
            3'b011: alu_control = 3'b000;
            3'b100: alu_control = 3'b001;
            3'b101: alu_control = 3'b111;
            3'b010: begin
                case (funct)
                    6'b100000: alu_control = 3'b010;
                    6'b100010: alu_control = 3'b110;
                    6'b100100: alu_control = 3'b000;
                    6'b100101: alu_control = 3'b001;
                    6'b101010: alu_control = 3'b111;
                    default:   alu_control = 3'b010;
                endcase
            end
            default: alu_control = 3'b010;
        endcase
    end
endmodule
