module alu (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [3:0] op,

    output logic [31:0] result,
    output logic zero,
    output logic negative,
    output logic carry,
    output logic overflow
);

    localparam OP_ADD  = 4'h0;
    localparam OP_SUB  = 4'h1;
    localparam OP_AND  = 4'h2;
    localparam OP_OR   = 4'h3;
    localparam OP_XOR  = 4'h4;
    localparam OP_SLL  = 4'h5;
    localparam OP_SRL  = 4'h6;
    localparam OP_SRA  = 4'h7;
    localparam OP_SLT  = 4'h8;
    localparam OP_SLTU = 4'h9;

    logic subtract;
    logic [31:0] arithmetic_b;
    logic [31:0] arithmetic_result;
    logic arithmetic_carry;

    assign subtract = (op == OP_SUB);

    assign arithmetic_b =
        b ^ {32{subtract}};

    adder #(.WIDTH(32)) arithmetic (
        .a(a),
        .b(arithmetic_b),
        .cin(subtract),
        .sum(arithmetic_result),
        .cout(arithmetic_carry)
    );

    always_comb begin
        result   = 32'b0;
        carry    = 1'b0;
        overflow = 1'b0;

        case (op)

            OP_ADD: begin
                result = arithmetic_result;
                carry  = arithmetic_carry;

                overflow =
                    (~(a[31] ^ b[31])) &
                    (a[31] ^ result[31]);
            end

            OP_SUB: begin
                result = arithmetic_result;
                carry  = arithmetic_carry;

                overflow =
                    (a[31] ^ b[31]) &
                    (a[31] ^ result[31]);
            end

            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;

            OP_SLL: result = a << b[4:0];
            OP_SRL: result = a >> b[4:0];

            OP_SRA:
                result = $signed(a) >>> b[4:0];

            OP_SLT:
                result = {31'b0,
                    ($signed(a) < $signed(b))};

            OP_SLTU:
                result = {31'b0, (a < b)};

            default: result = 32'b0;

        endcase
    end

    assign zero     = (result == 32'b0);
    assign negative = result[31];

endmodule

