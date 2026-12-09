module counter #(
    parameter WIDTH = 32
)(
    input  logic clk,
    input  logic reset,
    input  logic enable,
    output logic [WIDTH-1:0] count
);

    logic [WIDTH-1:0] next_count;
    logic unused_carry;

    adder #(.WIDTH(WIDTH)) incrementer (
        .a(count),
        .b({{(WIDTH-1){1'b0}}, 1'b1}),
        .cin(1'b0),
        .sum(next_count),
        .cout(unused_carry)
    );

    register #(.WIDTH(WIDTH)) storage (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .d(next_count),
        .q(count)
    );

endmodule

