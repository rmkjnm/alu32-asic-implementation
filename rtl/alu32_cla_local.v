module alu32 (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [3:0]  opcode,
    output reg  [31:0] Y,
    output reg         zero,
    output reg         carry,
    output reg         overflow
);

    wire is_sub;
    wire [31:0] B_eff;
    wire [31:0] p, g;
    wire [7:0] block_p, block_g;
    wire [8:0] block_c;
    wire [32:0] c;
    wire [31:0] arithmetic_result;

    assign is_sub = (opcode == 4'b0001);

    // Experiment 1: locally expressed subtraction decode
    wire [7:0] is_sub_local;

    genvar d;
    generate
        for (d = 0; d < 8; d = d + 1) begin : LOCAL_SUB_DECODE
            assign is_sub_local[d] = (opcode == 4'b0001);
            assign B_eff[4*d +: 4] =
                B[4*d +: 4] ^ {4{is_sub_local[d]}};
        end
    endgenerate

    assign p = A ^ B_eff;
    assign g = A & B_eff;

    assign block_c[0] = is_sub;

    // Group propagate and generate for eight 4-bit blocks
    genvar k;
    generate
        for (k = 0; k < 8; k = k + 1) begin : CLA_BLOCKS
            assign block_p[k] = &p[4*k +: 4];

            assign block_g[k] =
                g[4*k+3] |
                (p[4*k+3] & g[4*k+2]) |
                (p[4*k+3] & p[4*k+2] & g[4*k+1]) |
                (p[4*k+3] & p[4*k+2] & p[4*k+1] & g[4*k]);

            // Carry propagation inside each 4-bit block
            assign c[4*k] = block_c[k];

            assign c[4*k+1] =
                g[4*k] | (p[4*k] & c[4*k]);

            assign c[4*k+2] =
                g[4*k+1] |
                (p[4*k+1] & g[4*k]) |
                (p[4*k+1] & p[4*k] & c[4*k]);

            assign c[4*k+3] =
                g[4*k+2] |
                (p[4*k+2] & g[4*k+1]) |
                (p[4*k+2] & p[4*k+1] & g[4*k]) |
                (p[4*k+2] & p[4*k+1] & p[4*k] & c[4*k]);
        end
    endgenerate

    // Lookahead carries between the eight blocks
    assign block_c[1] = block_g[0] |
                        (block_p[0] & block_c[0]);

    assign block_c[2] = block_g[1] |
                        (block_p[1] & block_g[0]) |
                        (block_p[1] & block_p[0] & block_c[0]);

    assign block_c[3] = block_g[2] |
                        (block_p[2] & block_g[1]) |
                        (block_p[2] & block_p[1] & block_g[0]) |
                        (block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[4] = block_g[3] |
                        (block_p[3] & block_g[2]) |
                        (block_p[3] & block_p[2] & block_g[1]) |
                        (block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
                        (block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[5] = block_g[4] |
                        (block_p[4] & block_g[3]) |
                        (block_p[4] & block_p[3] & block_g[2]) |
                        (block_p[4] & block_p[3] & block_p[2] & block_g[1]) |
                        (block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
                        (block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[6] = block_g[5] |
                        (block_p[5] & block_g[4]) |
                        (block_p[5] & block_p[4] & block_g[3]) |
                        (block_p[5] & block_p[4] & block_p[3] & block_g[2]) |
                        (block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_g[1]) |
                        (block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
                        (block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[7] = block_g[6] |
                        (block_p[6] & block_g[5]) |
                        (block_p[6] & block_p[5] & block_g[4]) |
                        (block_p[6] & block_p[5] & block_p[4] & block_g[3]) |
                        (block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_g[2]) |
                        (block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_g[1]) |
                        (block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
                        (block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[8] = block_g[7] |
                        (block_p[7] & block_g[6]) |
                        (block_p[7] & block_p[6] & block_g[5]) |
                        (block_p[7] & block_p[6] & block_p[5] & block_g[4]) |
                        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_g[3]) |
                        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_g[2]) |
                        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_g[1]) |
                        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
                        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign c[32] = block_c[8];
    assign arithmetic_result = p ^ c[31:0];

    always @(*) begin
        Y        = 32'b0;
        carry    = 1'b0;
        overflow = 1'b0;

        case (opcode)
            4'b0000: begin
                Y = arithmetic_result;
                carry = c[32];
                overflow = (~(A[31] ^ B[31])) & (Y[31] ^ A[31]);
            end

            4'b0001: begin
                Y = arithmetic_result;
                carry = c[32]; // 1 = no borrow
                overflow = (A[31] ^ B[31]) & (Y[31] ^ A[31]);
            end

            4'b0010: Y = A & B;
            4'b0011: Y = A | B;
            4'b0100: Y = A ^ B;
            4'b0101: Y = ~A;
            4'b0110: Y = A << B[4:0];
            4'b0111: Y = A >> B[4:0];

            default: Y = 32'b0;
        endcase

        zero = (Y == 32'b0);
    end

endmodule
