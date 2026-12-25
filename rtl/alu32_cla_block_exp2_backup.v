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
    wire [7:0] block_p, block_g;
    wire [8:0] block_c;
    wire [31:0] arithmetic_result;
    wire [4:0] block_sum [0:7];

    assign is_sub = (opcode == 4'b0001);
    assign B_eff = B ^ {32{is_sub}};

    genvar k;
    generate
        for (k = 0; k < 8; k = k + 1) begin : CLA_BLOCKS
            wire [3:0] p_local;
            wire [3:0] g_local;

            assign p_local = A[4*k +: 4] ^ B_eff[4*k +: 4];
            assign g_local = A[4*k +: 4] & B_eff[4*k +: 4];

            assign block_p[k] = &p_local;

            assign block_g[k] =
                g_local[3] |
                (p_local[3] & g_local[2]) |
                (p_local[3] & p_local[2] & g_local[1]) |
                (p_local[3] & p_local[2] & p_local[1] & g_local[0]);

            assign block_sum[k] =
                {1'b0, A[4*k +: 4]} +
                {1'b0, B_eff[4*k +: 4]} +
                block_c[k];

            assign arithmetic_result[4*k +: 4] = block_sum[k][3:0];
        end
    endgenerate

    assign block_c[0] = is_sub;

    assign block_c[1] =
        block_g[0] | (block_p[0] & block_c[0]);

    assign block_c[2] =
        block_g[1] |
        (block_p[1] & block_g[0]) |
        (block_p[1] & block_p[0] & block_c[0]);

    assign block_c[3] =
        block_g[2] |
        (block_p[2] & block_g[1]) |
        (block_p[2] & block_p[1] & block_g[0]) |
        (block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[4] =
        block_g[3] |
        (block_p[3] & block_g[2]) |
        (block_p[3] & block_p[2] & block_g[1]) |
        (block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
        (block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[5] =
        block_g[4] |
        (block_p[4] & block_g[3]) |
        (block_p[4] & block_p[3] & block_g[2]) |
        (block_p[4] & block_p[3] & block_p[2] & block_g[1]) |
        (block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
        (block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[6] =
        block_g[5] |
        (block_p[5] & block_g[4]) |
        (block_p[5] & block_p[4] & block_g[3]) |
        (block_p[5] & block_p[4] & block_p[3] & block_g[2]) |
        (block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_g[1]) |
        (block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
        (block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[7] =
        block_g[6] |
        (block_p[6] & block_g[5]) |
        (block_p[6] & block_p[5] & block_g[4]) |
        (block_p[6] & block_p[5] & block_p[4] & block_g[3]) |
        (block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_g[2]) |
        (block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_g[1]) |
        (block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
        (block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);

    assign block_c[8] =
        block_g[7] |
        (block_p[7] & block_g[6]) |
        (block_p[7] & block_p[6] & block_g[5]) |
        (block_p[7] & block_p[6] & block_p[5] & block_g[4]) |
        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_g[3]) |
        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_g[2]) |
        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_g[1]) |
        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_g[0]) |
        (block_p[7] & block_p[6] & block_p[5] & block_p[4] & block_p[3] & block_p[2] & block_p[1] & block_p[0] & block_c[0]);


    always @(*) begin
        Y        = 32'b0;
        carry    = 1'b0;
        overflow = 1'b0;

        case (opcode)
            4'b0000: begin
                Y = arithmetic_result;
                carry = block_c[8];
                overflow = (~(A[31] ^ B[31])) & (Y[31] ^ A[31]);
            end

            4'b0001: begin
                Y = arithmetic_result;
                carry = block_c[8]; // 1 = no borrow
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
