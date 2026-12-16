`timescale 1ns/1ps

module instruction_validator_tb;

    logic [31:0] instruction;
    logic instruction_valid;

    integer passed = 0;
    integer failed = 0;

    instruction_validator dut (
        .instruction(instruction),
        .instruction_valid(instruction_valid)
    );

    task automatic check_value(
        input logic [31:0] test_instruction,
        input logic expected,
        input string test_name
    );
        begin
            instruction = test_instruction;
            #1;

            if (instruction_valid === expected) begin
                $display("PASS: %s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s Expected=%b Got=%b",
                         test_name, expected, instruction_valid);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/instruction_validator.vcd");
        $dumpvars(0, instruction_validator_tb);

        check_value(32'h002081B3, 1'b1, "Valid R-type ADD");
        check_value(32'h402081B3, 1'b1, "Valid R-type SUB");
        check_value(32'h022081B3, 1'b0, "Invalid R-type funct7");

        check_value(32'h002091B3, 1'b1, "Valid R-type SLL");
        check_value(32'h4020D1B3, 1'b1, "Valid R-type SRA");

        check_value(32'h00500093, 1'b1, "Valid ADDI");
        check_value(32'h00501093, 1'b1, "Valid SLTI");
        check_value(32'h02501013, 1'b0, "Invalid SLLI funct7");
        check_value(32'h40005013, 1'b1, "Valid SRAI");

        check_value(32'h00002083, 1'b1, "Valid LW");
        check_value(32'h00003083, 1'b0, "Invalid load funct3");

        check_value(32'h00202023, 1'b1, "Valid SW");
        check_value(32'h00203023, 1'b0, "Invalid store funct3");

        check_value(32'h00208463, 1'b1, "Valid BEQ");
        check_value(32'h00209463, 1'b1, "Valid BNE");
        check_value(32'h00202463, 1'b0, "Invalid branch funct3");

        check_value(32'h008000EF, 1'b1, "Valid JAL");
        check_value(32'h000000E7, 1'b1, "Valid JALR");
        check_value(32'h000010E7, 1'b0, "Invalid JALR funct3");

        check_value(32'h123450B7, 1'b1, "Valid LUI");
        check_value(32'h00001117, 1'b1, "Valid AUIPC");

        check_value(32'h0000007F, 1'b0, "Unsupported opcode");

        $display("--------------------------------");
        $display("INSTRUCTION VALIDATOR SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed != 0)
            $fatal(1, "Instruction validator tests failed");

        $finish;
    end

endmodule