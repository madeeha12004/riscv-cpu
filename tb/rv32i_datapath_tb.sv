`timescale 1ns/1ps

module rv32i_datapath_tb;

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
        .branch_taken(branch_taken)
    );

    always #5 clk = ~clk;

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

        $dumpfile("sim/rv32i_datapath.vcd");
        $dumpvars(0, rv32i_datapath_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        dut.imem.memory[0] = 32'h00500093;
        dut.imem.memory[1] = 32'h00308113;
        dut.imem.memory[2] = 32'h002081B3;
        dut.imem.memory[3] = 32'h00208463;
        dut.imem.memory[4] = 32'h00100193;
        dut.imem.memory[5] = 32'h00000013;

        @(negedge clk);
        reset = 0;
        enable = 1;

        #1;
        check_value(pc, 32'd0, "Initial PC");
        check_value(instruction, 32'h00500093, "First instruction fetch");
        check_value(immediate, 32'd5, "First instruction immediate");

        @(posedge clk);
        #1;
        check_value(pc, 32'd4, "PC increments to 4");

        @(negedge clk);
        #1;
        check_value(instruction, 32'h00308113, "Second instruction fetch");
        check_value(read_data1, 32'd5, "Second instruction reads x1");
        check_value(alu_result, 32'd8, "ADDI calculates 5 plus 3");

        @(posedge clk);
        #1;
        check_value(pc, 32'd8, "PC increments to 8");

        @(negedge clk);
        #1;
        check_value(instruction, 32'h002081B3, "Third instruction fetch");
        check_value(read_data1, 32'd5, "ADD reads x1");
        check_value(read_data2, 32'd8, "ADD reads x2");
        check_value(alu_result, 32'd13, "ADD calculates 5 plus 8");

        @(posedge clk);
        #1;
        check_value(pc, 32'd12, "PC increments to 12");

        @(negedge clk);
        #1;
        check_value(instruction, 32'h00208463, "Branch instruction fetch");
        check_value(branch_taken, 32'd0, "BEQ is not taken when operands differ");

        @(posedge clk);
        #1;
        check_value(pc, 32'd16, "Untaken branch advances PC");

        @(negedge clk);
        #1;
        check_value(instruction, 32'h00100193, "Fifth instruction fetch");
        check_value(alu_result, 32'd1, "ADDI calculates one");

        @(posedge clk);
        #1;
        check_value(pc, 32'd20, "PC increments to 20");

        $display("--------------------------------");
        $display("RV32I DATAPATH TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule