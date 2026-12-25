`timescale 1ns/1ps

module tb_alu32_reference;

    reg [31:0] A, B;
    reg [3:0] opcode;

    wire [31:0] Y;
    wire zero, carry, overflow;

    reg [31:0] expected_y;
    reg expected_carry, expected_overflow, expected_zero;

    reg [32:0] unsigned_result;
    reg signed [63:0] signed_a, signed_b, signed_result;

    integer i;
    integer errors = 0;
    integer tests = 0;

    reg [31:0] random_a, random_b;

    alu32 dut (
        .A(A),
        .B(B),
        .opcode(opcode),
        .Y(Y),
        .zero(zero),
        .carry(carry),
        .overflow(overflow)
    );

    task check_result;
        input [31:0] ref_y;
        input ref_carry;
        input ref_overflow;
        input ref_zero;
        input [8*20-1:0] operation_name;

        begin
            #1;
            tests = tests + 1;

            if (Y !== ref_y ||
                carry !== ref_carry ||
                overflow !== ref_overflow ||
                zero !== ref_zero) begin

                errors = errors + 1;

                $display("FAIL: %0s", operation_name);
                $display("A=%h B=%h", A, B);
                $display("Expected Y=%h C=%b V=%b Z=%b",
                         ref_y, ref_carry, ref_overflow, ref_zero);
                $display("Actual   Y=%h C=%b V=%b Z=%b",
                         Y, carry, overflow, zero);
            end
        end
    endtask

    initial begin

        random_a = 32'h12345678;
        random_b = 32'h87654321;

        for (i = 0; i < 500; i = i + 1) begin

            random_a = {$random, $random};
            random_b = {$random, $random};

            A = random_a;
            B = random_b;

            // Independent ADD reference
            signed_a = $signed(A);
            signed_b = $signed(B);
            signed_result = signed_a + signed_b;

            unsigned_result = {1'b0, A} + {1'b0, B};

            expected_y = unsigned_result[31:0];
            expected_carry = unsigned_result[32];
            expected_overflow =
                (signed_result > 64'sh000000007FFFFFFF) ||
                (signed_result < -64'sh0000000080000000);
            expected_zero = (expected_y == 0);

            opcode = 4'b0000;

            check_result(expected_y, expected_carry,
                         expected_overflow, expected_zero, "ADD reference");

            // Independent SUB reference
            signed_result = signed_a - signed_b;

            unsigned_result = {1'b0, A} - {1'b0, B};

            expected_y = unsigned_result[31:0];
            expected_carry = (A >= B);
            expected_overflow =
                (signed_result > 64'sh000000007FFFFFFF) ||
                (signed_result < -64'sh0000000080000000);
            expected_zero = (expected_y == 0);

            opcode = 4'b0001;

            check_result(expected_y, expected_carry,
                         expected_overflow, expected_zero, "SUB reference");

        end

        $display("--------------------------------");
        $display("Independent reference tests: %0d", tests);
        $display("Failures: %0d", errors);

        if (errors == 0)
            $display("ALL REFERENCE TESTS PASSED");
        else
            $display("REFERENCE TESTS FAILED");

        $finish;
    end

endmodule
