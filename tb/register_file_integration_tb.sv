`timescale 1ns/1ps

module register_file_integration_tb;

    logic clk;
    logic reset;
    logic reg_write;
    logic [31:0] instruction;
    logic [31:0] write_data;
    logic [31:0] read_data1;
    logic [31:0] read_data2;
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;

    integer passed = 0;
    integer failed = 0;

    register_file_integration dut (
        .clk(clk),
        .reset(reset),
        .reg_write(reg_write),
        .instruction(instruction),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd)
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

        $dumpfile("sim/register_file_integration.vcd");
        $dumpvars(0, register_file_integration_tb);

        clk = 0;
        reset = 1;
        reg_write = 0;
        instruction = 0;
        write_data = 0;

        @(negedge clk);
        reset = 0;

        instruction = 32'h00500093;
        write_data = 32'd5;
        reg_write = 1;

        #1;

        $display("DEBUG: instruction=%h", instruction);
        $display("DEBUG: extracted rd=%b", rd);
        $display("DEBUG: expected rd=00001");

        check_value({27'b0, rd}, 32'd1, "First instruction destination");

        @(posedge clk);
        #1;

        reg_write = 0;
        instruction = 32'h002081B3;

        #1;

        check_value({27'b0, rs1}, 32'd1, "Second instruction rs1");
        check_value({27'b0, rs2}, 32'd2, "Second instruction rs2");
        check_value({27'b0, rd}, 32'd3, "Second instruction rd");
        check_value(read_data1, 32'd5, "Read register x1");
        check_value(read_data2, 32'd0, "Read register x2");

        instruction = 32'h00500093;

        #1;
        check_value(read_data1, 32'd0, "Read register x0");

        $display("--------------------------------");
        $display("REGISTER FILE INTEGRATION SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule