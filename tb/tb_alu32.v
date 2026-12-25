`timescale 1ns/1ps

module tb_alu32;

    reg [31:0] A, B;
    reg [3:0] opcode;

    wire [31:0] Y;
    wire zero, carry, overflow;

    integer errors = 0;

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
        input [31:0] expected;
        input expected_carry;
        input expected_overflow;
        input [127:0] test_name;
        begin
            #1;
            if (Y !== expected ||
                carry !== expected_carry ||
                overflow !== expected_overflow ||
                zero !== (expected == 32'b0)) begin

                $display("FAIL: %0s", test_name);
                $display("Expected Y=%h C=%b V=%b Z=%b",
                         expected, expected_carry, expected_overflow,
                         (expected == 32'b0));
                $display("Actual   Y=%h C=%b V=%b Z=%b",
                         Y, carry, overflow, zero);
                errors = errors + 1;

            end else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin
        $dumpfile("simulation/alu32.vcd");
        $dumpvars(0, tb_alu32);

        // ADD
        A = 32'd10; B = 32'd20; opcode = 4'b0000;
        check_result(32'd30, 0, 0, "ADD normal");

        A = 32'hFFFFFFFF; B = 32'd1; opcode = 4'b0000;
        check_result(32'h00000000, 1, 0, "ADD carry");

        A = 32'h7FFFFFFF; B = 32'd1; opcode = 4'b0000;
        check_result(32'h80000000, 0, 1, "ADD overflow");

        // SUB
        A = 32'd20; B = 32'd10; opcode = 4'b0001;
        check_result(32'd10, 1, 0, "SUB normal");

        A = 32'd5; B = 32'd10; opcode = 4'b0001;
        check_result(32'hFFFFFFFB, 0, 0, "SUB borrow");

        A = 32'h80000000; B = 32'd1; opcode = 4'b0001;
        check_result(32'h7FFFFFFF, 1, 1, "SUB overflow");

        // LOGIC
        A = 32'hAAAAAAAA; B = 32'h55555555;
        opcode = 4'b0010;
        check_result(32'h00000000, 0, 0, "AND");

        opcode = 4'b0011;
        check_result(32'hFFFFFFFF, 0, 0, "OR");

        opcode = 4'b0100;
        check_result(32'hFFFFFFFF, 0, 0, "XOR");

        opcode = 4'b0101;
        check_result(32'h55555555, 0, 0, "NOT");

        // SHIFT
        A = 32'h00000001; B = 32'd4;
        opcode = 4'b0110;
        check_result(32'h00000010, 0, 0, "SLL");

        A = 32'h80000000; B = 32'd4;
        opcode = 4'b0111;
        check_result(32'h08000000, 0, 0, "SRL");

        // INVALID OPCODES
        A = 32'h12345678;
        B = 32'h87654321;

        opcode = 4'b1000;
        check_result(32'b0, 0, 0, "INVALID 1000");

        opcode = 4'b1001;
        check_result(32'b0, 0, 0, "INVALID 1001");

        opcode = 4'b1010;
        check_result(32'b0, 0, 0, "INVALID 1010");

        opcode = 4'b1011;
        check_result(32'b0, 0, 0, "INVALID 1011");

        opcode = 4'b1100;
        check_result(32'b0, 0, 0, "INVALID 1100");

        opcode = 4'b1101;
        check_result(32'b0, 0, 0, "INVALID 1101");

        opcode = 4'b1110;
        check_result(32'b0, 0, 0, "INVALID 1110");

        opcode = 4'b1111;
        check_result(32'b0, 0, 0, "INVALID 1111");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("FAILED TESTS: %0d", errors);

        $finish;
    end

endmodule
