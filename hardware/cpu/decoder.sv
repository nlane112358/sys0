module decoder (
    input logic [31:0] instruction,

    output logic [4:0] rs1,
    output logic [4:0] rs2,
    output logic [4:0] rd,

    output logic [31:0] immediate,
    output logic [3:0] alu_op,

    output logic use_immediate,
    output logic write_enable,
    output logic illegal
);

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = instruction[6:0];
    assign rd     = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1    = instruction[19:15];
    assign rs2    = instruction[24:20];
    assign funct7 = instruction[31:25];

    assign immediate = {
        {20{instruction[31]}},
        instruction[31:20]
    };

    always_comb begin
        alu_op        = 4'h0;
        use_immediate = 1'b0;
        write_enable  = 1'b0;
        illegal       = 1'b1;

        case (opcode)

            // Register arithmetic
            7'b0110011: begin
                if (funct7 == 7'b0000000) begin
                    illegal = 1'b0;

                    case (funct3)
                        3'b000: alu_op = 4'h0;
                        3'b001: alu_op = 4'h5;
                        3'b010: alu_op = 4'h8;
                        3'b011: alu_op = 4'h9;
                        3'b100: alu_op = 4'h4;
                        3'b101: alu_op = 4'h6;
                        3'b110: alu_op = 4'h3;
                        3'b111: alu_op = 4'h2;
                    endcase

                end else if (funct7 == 7'b0100000) begin
                    case (funct3)
                        3'b000: begin
                            alu_op = 4'h1;
                            illegal = 1'b0;
                        end
                        3'b101: begin
                            alu_op = 4'h7;
                            illegal = 1'b0;
                        end
                        default: illegal = 1'b1;
                    endcase
                end
            end

            // Immediate arithmetic
            7'b0010011: begin
                use_immediate = 1'b1;
                illegal = 1'b0;

                case (funct3)
                    3'b000: alu_op = 4'h0;
                    3'b010: alu_op = 4'h8;
                    3'b011: alu_op = 4'h9;
                    3'b100: alu_op = 4'h4;
                    3'b110: alu_op = 4'h3;
                    3'b111: alu_op = 4'h2;

                    3'b001: begin
                        alu_op = 4'h5;
                        illegal = (funct7 != 0);
                    end

                    3'b101: begin
                        case (funct7)
                            7'b0000000: alu_op = 4'h6;
                            7'b0100000: alu_op = 4'h7;
                            default: illegal = 1'b1;
                        endcase
                    end
                endcase
            end

            default: illegal = 1'b1;

        endcase

        write_enable = !illegal;
    end

endmodule

