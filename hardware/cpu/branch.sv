
module branch (
    input logic [31:0] a,
    input logic [31:0] b,
    input logic [2:0] funct3,

    output logic taken,
    output logic illegal
);

    always_comb begin
        taken = 1'b0;
        illegal = 1'b0;

        case (funct3)
            3'b000: taken = (a == b);
            3'b001: taken = (a != b);

            3'b100:
                taken = ($signed(a) < $signed(b));

            3'b101:
                taken = ($signed(a) >= $signed(b));

            3'b110: taken = (a < b);
            3'b111: taken = (a >= b);

            default: illegal = 1'b1;
        endcase
    end

endmodule
