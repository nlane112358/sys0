module cpu (
    input logic clk,
    input logic reset,

    input logic [31:0] instruction,
    output logic [31:0] instruction_address,

    output logic halted,

    output logic debug_write_enable,
    output logic [4:0] debug_rd,
    output logic [31:0] debug_result
);

    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;

    logic [31:0] operand_a;
    logic [31:0] register_b;
    logic [31:0] operand_b;
    logic [31:0] immediate;
    logic [31:0] result;

    logic [3:0] alu_op;
    logic use_immediate;
    logic write_enable;
    logic illegal;
    logic commit;

    logic unused_zero;
    logic unused_negative;
    logic unused_carry;
    logic unused_overflow;

    assign commit =
        write_enable && !halted && !reset;

    program_counter pc_unit (
        .clk(clk),
        .reset(reset),
        .enable(!halted && !illegal),
        .pc(instruction_address)
    );

    decoder decode_unit (
        .instruction(instruction),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .immediate(immediate),
        .alu_op(alu_op),
        .use_immediate(use_immediate),
        .write_enable(write_enable),
        .illegal(illegal)
    );

    register_file registers (
        .clk(clk),
        .reset(reset),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_enable(commit),
        .write_data(result),
        .read_data1(operand_a),
        .read_data2(register_b)
    );

    mux #(.WIDTH(32)) operand_selector (
        .a(register_b),
        .b(immediate),
        .select(use_immediate),
        .out(operand_b)
    );

    alu execution_unit (
        .a(operand_a),
        .b(operand_b),
        .op(alu_op),
        .result(result),
        .zero(unused_zero),
        .negative(unused_negative),
        .carry(unused_carry),
        .overflow(unused_overflow)
    );

    always_ff @(posedge clk) begin
        if (reset)
            halted <= 1'b0;
        else if (illegal)
            halted <= 1'b1;
    end

    assign debug_write_enable = commit && rd != 0;
    assign debug_rd = rd;
    assign debug_result = result;

endmodule

