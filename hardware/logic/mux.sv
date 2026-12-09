module mux #(
    parameter WIDTH = 32
)(
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic select,
    output logic [WIDTH-1:0] out
);

    assign out = (a & {WIDTH{~select}})
               | (b & {WIDTH{select}});

endmodule
