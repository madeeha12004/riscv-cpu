`timescale 1ns/1ps

module rv32i_cpu_tb;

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

    rv32i_cpu dut (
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

    initial begin
        $dumpfile("sim/rv32i_cpu.vcd");
        $dumpvars(0, rv32i_cpu_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        for (integer i = 0; i < 256; i = i + 1) begin
            dut.datapath.imem.memory[i] = 32'h00000013;
            dut.datapath.dmem.memory[i] = 32'b0;
        end

        dut.datapath.imem.memory[0] = 32'h00500093;
        dut.datapath.imem.memory[1] = 32'h00308113;
        dut.datapath.imem.memory[2] = 32'h002081B3;
        dut.datapath.imem.memory[3] = 32'h00302023;
        dut.datapath.imem.memory[4] = 32'h00002203;
        dut.datapath.imem.memory[5] = 32'h001202B3;

        @(negedge clk);
        reset = 0;
        enable = 1;

        repeat (6) begin
            @(posedge clk);
            #1;
        end

        check_value(pc, 32'd24, "Program counter after six instructions");

        check_value(
            dut.datapath.decoder.rf.rf.registers[1],
            32'd5,
            "Register x1 contains 5"
        );

        check_value(
            dut.datapath.decoder.rf.rf.registers[2],
            32'd8,
            "Register x2 contains 8"
        );

        check_value(
            dut.datapath.decoder.rf.rf.registers[3],
            32'd13,
            "Register x3 contains 13"
        );

        check_value(
            dut.datapath.dmem.memory[0],
            32'd13,
            "Memory word zero contains 13"
        );

        check_value(
            dut.datapath.decoder.rf.rf.registers[4],
            32'd13,
            "Register x4 contains loaded value 13"
        );

        check_value(
            dut.datapath.decoder.rf.rf.registers[5],
            32'd18,
            "Register x5 contains 18"
        );

        check_value(
            {31'b0, illegal_instruction},
            32'd0,
            "No illegal instruction detected"
        );

        $display("--------------------------------");
        $display("RV32I CPU TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

endmodule