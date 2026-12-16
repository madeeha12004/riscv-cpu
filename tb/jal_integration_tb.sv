module jal_integration_tb;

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
        $dumpfile("sim/jal_integration.vcd");
        $dumpvars(0, jal_integration_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        for (integer i = 0; i < 256; i = i + 1)
            dut.imem.memory[i] = 32'h00000013;

        dut.imem.memory[0]  = 32'h00500113;
        dut.imem.memory[1]  = 32'h008000EF;
        dut.imem.memory[2]  = 32'h06300193;
        dut.imem.memory[3]  = 32'h00108213;
        dut.imem.memory[4]  = 32'h008002EF;
        dut.imem.memory[5]  = 32'h06300313;
        dut.imem.memory[6]  = 32'h00228393;
        dut.imem.memory[7]  = 32'h00018413;
        dut.imem.memory[8]  = 32'h00030493;
        dut.imem.memory[9]  = 32'h00020513;
        dut.imem.memory[10] = 32'h00038593;
        dut.imem.memory[11] = 32'h00050613;
        dut.imem.memory[12] = 32'h00058693;

        repeat (2) @(posedge clk);

        #1;
        reset = 0;
        enable = 1;

        for (integer i = 0; i < 13; i = i + 1) begin
            @(negedge clk);
            #1;

            case (i)
                0: begin
                    check(pc, 32'd0, "Initial PC");
                    check(instruction, 32'h00500113, "First ADDI");
                    check(read_data1, 32'd0, "x0 reads zero");
                end

                1: begin
                    check(pc, 32'd4, "PC reaches first JAL");
                    check(instruction, 32'h008000EF, "First JAL instruction");
                end

                2: begin
                    check(pc, 32'd12, "First JAL target");
                    check(instruction, 32'h00108213, "Instruction after first jump");
                    check(immediate, 32'd1, "Target instruction immediate");
                    check(read_data1, 32'd8, "First JAL link value in x1");
                end

                3: begin
                    check(pc, 32'd16, "PC reaches second JAL");
                    check(instruction, 32'h008002EF, "Second JAL instruction");
                end

                4: begin
                    check(pc, 32'd24, "Second JAL target");
                    check(instruction, 32'h00228393, "Instruction after second jump");
                    check(read_data1, 32'd20, "Second JAL link value in x5");
                end

                5: begin
                    check(pc, 32'd28, "PC after second jump target");
                    check(instruction, 32'h00018413, "Skipped instruction check for x3");
                    check(read_data1, 32'd0, "Skipped instruction did not modify x3");
                end

                6: begin
                    check(pc, 32'd32, "PC continues sequentially");
                    check(instruction, 32'h00030493, "Skipped instruction check for x6");
                    check(read_data1, 32'd0, "Skipped instruction did not modify x6");
                end

                7: begin
                    check(pc, 32'd36, "PC reaches x4 verification");
                    check(instruction, 32'h00020513, "Read back x4");
                    check(read_data1, 32'd9, "x4 contains result based on first link");
                end

                8: begin
                    check(pc, 32'd40, "PC reaches x7 verification");
                    check(instruction, 32'h00038593, "Read back x7");
                    check(read_data1, 32'd22, "x7 contains result based on second link");
                end

                9: begin
                    check(pc, 32'd44, "PC reaches x10 verification");
                    check(instruction, 32'h00050613, "Read back x10");
                    check(read_data1, 32'd9, "x10 received x4 value");
                end

                10: begin
                    check(pc, 32'd48, "PC reaches x11 verification");
                    check(instruction, 32'h00058693, "Read back x11");
                    check(read_data1, 32'd22, "x11 received x7 value");
                end

                11: begin
                    check(pc, 32'd52, "PC reaches final NOP");
                    check(instruction, 32'h00000013, "Final NOP");
                end

                12: begin
                    check(pc, 32'd56, "Final sequential PC");
                end
            endcase

            @(posedge clk);
            #1;
        end

        $display("--------------------------------");
        $display("JAL INTEGRATION TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

endmodule