
module load_store (
    input logic [31:0] address,
    input logic [31:0] store_data,
    input logic [31:0] read_data,
    input logic [2:0] funct3,
    input logic is_store,

    output logic [31:0] load_result,
    output logic [31:0] write_data,
    output logic [3:0] write_mask,

    output logic misaligned,
    output logic illegal
);

    logic [31:0] shifted;
    logic [4:0] shift_amount;

    assign shift_amount = {address[1:0], 3'b000};
    assign shifted = read_data >> shift_amount;

    always_comb begin
        load_result = 32'b0;
        write_data = store_data << shift_amount;
        write_mask = 4'b0000;
        misaligned = 1'b0;
        illegal = 1'b0;

        if (is_store) begin
            case (funct3)
                // SB
                3'b000:
                    write_mask = 4'b0001 << address[1:0];

                // SH
                3'b001: begin
                    misaligned = address[0];
                    write_mask = 4'b0011 << address[1:0];
                end

                // SW
                3'b010: begin
                    misaligned = (address[1:0] != 0);
                    write_mask = 4'b1111;
                end

                default: illegal = 1'b1;
            endcase

        end else begin
            case (funct3)
                // LB
                3'b000:
                    load_result = {
                        {24{shifted[7]}}, shifted[7:0]
                    };

                // LH
                3'b001: begin
                    misaligned = address[0];
                    load_result = {
                        {16{shifted[15]}}, shifted[15:0]
                    };
                end

                // LW
                3'b010: begin
                    misaligned = (address[1:0] != 0);
                    load_result = shifted;
                end

                // LBU
                3'b100:
                    load_result = {24'b0, shifted[7:0]};

                // LHU
                3'b101: begin
                    misaligned = address[0];
                    load_result = {16'b0, shifted[15:0]};
                end

                default: illegal = 1'b1;
            endcase
        end

        if (misaligned || illegal)
            write_mask = 4'b0000;
    end

endmodule
