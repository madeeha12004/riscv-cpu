
module control_unit (
    input logic [6:0] opcode,

    output logic reg_write,
    output logic alu_src,
    output logic mem_read,
    output logic mem_write,
    output logic mem_to_reg,
    output logic branch,
    output logic jump,
    output logic jalr,
    output logic [2:0] imm_type
);

    always_comb begin
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        jump       = 1'b0;
        jalr       = 1'b0;
        imm_type   = 3'b000;

        case (opcode)

            7'b0110011: begin
                reg_write = 1'b1;
            end

            7'b0010011: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                imm_type  = 3'b000;
            end

            7'b0000011: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_read   = 1'b1;
                mem_to_reg = 1'b1;
                imm_type   = 3'b000;
            end

            7'b0100011: begin
                alu_src   = 1'b1;
                mem_write = 1'b1;
                imm_type  = 3'b001;
            end

            7'b1100011: begin
                branch   = 1'b1;
                imm_type = 3'b010;
            end

            7'b1101111: begin
                reg_write = 1'b1;
                jump      = 1'b1;
                imm_type  = 3'b100;
            end

            7'b1100111: begin
                reg_write = 1'b1;
                jump      = 1'b1;
                jalr      = 1'b1;
                alu_src   = 1'b1;
                imm_type  = 3'b000;
            end

            7'b0110111: begin
                reg_write = 1'b1;
                imm_type  = 3'b011;
            end

            7'b0010111: begin
                reg_write = 1'b1;
                imm_type  = 3'b011;
            end

            default: begin
            end

        endcase
    end

endmodule
