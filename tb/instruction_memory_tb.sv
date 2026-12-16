`timescale 1ns/1ps

module instruction_memory_tb;

    logic [31:0] addr;
    logic [31:0] instruction;

    integer passed = 0;
    integer failed = 0;

    instruction_memory dut (
        .addr(addr),
        .instruction(instruction)
    );

    task automatic check_instruction(
        input logic [31:0] test_addr,
        input logic [31:0] expected
    );
        begin
            addr = test_addr;
            #1;

            if (instruction === expected) begin
                $display("PASS: Address=%h Instruction=%h",
                         addr, instruction);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: Address=%h Expected=%h Got=%h",
                         addr, expected, instruction);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/instruction_memory.vcd");
        $dumpvars(0, instruction_memory_tb);
         
        
        dut.memory[0] = 32'h00500093;
        dut.memory[1] = 32'h00A00113;
        dut.memory[2] = 32'h002081B3;
        dut.memory[3] = 32'h00302023;
        dut.memory[4] = 32'h00002203;
        dut.memory[5] = 32'h00000000;

        check_instruction(32'h00000000, 32'h00500093);
        check_instruction(32'h00000004, 32'h00A00113);
        check_instruction(32'h00000008, 32'h002081B3);
        check_instruction(32'h0000000C, 32'h00302023);
        check_instruction(32'h00000010, 32'h00002203);
        check_instruction(32'h00000014, 32'h00000000);
        check_instruction(32'h00000400, 32'h00000013);
        check_instruction(32'h00000002, 32'h00500093);

        $display("--------------------------------");
        $display("INSTRUCTION MEMORY TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule