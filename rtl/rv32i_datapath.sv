module rv32i_datapath (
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

    logic [31:0] pc_plus_4;
    logic [31:0] branch_target;
    logic [31:0] jump_target;
    logic [31:0] jalr_target;
    logic [31:0] next_pc;

    logic [31:0] write_data;
    logic [31:0] memory_read_data;
    logic [31:0] load_result;
    logic [31:0] alu_raw_result;

    logic [7:0] selected_byte;
    logic [15:0] selected_half;

    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;

    logic instruction_valid;

    logic reg_write;
    logic alu_src;
    logic mem_read;
    logic mem_write;
    logic mem_to_reg;
    logic branch;
    logic jump;
    logic jalr;
    logic [2:0] imm_type;

    logic zero;
    logic [3:0] alu_op;
    logic [31:0] operand_a;
    logic [31:0] operand_b;

    logic [1:0] pc_sel;
    logic [2:0] funct3;

    logic is_lui;
    logic is_auipc;

    assign illegal_instruction = ~instruction_valid;

    assign pc_plus_4 = pc + 32'd4;
    assign branch_target = pc + immediate;
    assign jump_target = pc + immediate;
    assign jalr_target = (read_data1 + immediate) & 32'hFFFFFFFE;

    assign funct3 = instruction[14:12];

    assign is_lui = (instruction[6:0] == 7'b0110111);
    assign is_auipc = (instruction[6:0] == 7'b0010111);

    assign selected_byte = memory_read_data >> (8 * alu_result[1:0]);
    assign selected_half = memory_read_data >> (16 * alu_result[1]);

    instruction_validator validator (
        .instruction(instruction),
        .instruction_valid(instruction_valid)
    );

    always_comb begin
        load_result = memory_read_data;

        case (funct3)
            3'b000: load_result = {{24{selected_byte[7]}}, selected_byte};
            3'b001: load_result = {{16{selected_half[15]}}, selected_half};
            3'b010: load_result = memory_read_data;
            3'b100: load_result = {24'b0, selected_byte};
            3'b101: load_result = {16'b0, selected_half};
            default: load_result = memory_read_data;
        endcase
    end

    always_comb begin
        if (is_lui)
            alu_result = immediate;
        else if (is_auipc)
            alu_result = pc + immediate;
        else
            alu_result = alu_raw_result;
    end

    always_comb begin
        if (jump && instruction_valid)
            write_data = pc_plus_4;
        else if (mem_to_reg && instruction_valid)
            write_data = load_result;
        else
            write_data = alu_result;
    end

    instruction_memory imem (
        .addr(pc),
        .instruction(instruction)
    );

    instruction_decode decoder (
        .clk(clk),
        .reset(reset),
        .instruction_valid(instruction_valid),
        .instruction(instruction),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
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

    alu_datapath execute (
        .read_data1(read_data1),
        .read_data2(read_data2),
        .instruction(instruction),
        .imm_type(imm_type),
        .alu_src(alu_src),
        .alu_result(alu_raw_result),
        .zero(zero),
        .immediate(immediate),
        .alu_op(alu_op),
        .operand_a(operand_a),
        .operand_b(operand_b)
    );

    data_memory dmem (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .funct3(funct3),
        .addr(alu_result),
        .write_data(read_data2),
        .read_data(memory_read_data)
    );

    always_comb begin
        branch_taken = 1'b0;

        if (branch) begin
            case (funct3)
                3'b000: branch_taken = (read_data1 == read_data2);
                3'b001: branch_taken = (read_data1 != read_data2);
                3'b100: branch_taken = ($signed(read_data1) < $signed(read_data2));
                3'b101: branch_taken = ($signed(read_data1) >= $signed(read_data2));
                3'b110: branch_taken = (read_data1 < read_data2);
                3'b111: branch_taken = (read_data1 >= read_data2);
                default: branch_taken = 1'b0;
            endcase
        end
    end

    always_comb begin
        pc_sel = 2'b00;

        if (jalr)
            pc_sel = 2'b11;
        else if (jump)
            pc_sel = 2'b10;
        else if (branch_taken)
            pc_sel = 2'b01;
    end

    pc_mux next_pc_mux (
        .pc_plus_4(pc_plus_4),
        .branch_target(branch_target),
        .jump_target(jump_target),
        .jalr_target(jalr_target),
        .pc_sel(pc_sel),
        .next_pc(next_pc)
    );

    always_ff @(posedge clk) begin
        if (reset)
            pc <= 32'b0;
        else if (enable)
            pc <= next_pc;
    end

endmodule