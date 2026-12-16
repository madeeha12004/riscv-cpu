`timescale 1ns/1ps

module alu_control_tb;

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;
    logic [3:0] alu_op;

    integer passed = 0;
    integer failed = 0;

    alu_control dut (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_op(alu_op)
    );

    task automatic check(
        input logic [6:0] test_opcode,
        input logic [2:0] test_funct3,
        input logic [6:0] test_funct7,
        input logic [3:0] expected
    );
        begin
            opcode = test_opcode;
            funct3 = test_funct3;
            funct7 = test_funct7;

            #10;

            if (alu_op === expected) begin
                $display("PASS: opcode=%b funct3=%b funct7=%b alu_op=%b",
                         opcode, funct3, funct7, alu_op);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: opcode=%b funct3=%b funct7=%b expected=%b got=%b",
                         opcode, funct3, funct7, expected, alu_op);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/alu_control.vcd");
        $dumpvars(0, alu_control_tb);

        check(7'b0110011, 3'b000, 7'b0000000, 4'b0000);
        check(7'b0110011, 3'b000, 7'b0100000, 4'b0001);
        check(7'b0110011, 3'b001, 7'b0000000, 4'b0101);
        check(7'b0110011, 3'b010, 7'b0000000, 4'b1000);
        check(7'b0110011, 3'b011, 7'b0000000, 4'b1001);
        check(7'b0110011, 3'b100, 7'b0000000, 4'b0100);
        check(7'b0110011, 3'b101, 7'b0000000, 4'b0110);
        check(7'b0110011, 3'b101, 7'b0100000, 4'b0111);
        check(7'b0110011, 3'b110, 7'b0000000, 4'b0011);
        check(7'b0110011, 3'b111, 7'b0000000, 4'b0010);

        check(7'b0010011, 3'b000, 7'b0000000, 4'b0000);
        check(7'b0010011, 3'b010, 7'b0000000, 4'b1000);
        check(7'b0010011, 3'b011, 7'b0000000, 4'b1001);
        check(7'b0010011, 3'b100, 7'b0000000, 4'b0100);
        check(7'b0010011, 3'b110, 7'b0000000, 4'b0011);
        check(7'b0010011, 3'b111, 7'b0000000, 4'b0010);
        check(7'b0010011, 3'b001, 7'b0000000, 4'b0101);
        check(7'b0010011, 3'b101, 7'b0000000, 4'b0110);
        check(7'b0010011, 3'b101, 7'b0100000, 4'b0111);

        check(7'b0000011, 3'b010, 7'b0000000, 4'b0000);
        check(7'b0100011, 3'b010, 7'b0000000, 4'b0000);

        check(7'b1100011, 3'b000, 7'b0000000, 4'b0001);
        check(7'b1100011, 3'b001, 7'b0000000, 4'b0001);
        check(7'b1100011, 3'b100, 7'b0000000, 4'b1000);
        check(7'b1100011, 3'b101, 7'b0000000, 4'b1000);
        check(7'b1100011, 3'b110, 7'b0000000, 4'b1001);
        check(7'b1100011, 3'b111, 7'b0000000, 4'b1001);

        check(7'b0110011, 3'b000, 7'b0000001, 4'b0000);
        check(7'b0110011, 3'b000, 7'b0100001, 4'b0000);
        check(7'b0110011, 3'b001, 7'b0100000, 4'b0000);
        check(7'b0110011, 3'b101, 7'b0000001, 4'b0000);
        check(7'b0010011, 3'b001, 7'b0100000, 4'b0000);
        check(7'b0010011, 3'b101, 7'b0100001, 4'b0000);

        $display("--------------------------------");
        $display("ALU CONTROL TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed != 0)
            $fatal(1, "ALU control tests failed");

        $finish;
    end

endmodule