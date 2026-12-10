module program_counter #(
    parameter RESET_ADDRESS = 32'h00000000
)(
    input logic clk,
    input logic reset,
    input logic enable,

    input logic [31:0] next_pc,
    output logic [31:0] pc
);

    always_ff @(posedge clk) begin
        if (reset)
            pc <= RESET_ADDRESS;
        else if (enable)
            pc <= next_pc;
    end

endmodule


