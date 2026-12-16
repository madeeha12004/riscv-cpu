module rv32i_cpu (
    input  logic        clk,
    input  logic        reset,
    input  logic        enable,

    output logic [31:0] pc,
    output logic [31:0] instruction,
    output logic [31:0] alu_result,
    output logic [31:0] read_data1,
    output logic [31:0] read_data2,
    output logic [31:0] immediate,
    output logic        branch_taken,
    output logic        illegal_instruction
);

    rv32i_datapath datapath (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .pc(pc),
        .instruction(instruction),
        .alu_result(alu_result),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .immediate(immediate),
        .branch_taken(branch_taken),
        .illegal_instruction(illegal_instruction)
    );

endmodule