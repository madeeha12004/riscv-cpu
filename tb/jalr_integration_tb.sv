
module jalr_integration_tb;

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

    task automatic check(
        input logic [31:0] actual,
        input logic [31:0] expected,
        input string label
    );
        begin
            if (actual === expected) begin
                $display("PASS: %s", label);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s Expected=%h Got=%h",
                         label, expected, actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("sim/jalr_integration.vcd");
        $dumpvars(0, jalr_integration_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        for (integer i = 0; i < 256; i = i + 1)
            dut.imem.memory[i] = 32'h00000013;

        dut.imem.memory[0]  = 32'h02100093;
        dut.imem.memory[1]  = 32'h00408167;
        dut.imem.memory[2]  = 32'h06300193;
        dut.imem.memory[9]  = 32'h00700193;
        dut.imem.memory[10] = 32'h00110213;
        dut.imem.memory[11] = 32'h00118293;
        dut.imem.memory[12] = 32'h00228333;
        dut.imem.memory[13] = 32'h00030393;

        repeat (2) @(posedge clk);

        #1;
        reset = 0;
        enable = 1;

        for (integer i = 0; i < 7; i = i + 1) begin
            @(negedge clk);
            #1;

            case (i)
                0: begin
                    check(pc, 32'd0, "Initial PC");
                    check(instruction, 32'h02100093, "ADDI initializes x1 to 33");
                end

                1: begin
                    check(pc, 32'd4, "PC reaches JALR");
                    check(instruction, 32'h00408167, "JALR instruction");
                    check(read_data1, 32'd33, "JALR base register x1");
                    check(immediate, 32'd4, "JALR immediate");
                end

                2: begin
                    check(pc, 32'd36, "JALR clears bit zero and jumps to address 36");
                    check(instruction, 32'h00700193, "Instruction at JALR target");
                end

                3: begin
                    check(pc, 32'd40, "Sequential PC after JALR target");
                    check(instruction, 32'h00110213, "Instruction reads link register x2");
                    check(read_data1, 32'd8, "JALR link address stored in x2");
                end

                4: begin
                    check(pc, 32'd44, "PC continues after target");
                    check(instruction, 32'h00118293, "Instruction reads x3");
                    check(read_data1, 32'd7, "Skipped instruction did not execute; x3 is 7");
                end

                5: begin
                    check(pc, 32'd48, "PC reaches final arithmetic instruction");
                    check(instruction, 32'h00228333, "ADD reads x5 and x2");
                    check(read_data1, 32'd8, "x5 contains 8");
                    check(read_data2, 32'd8, "x2 contains link address 8");
                end

                6: begin
                    check(pc, 32'd52, "PC reaches final verification");
                    check(instruction, 32'h00030393, "Final ADDI instruction");
                    check(read_data1, 32'd16, "x6 contains sum of x5 and x2");
                end
            endcase

            @(posedge clk);
            #1;
        end

        $display("--------------------------------");
        $display("JALR INTEGRATION TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

endmodule
