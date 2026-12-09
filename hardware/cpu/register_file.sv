module register_file (
    input logic clk,
    input logic reset,

    input logic [4:0] rs1,
    input logic [4:0] rs2,
    input logic [4:0] rd,

    input logic write_enable,
    input logic [31:0] write_data,

    output logic [31:0] read_data1,
    output logic [31:0] read_data2
);

    logic [31:0] registers [0:31];

    assign read_data1 =
        (rs1 == 0) ? 32'b0 : registers[rs1];

    assign read_data2 =
        (rs2 == 0) ? 32'b0 : registers[rs2];

    always_ff @(posedge clk) begin
        if (reset) begin
            for (int i = 0; i < 32; i++)
                registers[i] <= 32'b0;
        end else if (write_enable && rd != 0) begin
            registers[rd] <= write_data;
        end
    end

endmodule

