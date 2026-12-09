module full_adder (
    input logic a, 
    input logic b, 
    input logic cin, 
    output logic sum,
    output logic cout
);

    logic intermediate_sum; 
    logic carry1;
    logic carry2;

    half_adder ha1 (
        .a(a),
        .b(b),
        .sum(intermediate_sum),
        .carry(carry1)
    );

    half_adder ha2 (
        .a(intermediate_sum),
        .b(cin),
        .sum(sum),
        .carry(carry2)
    );

    assign cout = carry1 | carry2;

endmodule
