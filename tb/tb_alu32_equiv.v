`timescale 1ns/1ps

module tb_alu32_equiv;

    reg [31:0] A, B;
    reg [3:0] opcode;

    wire [31:0] Y_ref, Y_mapped;
    wire zero_ref, zero_mapped;
    wire carry_ref, carry_mapped;
    wire overflow_ref, overflow_mapped;

    integer i, op, errors;
    reg [31:0] random_a, random_b;

    alu32 reference (
        .A(A), .B(B), .opcode(opcode),
        .Y(Y_ref), .zero(zero_ref),
        .carry(carry_ref), .overflow(overflow_ref)
    );

    alu32_mapped mapped (
        .A(A), .B(B), .opcode(opcode),
        .Y(Y_mapped), .zero(zero_mapped),
        .carry(carry_mapped), .overflow(overflow_mapped)
    );

    task compare_outputs;
    begin
        #2;
        if ({Y_ref, zero_ref, carry_ref, overflow_ref} !==
            {Y_mapped, zero_mapped, carry_mapped, overflow_mapped}) begin
            errors = errors + 1;
            if (errors <= 10) begin
                $display("MISMATCH: opcode=%b A=%h B=%h",
                         opcode, A, B);
                $display("RTL:    %h %b%b%b",
                         Y_ref, zero_ref, carry_ref, overflow_ref);
                $display("MAPPED: %h %b%b%b",
                         Y_mapped, zero_mapped,
                         carry_mapped, overflow_mapped);
            end
        end
    end
    endtask

    initial begin
        errors = 0;
        A = 0;
        B = 0;
        opcode = 0;

        for (op = 0; op < 16; op = op + 1) begin
            opcode = op;

            A = 32'h00000000; B = 32'h00000000;
            compare_outputs;

            A = 32'hFFFFFFFF; B = 32'h00000001;
            compare_outputs;

            A = 32'h7FFFFFFF; B = 32'h00000001;
            compare_outputs;

            A = 32'h80000000; B = 32'hFFFFFFFF;
            compare_outputs;

            A = 32'h12345678; B = 32'h87654321;
            compare_outputs;
        end

        for (i = 0; i < 10000; i = i + 1) begin
            random_a = {$random, $random};
            random_b = {$random, $random};
            A = random_a;
            B = random_b;
            opcode = i % 16;
            compare_outputs;
        end

        if (errors == 0)
            $display("PASS: All 10080 equivalence comparisons passed.");
        else
            $display("FAIL: %0d equivalence mismatches.", errors);

        $finish;
    end
endmodule
