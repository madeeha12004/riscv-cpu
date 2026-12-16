`timescale 1ns/1ps

module program_counter_tb;

    logic clk;
    logic reset;
    logic enable;
    logic [31:0] pc;

    integer passed = 0;
    integer failed = 0;

    program_counter dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .pc(pc)
    );

    always #5 clk = ~clk;

    task automatic check_pc(
        input logic [31:0] expected
    );
        begin
            if (pc === expected) begin
                $display("PASS: PC=%h", pc);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: Expected=%h Got=%h",
                         expected, pc);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/program_counter.vcd");
        $dumpvars(0, program_counter_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        @(posedge clk);
        #1;
        check_pc(32'h00000000);

        reset = 0;
        enable = 1;

        @(posedge clk);
        #1;
        check_pc(32'h00000004);

        @(posedge clk);
        #1;
        check_pc(32'h00000008);

        @(posedge clk);
        #1;
        check_pc(32'h0000000C);

        enable = 0;

        @(posedge clk);
        #1;
        check_pc(32'h0000000C);

        enable = 1;

        @(posedge clk);
        #1;
        check_pc(32'h00000010);

        reset = 1;

        @(posedge clk);
        #1;
        check_pc(32'h00000000);

        $display("--------------------------------");
        $display("PROGRAM COUNTER TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule