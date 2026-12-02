`timescale 1ns / 1ps

// 8-bit Structural Ripple-Carry Adder / Subtractor
// When sub_en = 0: result = a + b
// When sub_en = 1: result = a - b (two's complement: a + ~b + 1)
module adder_subtractor_8bit (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       sub_en,
    output wire [7:0] result,
    output wire       cout,
    output wire       overflow
);
    wire [7:0] b_eff;
    wire [8:0] carry;

    assign carry[0] = sub_en;
    assign b_eff    = b ^ {8{sub_en}};

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : gen_fa
            full_adder u_fa (
                .a    (a[i]),
                .b    (b_eff[i]),
                .cin  (carry[i]),
                .sum  (result[i]),
                .cout (carry[i + 1])
            );
        end
    endgenerate

    assign cout     = carry[8];
    assign overflow = carry[7] ^ carry[8];
endmodule
