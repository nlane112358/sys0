module rom #(
    parameter integer WORDS = 16384,
    parameter string IMAGE = "programs/boot.hex"
)(
    input logic [31:0] instruction_address,
    output logic [31:0] instruction_data,

    input logic [31:0] data_address,
    output logic [31:0] data
);

    logic [31:0] memory [0:WORDS-1];

    localparam INDEX_BITS = $clog2(WORDS);

    initial begin
        for (int i = 0; i < WORDS; i++)
            memory[i] = 32'b0;

        $readmemh(IMAGE, memory);
    end

    assign instruction_data =
        memory[instruction_address[INDEX_BITS+1:2]];

    assign data =
        memory[data_address[INDEX_BITS+1:2]];

endmodule
