`timescale 1ns / 1ps

// 8-bit Logic Unit supporting AND, OR, NOT, and XOR operations
module logic_unit_8bit (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [1:0] op_sel,
    output reg  [7:0] result
);
    localparam [1:0] LOGIC_AND = 2'b00;
    localparam [1:0] LOGIC_OR  = 2'b01;
    localparam [1:0] LOGIC_NOT = 2'b10;
    localparam [1:0] LOGIC_XOR = 2'b11;

    always @(*) begin
        case (op_sel)
            LOGIC_AND: result = a & b;
            LOGIC_OR:  result = a | b;
            LOGIC_NOT: result = ~a;
            LOGIC_XOR: result = a ^ b;
            default:   result = 8'b0000_0000;
        endcase
    end
endmodule
