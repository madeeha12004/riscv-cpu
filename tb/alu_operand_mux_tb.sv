`timescale 1ns/1ps

module alu_operand_mux_tb;

    logic [31:0] read_data1;
    logic [31:0] read_data2;
    logic [31:0] immediate;
    logic alu_src;
    logic [31:0] operand_a;
    logic [31:0] operand_b;

    integer passed = 0;
    integer failed = 0;

    alu_operand_mux dut (
        .read_data1(read_data1),
        .read_data2(read_data2),
        .immediate(immediate),
        .alu_src(alu_src),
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

        $dumpfile("sim/alu_operand_mux.vcd");
        $dumpvars(0, alu_operand_mux_tb);

        read_data1 = 32'd10;
        read_data2 = 32'd20;
        immediate = 32'd5;
        alu_src = 0;
        #1;

        check_value(operand_a, 32'd10, "Register operand A");
        check_value(operand_b, 32'd20, "Register operand B");

        alu_src = 1;
        #1;

        check_value(operand_a, 32'd10, "Immediate operand A");
        check_value(operand_b, 32'd5, "Immediate operand B");

        read_data1 = 32'hFFFFFFF0;
        read_data2 = 32'h0000000F;
        immediate = 32'hFFFFFFFF;
        alu_src = 0;
        #1;

        check_value(operand_a, 32'hFFFFFFF0, "Negative register operand A");
        check_value(operand_b, 32'h0000000F, "Register operand B selection");

        alu_src = 1;
        #1;

        check_value(operand_b, 32'hFFFFFFFF, "Negative immediate selection");

        $display("--------------------------------");
        $display("ALU OPERAND MUX TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule