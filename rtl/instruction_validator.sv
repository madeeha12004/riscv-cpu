module instruction_validator (
    input  logic [31:0] instruction,
    output logic        instruction_valid
);

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    always_comb begin
        instruction_valid = 1'b0;

        case (opcode)

            7'b0110011: begin
                case (funct3)
                    3'b000:
                        instruction_valid =
                            (funct7 == 7'b0000000) ||
                            (funct7 == 7'b0100000);

                    3'b001, 3'b010, 3'b011,
                    3'b100, 3'b110, 3'b111:
                        instruction_valid = (funct7 == 7'b0000000);

                    3'b101:
                        instruction_valid =
                            (funct7 == 7'b0000000) ||
                            (funct7 == 7'b0100000);

                    default: instruction_valid = 1'b0;
                endcase
            end

            7'b0010011: begin
                case (funct3)
                    3'b000, 3'b010, 3'b011,
                    3'b100, 3'b110, 3'b111:
                        instruction_valid = 1'b1;

                    3'b001:
                        instruction_valid = (funct7 == 7'b0000000);

                    3'b101:
                        instruction_valid =
                            (funct7 == 7'b0000000) ||
                            (funct7 == 7'b0100000);

                    default: instruction_valid = 1'b0;
                endcase
            end

            7'b0000011: begin
                case (funct3)
                    3'b000, 3'b001, 3'b010,
                    3'b100, 3'b101:
                        instruction_valid = 1'b1;
                    default: instruction_valid = 1'b0;
                endcase
            end

            7'b0100011: begin
                case (funct3)
                    3'b000, 3'b001, 3'b010:
                        instruction_valid = 1'b1;
                    default: instruction_valid = 1'b0;
                endcase
            end

            7'b1100011: begin
                case (funct3)
                    3'b000, 3'b001, 3'b100,
                    3'b101, 3'b110, 3'b111:
                        instruction_valid = 1'b1;
                    default: instruction_valid = 1'b0;
                endcase
            end

            7'b1101111:
                instruction_valid = 1'b1;

            7'b1100111:
                instruction_valid = (funct3 == 3'b000);

            7'b0110111, 7'b0010111:
                instruction_valid = 1'b1;

            default:
                instruction_valid = 1'b0;

        endcase
    end

endmodule