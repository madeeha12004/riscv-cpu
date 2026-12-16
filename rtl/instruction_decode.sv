
module instruction_decode (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] instruction,
    input  logic [31:0] write_data,

    output logic [31:0] read_data1,
    output logic [31:0] read_data2,

    output logic [4:0] rs1,
    output logic [4:0] rs2,
    output logic [4:0] rd,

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

    control_unit cu (
        .opcode(instruction[6:0]),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .imm_type(imm_type)
    );

    register_file_integration rf (
        .clk(clk),
        .reset(reset),
        .reg_write(reg_write),
        .instruction(instruction),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd)
    );

endmodule
