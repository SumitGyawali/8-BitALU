`timescale 1ns / 1ps

// Top-Level Modular 8-bit ALU
// Supported Operations:
//   3'b000 : ADD (a + b)
//   3'b001 : SUB (a - b)
//   3'b010 : AND (a & b)
//   3'b011 : OR  (a | b)
//   3'b100 : NOT (~a)
//   3'b101 : XOR (a ^ b)
module alu_8bit (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] opcode,
    output reg  [7:0] result,
    output wire       zero,
    output wire       negative,
    output reg        carry,
    output reg        overflow
);
    localparam [2:0] OP_ADD = 3'b000;
    localparam [2:0] OP_SUB = 3'b001;
    localparam [2:0] OP_AND = 3'b010;
    localparam [2:0] OP_OR  = 3'b011;
    localparam [2:0] OP_NOT = 3'b100;
    localparam [2:0] OP_XOR = 3'b101;

    wire       is_sub;
    wire [1:0] logic_sel;
    wire [7:0] arith_result;
    wire       arith_cout;
    wire       arith_overflow;
    wire [7:0] logic_result;

    assign is_sub    = (opcode == OP_SUB);
    assign logic_sel = (opcode == OP_AND) ? 2'b00 :
                       (opcode == OP_OR)  ? 2'b01 :
                       (opcode == OP_NOT) ? 2'b10 : 2'b11;

    adder_subtractor_8bit u_arith (
        .a        (a),
        .b        (b),
        .sub_en   (is_sub),
        .result   (arith_result),
        .cout     (arith_cout),
        .overflow (arith_overflow)
    );

    logic_unit_8bit u_logic (
        .a      (a),
        .b      (b),
        .op_sel (logic_sel),
        .result (logic_result)
    );

    always @(*) begin
        case (opcode)
            OP_ADD,
            OP_SUB: begin
                result   = arith_result;
                carry    = arith_cout;
                overflow = arith_overflow;
            end
            OP_AND,
            OP_OR,
            OP_NOT,
            OP_XOR: begin
                result   = logic_result;
                carry    = 1'b0;
                overflow = 1'b0;
            end
            default: begin
                result   = 8'b0000_0000;
                carry    = 1'b0;
                overflow = 1'b0;
            end
        endcase
    end

    assign zero     = (result == 8'b0000_0000);
    assign negative = result[7];
endmodule
