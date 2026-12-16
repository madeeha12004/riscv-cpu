`timescale 1ns/1ps

module illegal_instruction_integration_tb;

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

    task automatic check_illegal(
        input logic expected,
        input string test_name
    );
        begin
            #1;
            if (illegal_instruction === expected) begin
                $display("PASS: %s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s Expected=%b Got=%b",
                         test_name, expected, illegal_instruction);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("sim/illegal_instruction_integration.vcd");
        $dumpvars(0, illegal_instruction_integration_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        for (integer i = 0; i < 1024; i = i + 1)
            dut.dmem.memory[i] = 8'b0;

        dut.imem.memory[0] = 32'h00500093;
        dut.imem.memory[1] = 32'h00700113;
        dut.imem.memory[2] = 32'h022081B3;
        dut.imem.memory[3] = 32'h00118213;
        dut.imem.memory[4] = 32'h00103023;
        dut.imem.memory[5] = 32'h00002283;
        dut.imem.memory[6] = 32'h00202463;
        dut.imem.memory[7] = 32'h00900313;

        @(negedge clk);
        reset = 0;
        enable = 1;

        #1;
        check_illegal(1'b0, "ADDI x1 is legal");

        @(posedge clk);
        #1;
        check_value(pc, 32'd4, "PC advances after first ADDI");

        @(negedge clk);
        #1;
        check_illegal(1'b0, "ADDI x2 is legal");

        @(posedge clk);
        #1;
        check_value(pc, 32'd8, "PC advances after second ADDI");

        @(negedge clk);
        #1;
        check_illegal(1'b1, "Invalid R-type instruction detected");
        check_value({31'b0, dut.reg_write}, 32'd0,
                    "Invalid R-type blocks register write");

        @(posedge clk);
        #1;
        check_value(pc, 32'd12, "PC advances after invalid R-type");

        @(negedge clk);
        #1;
        check_illegal(1'b0, "Following ADDI is legal");
        check_value(read_data1, 32'd0,
                    "Invalid R-type did not modify x3");

        @(posedge clk);
        #1;
        check_value(pc, 32'd16, "PC advances after following ADDI");

        @(negedge clk);
        #1;
        check_illegal(1'b1, "Invalid store instruction detected");
        check_value({31'b0, dut.mem_write}, 32'd0,
                    "Invalid store blocks memory write");

        @(posedge clk);
        #1;
        check_value(pc, 32'd20, "PC advances after invalid store");
        check_value({24'b0, dut.dmem.memory[0]}, 32'd0,
                    "Invalid store leaves memory byte zero");
        check_value({24'b0, dut.dmem.memory[1]}, 32'd0,
                    "Invalid store leaves memory byte one");
        check_value({24'b0, dut.dmem.memory[2]}, 32'd0,
                    "Invalid store leaves memory byte two");
        check_value({24'b0, dut.dmem.memory[3]}, 32'd0,
                    "Invalid store leaves memory byte three");

        @(negedge clk);
        #1;
        check_illegal(1'b0, "LW instruction is legal");

        @(posedge clk);
        #1;
        check_value(pc, 32'd24, "PC advances after LW");

        @(negedge clk);
        #1;
        check_illegal(1'b1, "Invalid branch instruction detected");
        check_value({31'b0, branch_taken}, 32'd0,
                    "Invalid branch cannot be taken");

        @(posedge clk);
        #1;
        check_value(pc, 32'd28,
                    "Invalid branch advances PC sequentially");

        @(negedge clk);
        #1;
        check_illegal(1'b0, "Final ADDI instruction is legal");

        @(posedge clk);
        #1;
        check_value(pc, 32'd32, "Final PC advances correctly");

        $display("--------------------------------");
        $display("ILLEGAL INSTRUCTION INTEGRATION SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed != 0)
            $fatal(1, "Illegal instruction integration tests failed");

        $finish;
    end

endmodule