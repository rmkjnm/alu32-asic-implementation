`timescale 1ns/1ps

module tb_alu32_random;

    reg [31:0] A, B;
    reg [3:0] opcode;

    wire [31:0] Y;
    wire zero, carry, overflow;

    reg [32:0] expected_temp;
    reg [31:0] expected_y;
    reg expected_carry, expected_overflow, expected_zero;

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

    initial begin
        // Reproducible random sequence
        random_a = 32'h12345678;
        random_b = 32'h87654321;

        for (i = 0; i < 500; i = i + 1) begin

            // Generate operands
            random_a = {$random, $random};
            random_b = {$random, $random};

            A = random_a;
            B = random_b;

            // ---------------- ADD ----------------
            opcode = 4'b0000;

            expected_temp = {1'b0, A} + {1'b0, B};
            expected_y = expected_temp[31:0];
            expected_carry = expected_temp[32];
            expected_overflow =
                (~(A[31] ^ B[31])) & (expected_y[31] ^ A[31]);
            expected_zero = (expected_y == 32'b0);

            #1;
            tests = tests + 1;

            if (Y !== expected_y ||
                carry !== expected_carry ||
                overflow !== expected_overflow ||
                zero !== expected_zero) begin

                errors = errors + 1;
                $display("ADD FAIL: A=%h B=%h", A, B);
            end

            // ---------------- SUB ----------------
            opcode = 4'b0001;

            expected_temp = {1'b0, A} + {1'b0, ~B} + 33'd1;
            expected_y = expected_temp[31:0];
            expected_carry = expected_temp[32];
            expected_overflow =
                (A[31] ^ B[31]) & (expected_y[31] ^ A[31]);
            expected_zero = (expected_y == 32'b0);

            #1;
            tests = tests + 1;

            if (Y !== expected_y ||
                carry !== expected_carry ||
                overflow !== expected_overflow ||
                zero !== expected_zero) begin

                errors = errors + 1;
                $display("SUB FAIL: A=%h B=%h", A, B);
            end
        end

        $display("--------------------------------");
        $display("Random arithmetic tests: %0d", tests);
        $display("Failures: %0d", errors);

        if (errors == 0)
            $display("ALL RANDOM TESTS PASSED");
        else
            $display("RANDOM TESTS FAILED");

        $finish;
    end

endmodule
