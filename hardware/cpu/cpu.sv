module cpu (
    input logic clk,
    input logic reset,

    // Instruction bus
    input logic [31:0] instruction,
    input logic instruction_fault,
    output logic [31:0] instruction_address,

    // Data bus
    output logic [31:0] data_address,
    output logic [31:0] data_write,
    output logic [3:0] data_mask,
    output logic data_read_enable,
    output logic data_write_enable,

    input logic [31:0] data_read,
    input logic data_fault,

    // Processor status
    output logic halted,
    output logic [3:0] trap_cause,

    // Debug interface
    output logic debug_write_enable,
    output logic [4:0] debug_rd,
    output logic [31:0] debug_result
);

    localparam TRAP_INSN_ALIGN = 4'd0;
    localparam TRAP_INSN_FAULT = 4'd1;
    localparam TRAP_ILLEGAL    = 4'd2;
    localparam TRAP_BREAKPOINT = 4'd3;
    localparam TRAP_LOAD_ALIGN = 4'd4;
    localparam TRAP_LOAD_FAULT = 4'd5;
    localparam TRAP_STORE_ALIGN = 4'd6;
    localparam TRAP_STORE_FAULT = 4'd7;
    localparam TRAP_ECALL = 4'd11;

    logic [6:0] opcode;
    logic [2:0] funct3;

    logic [4:0] rs1, rs2, rd;

    logic [31:0] a, b;
    logic [31:0] alu_b;
    logic [31:0] alu_result;

    logic [31:0] imm_i, imm_s, imm_b;
    logic [31:0] imm_u, imm_j;

    logic [31:0] pc_plus_four;
    logic [31:0] next_pc;
    logic [31:0] writeback;

    logic [31:0] decoder_imm;
    logic [3:0] alu_op;

    logic decoder_immediate;
    logic decoder_write;
    logic decoder_illegal;

    logic branch_taken;
    logic branch_illegal;

    logic [31:0] load_result;
    logic [31:0] store_result;
    logic [3:0] store_mask;

    logic memory_misaligned;
    logic memory_illegal;

    logic is_load;
    logic is_store;

    logic reg_write;
    logic illegal;
    logic breakpoint;
    logic ecall;

    logic trap;
    logic [3:0] cause;
    logic commit;

    logic unused_zero;
    logic unused_negative;
    logic unused_carry;
    logic unused_overflow;
    logic unused_pc_carry;

    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];

    assign is_load  = (opcode == 7'b0000011);
    assign is_store = (opcode == 7'b0100011);

    assign commit = !reset && !halted && !trap;

    // Reuse arithmetic decoder from Chapter 3.
    decoder decode_unit (
        .instruction(instruction),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .immediate(decoder_imm),
        .alu_op(alu_op),
        .use_immediate(decoder_immediate),
        .write_enable(decoder_write),
        .illegal(decoder_illegal)
    );

    immediate immediate_unit (
        .instruction(instruction),
        .imm_i(imm_i),
        .imm_s(imm_s),
        .imm_b(imm_b),
        .imm_u(imm_u),
        .imm_j(imm_j)
    );

    register_file registers (
        .clk(clk),
        .reset(reset),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_enable(commit && reg_write),
        .write_data(writeback),
        .read_data1(a),
        .read_data2(b)
    );

    mux #(.WIDTH(32)) operand_selector (
        .a(b),
        .b(decoder_imm),
        .select(decoder_immediate),
        .out(alu_b)
    );

    alu execution_unit (
        .a(a),
        .b(alu_b),
        .op(alu_op),
        .result(alu_result),
        .zero(unused_zero),
        .negative(unused_negative),
        .carry(unused_carry),
        .overflow(unused_overflow)
    );

    adder #(.WIDTH(32)) pc_incrementer (
        .a(instruction_address),
        .b(32'd4),
        .cin(1'b0),
        .sum(pc_plus_four),
        .cout(unused_pc_carry)
    );

    program_counter pc_unit (
        .clk(clk),
        .reset(reset),
        .enable(commit),
        .next_pc(next_pc),
        .pc(instruction_address)
    );

    branch branch_unit (
        .a(a),
        .b(b),
        .funct3(funct3),
        .taken(branch_taken),
        .illegal(branch_illegal)
    );

    assign data_address =
        a + (is_store ? imm_s : imm_i);

    load_store memory_unit (
        .address(data_address),
        .store_data(b),
        .read_data(data_read),
        .funct3(funct3),
        .is_store(is_store),
        .load_result(load_result),
        .write_data(store_result),
        .write_mask(store_mask),
        .misaligned(memory_misaligned),
        .illegal(memory_illegal)
    );

    // Main instruction control.
    always_comb begin
        next_pc    = pc_plus_four;
        writeback  = 32'b0;
        reg_write  = 1'b0;
        illegal    = 1'b0;
        breakpoint = 1'b0;
        ecall      = 1'b0;

        case (opcode)

            // Register and immediate arithmetic
            7'b0110011,
            7'b0010011: begin
                writeback = alu_result;
                reg_write = decoder_write;
                illegal = decoder_illegal;
            end

            // LUI
            7'b0110111: begin
                writeback = imm_u;
                reg_write = 1'b1;
            end

            // AUIPC
            7'b0010111: begin
                writeback =
                    instruction_address + imm_u;
                reg_write = 1'b1;
            end

            // JAL
            7'b1101111: begin
                writeback = pc_plus_four;
                reg_write = 1'b1;
                next_pc =
                    instruction_address + imm_j;
            end

            // JALR
            7'b1100111: begin
                illegal = (funct3 != 3'b000);
                writeback = pc_plus_four;
                reg_write = 1'b1;
                next_pc = (a + imm_i)
                        & 32'hFFFFFFFE;
            end

            // Conditional branches
            7'b1100011: begin
                illegal = branch_illegal;

                if (branch_taken)
                    next_pc =
                        instruction_address + imm_b;
            end

            // Loads
            7'b0000011: begin
                writeback = load_result;
                reg_write = 1'b1;
                illegal = memory_illegal;
            end

            // Stores
            7'b0100011: begin
                illegal = memory_illegal;
            end

            // FENCE: no-op for our ordered bus
            7'b0001111: begin
                illegal = (funct3 != 3'b000);
            end

            // SYSTEM
            7'b1110011: begin
                case (instruction)
                    32'h00100073: breakpoint = 1'b1;
                    32'h00000073: ecall = 1'b1;
                    default: illegal = 1'b1;
                endcase
            end

            default: illegal = 1'b1;

        endcase
    end

    // Requests are qualified before reaching the bus.
    assign data_read_enable =
        is_load && !reset && !halted &&
        !instruction_fault &&
        (instruction_address[1:0] == 0) &&
        !memory_illegal && !memory_misaligned;

    assign data_write = store_result;
    assign data_mask = store_mask;

    // A faulting instruction must not modify memory.
    assign data_write_enable =
        is_store && commit;

    // Exception detection.
    always_comb begin
        trap = 1'b1;
        cause = TRAP_ILLEGAL;

        if (instruction_address[1:0] != 0)
            cause = TRAP_INSN_ALIGN;

        else if (instruction_fault)
            cause = TRAP_INSN_FAULT;

        else if (illegal)
            cause = TRAP_ILLEGAL;

        else if (breakpoint)
            cause = TRAP_BREAKPOINT;

        else if (ecall)
            cause = TRAP_ECALL;

        else if (next_pc[1:0] != 0)
            cause = TRAP_INSN_ALIGN;

        else if (is_load && memory_misaligned)
            cause = TRAP_LOAD_ALIGN;

        else if (is_store && memory_misaligned)
            cause = TRAP_STORE_ALIGN;

        else if (is_load && data_fault)
            cause = TRAP_LOAD_FAULT;

        else if (is_store && data_fault)
            cause = TRAP_STORE_FAULT;

        else
            trap = 1'b0;
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            halted <= 1'b0;
            trap_cause <= 4'b0;
        end else if (!halted && trap) begin
            halted <= 1'b1;
            trap_cause <= cause;
        end
    end

    assign debug_write_enable =
        commit && reg_write && (rd != 0);

    assign debug_rd = rd;
    assign debug_result = writeback;

endmodule
