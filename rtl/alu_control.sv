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

                    3'b000:
                        alu_op = funct7[5] ? 4'b0001 : 4'b0000;

                    3'b001: alu_op = 4'b0101; // SLL
                    3'b010: alu_op = 4'b1000; // SLT
                    3'b011: alu_op = 4'b1001; // SLTU
                    3'b100: alu_op = 4'b0100; // XOR

                    3'b101:
                        alu_op = funct7[5] ? 4'b0111 : 4'b0110;

                    3'b110: alu_op = 4'b0011; // OR
                    3'b111: alu_op = 4'b0010; // AND

                    default: alu_op = 4'b0000;

                endcase
            end

            
            7'b0010011: begin
                case (funct3)

                    3'b000: alu_op = 4'b0000; // ADDI
                    3'b010: alu_op = 4'b1000; // SLTI
                    3'b011: alu_op = 4'b1001; // SLTIU
                    3'b100: alu_op = 4'b0100; // XORI
                    3'b110: alu_op = 4'b0011; // ORI
                    3'b111: alu_op = 4'b0010; // ANDI
                    3'b001: alu_op = 4'b0101; // SLLI

                    3'b101:
                        alu_op = funct7[5] ? 4'b0111 : 4'b0110;

                    default: alu_op = 4'b0000;

                endcase
            end

            
            7'b0000011,
            7'b0100011:
                alu_op = 4'b0000;

            
            7'b1100011: begin
                case (funct3)

                    3'b000,
                    3'b001: alu_op = 4'b0001; // BEQ, BNE

                    3'b100,
                    3'b101: alu_op = 4'b1000; // BLT, BGE

                    3'b110,
                    3'b111: alu_op = 4'b1001; // BLTU, BGEU

                    default: alu_op = 4'b0000;

                endcase
            end

            
            default:
                alu_op = 4'b0000;

        endcase
    end

endmodule