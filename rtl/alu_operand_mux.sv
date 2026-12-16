module alu_operand_mux (
    input  logic [31:0] read_data1,
    input  logic [31:0] read_data2,
    input  logic [31:0] immediate,
    input  logic        alu_src,
    output logic [31:0] operand_a,
    output logic [31:0] operand_b
);

    assign operand_a = read_data1;
    assign operand_b = alu_src ? immediate : read_data2;

endmodule