module program_counter #(
    parameter RESET_ADDRESS = 32'h00000000
)(
    input logic clk,
    input logic reset,
    input logic enable,

    output logic [31:0] pc
);

    logic [31:0] next_pc;
    logic unused_carry;

    adder #(.WIDTH(32)) incrementer (
        .a(pc),
        .b(32'd4),
        .cin(1'b0),
        .sum(next_pc),
        .cout(unused_carry)
    );

    always_ff @(posedge clk) begin
        if (reset)
            pc <= RESET_ADDRESS;
        else if (enable)
            pc <= next_pc;
    end

endmodule

