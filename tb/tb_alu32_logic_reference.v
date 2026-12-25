`timescale 1ns/1ps

module tb_alu32_logic_reference;

    reg [31:0] A, B;
    reg [3:0] opcode;

    wire [31:0] Y;
    wire zero, carry, overflow;

    reg [31:0] expected_y;
    integer i;
    integer errors = 0;
    integer tests = 0;

    reg [31:0] random_a, random_b;

    alu32 dut (
        .A(A), .B(B), .opcode(opcode),
        .Y(Y), .zero(zero),
        .carry(carry), .overflow(overflow)
    );

    task check_result;
        input [31:0] ref_y;
        input [8*20-1:0] operation_name;
        begin
            #1;
            tests = tests + 1;

            if (Y !== ref_y ||
                zero !== (ref_y == 32'b0) ||
                carry !== 1'b0 ||
                overflow !== 1'b0) begin

                errors = errors + 1;
                $display("FAIL: %0s A=%h B=%h", operation_name, A, B);
                $display("Expected Y=%h Z=%b C=0 V=0",
                         ref_y, (ref_y == 32'b0));
                $display("Actual   Y=%h Z=%b C=%b V=%b",
                         Y, zero, carry, overflow);
            end
        end
    endtask

    initial begin
        for (i = 0; i < 1000; i = i + 1) begin

            random_a = {$random, $random};
            random_b = {$random, $random};

            A = random_a;
            B = random_b;

            opcode = 4'b0010;
            expected_y = A & B;
            check_result(expected_y, "AND");

            opcode = 4'b0011;
            expected_y = A | B;
            check_result(expected_y, "OR");

            opcode = 4'b0100;
            expected_y = A ^ B;
            check_result(expected_y, "XOR");

            opcode = 4'b0101;
            expected_y = ~A;
            check_result(expected_y, "NOT");

            opcode = 4'b0110;
            expected_y = A << B[4:0];
            check_result(expected_y, "SLL");

            opcode = 4'b0111;
            expected_y = A >> B[4:0];
            check_result(expected_y, "SRL");

        end

        $display("--------------------------------");
        $display("Logic and shift tests: %0d", tests);
        $display("Failures: %0d", errors);

        if (errors == 0)
            $display("ALL LOGIC AND SHIFT TESTS PASSED");
        else
            $display("LOGIC AND SHIFT TESTS FAILED");

        $finish;
    end

endmodule
