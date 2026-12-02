`timescale 1ns / 1ps

module tb_alu_8bit;
    reg  [7:0] a;
    reg  [7:0] b;
    reg  [2:0] opcode;
    wire [7:0] result;
    wire       zero;
    wire       negative;
    wire       carry;
    wire       overflow;

    localparam [2:0] OP_ADD = 3'b000;
    localparam [2:0] OP_SUB = 3'b001;
    localparam [2:0] OP_AND = 3'b010;
    localparam [2:0] OP_OR  = 3'b011;
    localparam [2:0] OP_NOT = 3'b100;
    localparam [2:0] OP_XOR = 3'b101;

    integer test_count;
    integer error_count;
    integer i;
    integer seed;

    alu_8bit dut (
        .a        (a),
        .b        (b),
        .opcode   (opcode),
        .result   (result),
        .zero     (zero),
        .negative (negative),
        .carry    (carry),
        .overflow (overflow)
    );

    task check_alu;
        input [7:0] in_a;
        input [7:0] in_b;
        input [2:0] in_op;
        input [8*8-1:0] label;
        reg [7:0] exp_res;
        reg       exp_zero;
        reg       exp_neg;
        reg       exp_carry;
        reg       exp_ovf;
        reg [8:0] sum_ext;
        begin
            a      = in_a;
            b      = in_b;
            opcode = in_op;
            #10;

            exp_carry = 1'b0;
            exp_ovf   = 1'b0;

            case (in_op)
                OP_ADD: begin
                    sum_ext   = {1'b0, in_a} + {1'b0, in_b};
                    exp_res   = sum_ext[7:0];
                    exp_carry = sum_ext[8];
                    exp_ovf   = (in_a[7] == in_b[7]) && (exp_res[7] != in_a[7]);
                end
                OP_SUB: begin
                    sum_ext   = {1'b0, in_a} + {1'b0, ~in_b} + 9'd1;
                    exp_res   = sum_ext[7:0];
                    exp_carry = sum_ext[8];
                    exp_ovf   = (in_a[7] != in_b[7]) && (exp_res[7] != in_a[7]);
                end
                OP_AND: begin
                    exp_res = in_a & in_b;
                end
                OP_OR: begin
                    exp_res = in_a | in_b;
                end
                OP_NOT: begin
                    exp_res = ~in_a;
                end
                OP_XOR: begin
                    exp_res = in_a ^ in_b;
                end
                default: begin
                    exp_res = 8'h00;
                end
            endcase

            exp_zero = (exp_res == 8'h00);
            exp_neg  = exp_res[7];

            test_count = test_count + 1;

            if (result   !== exp_res   ||
                zero     !== exp_zero  ||
                negative !== exp_neg   ||
                carry    !== exp_carry ||
                overflow !== exp_ovf) begin
                error_count = error_count + 1;
                $display("[FAIL] %0s | op=%b a=0x%02h b=0x%02h | got res=0x%02h Z=%b N=%b C=%b V=%b | exp res=0x%02h Z=%b N=%b C=%b V=%b",
                         label, in_op, in_a, in_b,
                         result, zero, negative, carry, overflow,
                         exp_res, exp_zero, exp_neg, exp_carry, exp_ovf);
            end
        end
    endtask

    initial begin
        $dumpfile("alu_8bit.vcd");
        $dumpvars(0, tb_alu_8bit);

        test_count  = 0;
        error_count = 0;
        seed        = 32'h2026_1202;

        // Directed tests: ADD
        check_alu(8'h00, 8'h00, OP_ADD, "ADD_ZERO");
        check_alu(8'h15, 8'h27, OP_ADD, "ADD_NORM");
        check_alu(8'hFF, 8'h01, OP_ADD, "ADD_CARRY");
        check_alu(8'h7F, 8'h01, OP_ADD, "ADD_POS_OVF");
        check_alu(8'h80, 8'h80, OP_ADD, "ADD_NEG_OVF");

        // Directed tests: SUB
        check_alu(8'h25, 8'h25, OP_SUB, "SUB_ZERO");
        check_alu(8'h50, 8'h20, OP_SUB, "SUB_POS");
        check_alu(8'h00, 8'h01, OP_SUB, "SUB_BORROW");
        check_alu(8'h7F, 8'hFF, OP_SUB, "SUB_POS_OVF");
        check_alu(8'h80, 8'h01, OP_SUB, "SUB_NEG_OVF");

        // Directed tests: AND
        check_alu(8'hAA, 8'h55, OP_AND, "AND_ZERO");
        check_alu(8'hF0, 8'h3C, OP_AND, "AND_MASK");
        check_alu(8'hFF, 8'hFF, OP_AND, "AND_ONES");

        // Directed tests: OR
        check_alu(8'h00, 8'h00, OP_OR,  "OR_ZERO");
        check_alu(8'hAA, 8'h55, OP_OR,  "OR_ALL");
        check_alu(8'h0F, 8'h30, OP_OR,  "OR_MIX");

        // Directed tests: NOT
        check_alu(8'h00, 8'h00, OP_NOT, "NOT_ZERO");
        check_alu(8'hFF, 8'h00, OP_NOT, "NOT_ONES");
        check_alu(8'hA5, 8'hFF, OP_NOT, "NOT_ALT");

        // Directed tests: XOR
        check_alu(8'hAA, 8'hAA, OP_XOR, "XOR_ZERO");
        check_alu(8'hAA, 8'h55, OP_XOR, "XOR_ALL");
        check_alu(8'hF0, 8'h3C, OP_XOR, "XOR_MIX");

        // Directed tests: Invalid opcode default
        check_alu(8'h12, 8'h34, 3'b110, "INV_OP_6");
        check_alu(8'h12, 8'h34, 3'b111, "INV_OP_7");

        // Randomized tests across all 6 valid opcodes
        for (i = 0; i < 200; i = i + 1) begin
            check_alu($random(seed) & 8'hFF,
                      $random(seed) & 8'hFF,
                      i % 6,
                      "RAND_TEST");
        end

        $display("========================================");
        $display("ALU Simulation Complete");
        $display("Total Tests : %0d", test_count);
        $display("Total Errors: %0d", error_count);
        if (error_count == 0)
            $display("STATUS: ALL TESTS PASSED");
        else
            $display("STATUS: TESTS FAILED");
        $display("========================================");

        $finish;
    end
endmodule
