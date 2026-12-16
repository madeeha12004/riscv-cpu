
module lui_auipc_integration_tb;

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

    integer passed;
    integer failed;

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

    task check_register(
        input logic [4:0] register_number,
        input logic [31:0] expected,
        input string test_name
    );
        begin
            if (dut.decoder.rf.rf.registers[register_number] === expected) begin
                $display("PASS: %s = %h", test_name, expected);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s expected=%h actual=%h",
                    test_name,
                    expected,
                    dut.decoder.rf.rf.registers[register_number]);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        enable = 1;
        passed = 0;
        failed = 0;

        dut.imem.memory[0] = 32'h123450B7;
        dut.imem.memory[1] = 32'h00001117;
        dut.imem.memory[2] = 32'hFFFFF1B7;
        dut.imem.memory[3] = 32'hFFFFF217;

        $dumpfile("sim/lui_auipc_integration.vcd");
        $dumpvars(0, lui_auipc_integration_tb);

        @(posedge clk);
        #1;
        reset = 0;

        @(posedge clk);
        #1;
        check_register(5'd1, 32'h12345000, "LUI x1");

        @(posedge clk);
        #1;
        check_register(5'd2, 32'h00001004, "AUIPC x2");

        @(posedge clk);
        #1;
        check_register(5'd3, 32'hFFFFF000, "LUI x3 negative immediate");

        @(posedge clk);
        #1;
        check_register(5'd4, 32'hFFFFF00C, "AUIPC x4 negative immediate");

        $display("--------------------------------");
        $display("LUI AND AUIPC TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

endmodule
