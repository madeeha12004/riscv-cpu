
`timescale 1ns/1ps

module branch_integration_tb;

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

    integer passed = 0;
    integer failed = 0;
    integer i;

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

    function automatic [31:0] encode_b(
        input [12:0] imm,
        input [4:0] rs2,
        input [4:0] rs1,
        input [2:0] funct3
    );
        encode_b = {
            imm[12],
            imm[10:5],
            rs2,
            rs1,
            funct3,
            imm[4:1],
            imm[11],
            7'b1100011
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

    task automatic run_branch_test(
        input [31:0] branch_instruction,
        input [31:0] source1,
        input [31:0] source2,
        input logic expected_taken,
        input string test_name
    );

        reg [31:0] expected_next_pc;

        begin
            @(negedge clk);
            reset = 1;
            enable = 0;

            @(posedge clk);
            #1;

            reset = 0;

            dut.decoder.rf.rf.registers[1] = source1;
            dut.decoder.rf.rf.registers[2] = source2;

            dut.imem.memory[0] = branch_instruction;

            @(negedge clk);
            enable = 1;

            #1;

            expected_next_pc = expected_taken ? 32'd16 : 32'd4;

            check_value(pc, 32'd0, {test_name, " initial PC"});
            check_value(instruction, branch_instruction, {test_name, " instruction"});
            check_value({31'b0, illegal_instruction}, 32'd0, {test_name, " legal instruction"});
            check_value(read_data1, source1, {test_name, " rs1"});
            check_value(read_data2, source2, {test_name, " rs2"});
            check_value({31'b0, branch_taken},
                        {31'b0, expected_taken},
                        {test_name, " branch condition"});
            check_value(immediate, 32'd16, {test_name, " branch immediate"});

            @(posedge clk);
            #1;

            check_value(pc, expected_next_pc, {test_name, " next PC"});
        end
    endtask

    initial begin

        $dumpfile("sim/branch_integration.vcd");
        $dumpvars(0, branch_integration_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        for (i = 0; i < 256; i = i + 1)
            dut.imem.memory[i] = 32'h00000013;

        for (i = 0; i < 256; i = i + 1)
            dut.dmem.memory[i] = 32'b0;

        repeat (2) @(negedge clk);

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b000),
            32'd10, 32'd10, 1'b1, "BEQ taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b000),
            32'd10, 32'd20, 1'b0, "BEQ not taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b001),
            32'd10, 32'd20, 1'b1, "BNE taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b001),
            32'd10, 32'd10, 1'b0, "BNE not taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b100),
            32'hFFFFFFF0, 32'd5, 1'b1, "BLT signed taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b100),
            32'd5, 32'hFFFFFFF0, 1'b0, "BLT signed not taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b101),
            32'd5, 32'hFFFFFFF0, 1'b1, "BGE signed taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b101),
            32'hFFFFFFF0, 32'd5, 1'b0, "BGE signed not taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b110),
            32'hFFFFFFF0, 32'd5, 1'b0, "BLTU unsigned not taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b110),
            32'd5, 32'hFFFFFFF0, 1'b1, "BLTU unsigned taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b111),
            32'd5, 32'hFFFFFFF0, 1'b0, "BGEU unsigned not taken"
        );

        run_branch_test(
            encode_b(13'd16, 5'd2, 5'd1, 3'b111),
            32'hFFFFFFF0, 32'd5, 1'b1, "BGEU unsigned taken"
        );

        $display("--------------------------------");
        $display("BRANCH INTEGRATION TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL BRANCH TESTS PASSED");
        else
            $fatal(1, "Branch integration tests failed");

        $finish;
    end

endmodule
