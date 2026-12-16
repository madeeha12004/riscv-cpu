`timescale 1ns/1ps

module rv32i_load_store_tb;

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

    logic [31:0] expected_instructions [0:13];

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

        $dumpfile("sim/rv32i_load_store.vcd");
        $dumpvars(0, rv32i_load_store_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        for (integer i = 0; i < 1024; i = i + 1)
            dut.dmem.memory[i] = 8'b0;

        dut.imem.memory[0]  = 32'hF8000093;
        dut.imem.memory[1]  = 32'h00500113;
        dut.imem.memory[2]  = 32'h00D00193;
        dut.imem.memory[3]  = 32'h00100023;
        dut.imem.memory[4]  = 32'h00101123;
        dut.imem.memory[5]  = 32'h00302223;
        dut.imem.memory[6]  = 32'h00000203;
        dut.imem.memory[7]  = 32'h00004283;
        dut.imem.memory[8]  = 32'h00201303;
        dut.imem.memory[9]  = 32'h00205383;
        dut.imem.memory[10] = 32'h00402403;
        dut.imem.memory[11] = 32'h005204B3;
        dut.imem.memory[12] = 32'h00730533;
        dut.imem.memory[13] = 32'h003405B3;

        expected_instructions[0]  = 32'hF8000093;
        expected_instructions[1]  = 32'h00500113;
        expected_instructions[2]  = 32'h00D00193;
        expected_instructions[3]  = 32'h00100023;
        expected_instructions[4]  = 32'h00101123;
        expected_instructions[5]  = 32'h00302223;
        expected_instructions[6]  = 32'h00000203;
        expected_instructions[7]  = 32'h00004283;
        expected_instructions[8]  = 32'h00201303;
        expected_instructions[9]  = 32'h00205383;
        expected_instructions[10] = 32'h00402403;
        expected_instructions[11] = 32'h005204B3;
        expected_instructions[12] = 32'h00730533;
        expected_instructions[13] = 32'h003405B3;

        repeat (2) @(posedge clk);

        @(negedge clk);
        reset = 0;
        enable = 1;

        for (integer i = 0; i < 14; i = i + 1) begin

            if (i > 0)
                @(negedge clk);

            #1;

            check_value(instruction, expected_instructions[i],
                        "Instruction fetch");

            case (i)

                3: begin
                    check_value(alu_result, 32'd0, "SB address");
                    check_value(read_data2, 32'hFFFFFF80, "SB source data");
                end

                4: begin
                    check_value(alu_result, 32'd2, "SH address");
                    check_value(read_data2, 32'hFFFFFF80, "SH source data");
                end

                5: begin
                    check_value(alu_result, 32'd4, "SW address");
                    check_value(read_data2, 32'd13, "SW source data");
                end

                6: begin
                    check_value(dut.write_data, 32'hFFFFFF80,
                                "LB sign extension");
                end

                7: begin
                    check_value(dut.write_data, 32'h00000080,
                                "LBU zero extension");
                end

                8: begin
                    check_value(dut.write_data, 32'hFFFFFF80,
                                "LH sign extension");
                end

                9: begin
                    check_value(dut.write_data, 32'h0000FF80,
                                "LHU zero extension");
                end

                10: begin
                    check_value(dut.write_data, 32'd13,
                                "LW full word");
                end

                11: begin
                    check_value(read_data1, 32'hFFFFFF80,
                                "ADD reads LB destination");
                    check_value(read_data2, 32'h00000080,
                                "ADD reads LBU destination");
                    check_value(alu_result, 32'd0,
                                "ADD verifies LB and LBU");
                end

                12: begin
                    check_value(read_data1, 32'hFFFFFF80,
                                "ADD reads LH destination");
                    check_value(read_data2, 32'h0000FF80,
                                "ADD reads LHU destination");
                    check_value(alu_result, 32'h0000FF00,
                                "ADD verifies LH and LHU");
                end

                13: begin
                    check_value(read_data1, 32'd13,
                                "ADD reads LW destination");
                    check_value(read_data2, 32'd13,
                                "ADD reads original register");
                    check_value(alu_result, 32'd26,
                                "ADD verifies LW");
                end

            endcase

            @(posedge clk);
            #1;

            case (i)
                3:
                    check_value({24'b0, dut.dmem.memory[0]},
                                32'h00000080, "SB writes one byte");

                4: begin
                    check_value({24'b0, dut.dmem.memory[2]},
                                32'h00000080, "SH writes low byte");
                    check_value({24'b0, dut.dmem.memory[3]},
                                32'h000000FF, "SH writes high byte");
                end

                5: begin
                    check_value(
                        {
                            dut.dmem.memory[7],
                            dut.dmem.memory[6],
                            dut.dmem.memory[5],
                            dut.dmem.memory[4]
                        },
                        32'd13,
                        "SW writes complete word"
                    );
                end
            endcase

        end

        $display("--------------------------------");
        $display("RV32I LOAD/STORE TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule