`timescale 1ns/1ps

module alu_datapath_tb;

    logic [31:0] read_data1;
    logic [31:0] read_data2;
    logic [31:0] instruction;
    logic [2:0] imm_type;
    logic alu_src;

    logic [31:0] alu_result;
    logic zero;
    logic [31:0] immediate;
    logic [3:0] alu_op;
    logic [31:0] operand_a;
    logic [31:0] operand_b;

    integer passed = 0;
    integer failed = 0;

    alu_datapath dut (
        .read_data1(read_data1),
        .read_data2(read_data2),
        .instruction(instruction),
        .imm_type(imm_type),
        .alu_src(alu_src),
        .alu_result(alu_result),
        .zero(zero),
        .immediate(immediate),
        .alu_op(alu_op),
        .operand_a(operand_a),
        .operand_b(operand_b)
    );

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

        $dumpfile("sim/alu_datapath.vcd");
        $dumpvars(0, alu_datapath_tb);

        read_data1 = 32'd10;
        read_data2 = 32'd20;
        imm_type = 3'b000;

        instruction = 32'h002081B3;
        alu_src = 0;
        #1;

        check_value(operand_a, 32'd10, "ADD operand A");
        check_value(operand_b, 32'd20, "ADD operand B");
        check_value(alu_op, 32'b0000, "ADD ALU control");
        check_value(alu_result, 32'd30, "ADD result");
        check_value({31'b0, zero}, 32'd0, "ADD zero flag");

        instruction = 32'h00508193;
        alu_src = 1;
        #1;

        check_value(operand_a, 32'd10, "ADDI operand A");
        check_value(immediate, 32'd5, "ADDI immediate");
        check_value(operand_b, 32'd5, "ADDI operand B");
        check_value(alu_op, 32'b0000, "ADDI ALU control");
        check_value(alu_result, 32'd15, "ADDI result");

        instruction = 32'h402081B3;
        imm_type = 3'b000;
        alu_src = 0;
        #1;

        check_value(operand_a, 32'd10, "SUB operand A");
        check_value(operand_b, 32'd20, "SUB operand B");
        check_value(alu_op, 32'b0001, "SUB ALU control");
        check_value(alu_result, 32'hFFFFFFF6, "SUB result");

        read_data1 = 32'd15;
        read_data2 = 32'd15;
        instruction = 32'h002081B3;
        #1;

        check_value(alu_result, 32'd30, "Second ADD result");

        $display("--------------------------------");
        $display("ALU DATAPATH TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule