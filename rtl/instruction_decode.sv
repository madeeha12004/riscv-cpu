module instruction_decode (
    input logic clk,
    input logic reset,
    input logic instruction_valid,
    input logic [31:0] instruction,
    input logic [31:0] write_data,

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

    logic raw_reg_write;
    logic raw_alu_src;
    logic raw_mem_read;
    logic raw_mem_write;
    logic raw_mem_to_reg;
    logic raw_branch;
    logic raw_jump;
    logic raw_jalr;

    control_unit cu (
        .opcode(instruction[6:0]),
        .reg_write(raw_reg_write),
        .alu_src(raw_alu_src),
        .mem_read(raw_mem_read),
        .mem_write(raw_mem_write),
        .mem_to_reg(raw_mem_to_reg),
        .branch(raw_branch),
        .jump(raw_jump),
        .jalr(raw_jalr),
        .imm_type(imm_type)
    );

    assign reg_write = raw_reg_write && instruction_valid;
    assign alu_src = raw_alu_src && instruction_valid;
    assign mem_read = raw_mem_read && instruction_valid;
    assign mem_write = raw_mem_write && instruction_valid;
    assign mem_to_reg = raw_mem_to_reg && instruction_valid;
    assign branch = raw_branch && instruction_valid;
    assign jump = raw_jump && instruction_valid;
    assign jalr = raw_jalr && instruction_valid;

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