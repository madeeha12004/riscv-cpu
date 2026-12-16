
module alu_control (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic [3:0] alu_op
);

    always_comb begin
        alu_op = 4'b0000;

        case (opcode)

            7'b0110011: begin
                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b0000;
                        else if (funct7 == 7'b0100000)
                            alu_op = 4'b0001;
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b0101;
                    end

                    3'b010: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b1000;
                    end

                    3'b011: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b1001;
                    end

                    3'b100: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b0100;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b0110;
                        else if (funct7 == 7'b0100000)
                            alu_op = 4'b0111;
                    end

                    3'b110: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b0011;
                    end

                    3'b111: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b0010;
                    end

                    default: alu_op = 4'b0000;

                endcase
            end

            7'b0010011: begin
                case (funct3)

                    3'b000: alu_op = 4'b0000;
                    3'b010: alu_op = 4'b1000;
                    3'b011: alu_op = 4'b1001;
                    3'b100: alu_op = 4'b0100;
                    3'b110: alu_op = 4'b0011;
                    3'b111: alu_op = 4'b0010;

                    3'b001: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b0101;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            alu_op = 4'b0110;
                        else if (funct7 == 7'b0100000)
                            alu_op = 4'b0111;
                    end

                    default: alu_op = 4'b0000;

                endcase
            end

            7'b0000011,
            7'b0100011: begin
                alu_op = 4'b0000;
            end

            7'b1100011: begin
                case (funct3)

                    3'b000,
                    3'b001: alu_op = 4'b0001;

                    3'b100,
                    3'b101: alu_op = 4'b1000;

                    3'b110,
                    3'b111: alu_op = 4'b1001;

                    default: alu_op = 4'b0000;

                endcase
            end

            default: alu_op = 4'b0000;

        endcase
    end

endmodule
