
`timescale 1ns/1ps

module immediate_alu_integration_tb;

    logic clk;
    logic reset;
    logic enable;

    logic [31:0] pc;
    logic [31:0] instruction;
    logic [31:0] alu_result;
    logic [31:0] read_data1;
    logic [31:0] read_data2;
    logic [31:0] immediate;
    logic branch_taken;
    logic illegal_instruction;

    logic [31:0] instruction_words [0:15];
    logic [4:0] expected_rd [0:15];
    logic [31:0] expected_immediate [0:15];
    logic [31:0] expected_result [0:15];

    integer passed = 0;
    integer failed = 0;

    rv32i_datapath dut (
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

    always #5 clk = ~clk;

    function automatic logic [31:0] encode_i(
        input logic signed [11:0] imm,
        input logic [4:0] rs1,
        input logic [2:0] funct3,
        input logic [4:0] rd
    );
        encode_i = {imm, rs1, funct3, rd, 7'b0010011};
    endfunction

    function automatic logic [31:0] encode_shift(
        input logic [6:0] funct7,
        input logic [4:0] shamt,
        input logic [4:0] rs1,
        input logic [2:0] funct3,
        input logic [4:0] rd
    );
        encode_shift = {
            funct7, shamt, rs1, funct3, rd, 7'b0010011
        };
    endfunction

    task automatic check_value(
        input logic [31:0] actual,
        input logic [31:0] expected,
        input string test_name
    );
        begin
            if (actual === expected) begin
                $display("PASS: %s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s Expected=%h Got=%h",
                         test_name, expected, actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/immediate_alu_integration.vcd");
        $dumpvars(0, immediate_alu_integration_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        for (integer i = 0; i < 256; i = i + 1)
            dut.imem.memory[i] = 32'h00000013;

        for (integer i = 0; i < 1024; i = i + 1)
            dut.dmem.memory[i] = 8'b0;

        instruction_words[0] = encode_i(12'd255, 5'd0, 3'b000, 5'd1);
        instruction_words[1] = encode_i(12'd15, 5'd0, 3'b000, 5'd2);
        instruction_words[2] = encode_i(-12'sd16, 5'd0, 3'b000, 5'd8);
        instruction_words[3] = encode_i(12'd15, 5'd1, 3'b111, 5'd3);
        instruction_words[4] = encode_i(12'd16, 5'd2, 3'b110, 5'd4);
        instruction_words[5] = encode_i(12'd255, 5'd1, 3'b100, 5'd5);
        instruction_words[6] = encode_i(12'd0, 5'd8, 3'b010, 5'd6);
        instruction_words[7] = encode_i(12'd1, 5'd8, 3'b011, 5'd7);
        instruction_words[8] = encode_shift(7'b0000000, 5'd2, 5'd2, 3'b001, 5'd9);
        instruction_words[9] = encode_shift(7'b0000000, 5'd4, 5'd1, 3'b101, 5'd10);
        instruction_words[10] = encode_shift(7'b0100000, 5'd2, 5'd8, 3'b101, 5'd11);
        instruction_words[11] = encode_i(-12'sd1, 5'd1, 3'b111, 5'd12);
        instruction_words[12] = encode_i(-12'sd1, 5'd0, 3'b110, 5'd13);
        instruction_words[13] = encode_i(-12'sd1, 5'd1, 3'b100, 5'd14);
        instruction_words[14] = encode_i(-12'sd1, 5'd1, 3'b010, 5'd15);
        instruction_words[15] = encode_i(-12'sd1, 5'd1, 3'b011, 5'd16);

        for (integer i = 0; i < 16; i = i + 1)
            dut.imem.memory[i] = instruction_words[i];

        expected_rd[0] = 5'd1;
        expected_rd[1] = 5'd2;
        expected_rd[2] = 5'd8;
        expected_rd[3] = 5'd3;
        expected_rd[4] = 5'd4;
        expected_rd[5] = 5'd5;
        expected_rd[6] = 5'd6;
        expected_rd[7] = 5'd7;
        expected_rd[8] = 5'd9;
        expected_rd[9] = 5'd10;
        expected_rd[10] = 5'd11;
        expected_rd[11] = 5'd12;
        expected_rd[12] = 5'd13;
        expected_rd[13] = 5'd14;
        expected_rd[14] = 5'd15;
        expected_rd[15] = 5'd16;

        expected_immediate[0] = 32'd255;
        expected_immediate[1] = 32'd15;
        expected_immediate[2] = 32'hFFFFFFF0;
        expected_immediate[3] = 32'd15;
        expected_immediate[4] = 32'd16;
        expected_immediate[5] = 32'd255;
        expected_immediate[6] = 32'd0;
        expected_immediate[7] = 32'd1;
        expected_immediate[8] = 32'd2;
        expected_immediate[9] = 32'd4;
        expected_immediate[10] = 32'h00000402;
        expected_immediate[11] = 32'hFFFFFFFF;
        expected_immediate[12] = 32'hFFFFFFFF;
        expected_immediate[13] = 32'hFFFFFFFF;
        expected_immediate[14] = 32'hFFFFFFFF;
        expected_immediate[15] = 32'hFFFFFFFF;

        expected_result[0] = 32'd255;
        expected_result[1] = 32'd15;
        expected_result[2] = 32'hFFFFFFF0;
        expected_result[3] = 32'd15;
        expected_result[4] = 32'd31;
        expected_result[5] = 32'd0;
        expected_result[6] = 32'd1;
        expected_result[7] = 32'd0;
        expected_result[8] = 32'd60;
        expected_result[9] = 32'd15;
        expected_result[10] = 32'hFFFFFFFC;
        expected_result[11] = 32'd255;
        expected_result[12] = 32'hFFFFFFFF;
        expected_result[13] = 32'hFFFFFF00;
        expected_result[14] = 32'd0;
        expected_result[15] = 32'd1;

        repeat (2) @(negedge clk);

        reset = 0;
        enable = 1;

        for (integer i = 0; i < 16; i = i + 1) begin

            if (i != 0)
                @(negedge clk);

            #1;

            check_value(pc, i * 4,
                        "PC points to correct instruction");

            check_value(instruction, instruction_words[i],
                        "Correct instruction fetched");

            check_value({31'b0, illegal_instruction}, 32'd0,
                        "Instruction is legal");

            check_value(immediate, expected_immediate[i],
                        "Immediate generation is correct");

            check_value(alu_result, expected_result[i],
                        "ALU result is correct");

            @(posedge clk);
            #1;

            check_value(pc, (i + 1) * 4,
                        "PC advances correctly");

            check_value(
                dut.decoder.rf.rf.registers[expected_rd[i]],
                expected_result[i],
                "Register write-back is correct"
            );

        end

        $display("--------------------------------");
        $display("IMMEDIATE ALU INTEGRATION SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed != 0)
            $fatal(1, "Immediate ALU integration tests failed");

        $finish;

    end

endmodule
