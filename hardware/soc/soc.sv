module soc #(
    parameter string ROM_IMAGE = "programs/boot.hex"
)(
    input logic clk,
    input logic reset,

    output logic halted,
    output logic [3:0] trap_cause,

    output logic [31:0] debug_pc,
    output logic debug_write_enable,
    output logic [4:0] debug_rd,
    output logic [31:0] debug_result
);

    logic [31:0] instruction;
    logic [31:0] instruction_address;
    logic instruction_fault;

    logic [31:0] data_address;
    logic [31:0] data_write;
    logic [31:0] data_read;
    logic [3:0] data_mask;

    logic data_read_enable;
    logic data_write_enable;
    logic data_fault;

    logic [31:0] rom_instruction;
    logic [31:0] ram_instruction;
    logic [31:0] rom_data;
    logic [31:0] ram_data;

    logic instruction_in_rom;
    logic instruction_in_ram;
    logic data_in_rom;
    logic data_in_ram;

    logic is_store;

    assign instruction_in_rom =
        instruction_address < 32'h00010000;

    assign instruction_in_ram =
        instruction_address >= 32'h80000000 &&
        instruction_address < 32'h81000000;

    assign data_in_rom =
        data_address < 32'h00010000;

    assign data_in_ram =
        data_address >= 32'h80000000 &&
        data_address < 32'h81000000;

    assign instruction =
        instruction_in_rom ? rom_instruction :
        instruction_in_ram ? ram_instruction :
        32'b0;

    assign instruction_fault =
        !instruction_in_rom && !instruction_in_ram;

    assign data_read =
        data_in_rom ? rom_data :
        data_in_ram ? ram_data :
        32'b0;

    assign is_store =
        instruction[6:0] == 7'b0100011;

    // Decode access permissions independently
    // of write_enable to avoid a feedback loop.
    assign data_fault =
        is_store ? !data_in_ram :
        !(data_in_ram || data_in_rom);

    rom #(
        .IMAGE(ROM_IMAGE)
    ) boot_rom (
        .instruction_address(instruction_address),
        .instruction_data(rom_instruction),
        .data_address(data_address),
        .data(rom_data)
    );

    ram main_memory (
        .clk(clk),
        .instruction_address(instruction_address),
        .instruction_data(ram_instruction),
        .address(data_address),
        .write_data(data_write),
        .write_mask(data_mask),
        .write_enable(
            data_write_enable && data_in_ram
        ),
        .read_data(ram_data)
    );

    cpu processor (
        .clk(clk),
        .reset(reset),

        .instruction(instruction),
        .instruction_fault(instruction_fault),
        .instruction_address(instruction_address),

        .data_address(data_address),
        .data_write(data_write),
        .data_mask(data_mask),
        .data_read_enable(data_read_enable),
        .data_write_enable(data_write_enable),
        .data_read(data_read),
        .data_fault(data_fault),

        .halted(halted),
        .trap_cause(trap_cause),

        .debug_write_enable(debug_write_enable),
        .debug_rd(debug_rd),
        .debug_result(debug_result)
    );

    assign debug_pc = instruction_address;

endmodule
