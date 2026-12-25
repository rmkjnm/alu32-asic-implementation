module alu32 (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [3:0]  opcode,

    output reg  [31:0] Y,
    output reg         zero,
    output reg         carry,
    output reg         overflow
);

    reg [32:0] temp;

    always @(*) begin
        Y        = 32'b0;
        temp     = 33'b0;
        carry    = 1'b0;
        overflow = 1'b0;

        case (opcode)

            4'b0000: begin // ADD
                temp = {1'b0, A} + {1'b0, B};
                Y = temp[31:0];
                carry = temp[32];
                overflow = (~(A[31] ^ B[31])) & (Y[31] ^ A[31]);
            end

            4'b0001: begin // SUB
                temp = {1'b0, A} + {1'b0, ~B} + 33'd1;
                Y = temp[31:0];
                carry = temp[32]; // 1 = no borrow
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
