module alu_datapath (
    input  logic [31:0] read_data1,
    input  logic [31:0] read_data2,
    input  logic [31:0] instruction,
    input  logic [2:0]  imm_type,
    input  logic        alu_src,
    output logic [31:0] alu_result,
    output logic        zero,
    output logic [31:0] immediate,
    output logic [3:0]  alu_op,
    output logic [31:0] operand_a,
    output logic [31:0] operand_b
);

    logic [31:0] alu_operand_a;
    logic [31:0] alu_operand_b;

    imm_gen imm_generator (
        .instr(instruction),
        .imm_type(imm_type),
        .imm(immediate)
    );

    alu_control alu_controller (
        .opcode(instruction[6:0]),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .alu_op(alu_op)
    );

    alu_operand_mux operand_mux (
        .read_data1(read_data1),
        .read_data2(read_data2),
        .immediate(immediate),
        .alu_src(alu_src),
        .operand_a(alu_operand_a),
        .operand_b(alu_operand_b)
    );

    alu_32bit alu (
        .a(alu_operand_a),
        .b(alu_operand_b),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(zero)
    );

    assign operand_a = alu_operand_a;
    assign operand_b = alu_operand_b;

endmodule