module ram #(
    parameter integer WORDS = 4194304
)(
    input logic clk,

    input logic [31:0] instruction_address,
    output logic [31:0] instruction_data,

    input logic [31:0] address,
    input logic [31:0] write_data,
    input logic [3:0] write_mask,
    input logic write_enable,

    output logic [31:0] read_data
);

    logic [31:0] memory [0:WORDS-1];

    localparam INDEX_BITS = $clog2(WORDS);

    logic [INDEX_BITS-1:0] index;
    logic [INDEX_BITS-1:0] instruction_index;

    assign index = address[INDEX_BITS+1:2];

    assign instruction_index =
        instruction_address[INDEX_BITS+1:2];

    assign read_data = memory[index];

    assign instruction_data =
        memory[instruction_index];

    always_ff @(posedge clk) begin
        if (write_enable) begin
            for (int i = 0; i < 4; i++) begin
                if (write_mask[i])
                    memory[index][i*8 +: 8]
                        <= write_data[i*8 +: 8];
            end
        end
    end

endmodule
