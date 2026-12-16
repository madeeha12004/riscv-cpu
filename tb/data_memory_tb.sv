`timescale 1ns/1ps

module data_memory_tb;

    logic clk;
    logic mem_read;
    logic mem_write;
    logic [2:0] funct3;
    logic [31:0] addr;
    logic [31:0] write_data;
    logic [31:0] read_data;

    integer passed;
    integer failed;

    data_memory dut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .funct3(funct3),
        .addr(addr),
        .write_data(write_data),
        .read_data(read_data)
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

        $dumpfile("sim/data_memory.vcd");
        $dumpvars(0, data_memory_tb);

        clk = 0;
        mem_read = 0;
        mem_write = 0;
        funct3 = 0;
        addr = 0;
        write_data = 0;
        passed = 0;
        failed = 0;

        for (integer i = 0; i < 1024; i = i + 1)
            dut.memory[i] = 8'b0;

        @(negedge clk);
        addr = 0;
        write_data = 32'h00000080;
        funct3 = 3'b000;
        mem_write = 1;

        @(posedge clk);
        #1;
        mem_write = 0;
        check_value({24'b0, dut.memory[0]}, 32'h00000080,
                    "Store byte");

        @(negedge clk);
        addr = 2;
        write_data = 32'hFFFFFF80;
        funct3 = 3'b001;
        mem_write = 1;

        @(posedge clk);
        #1;
        mem_write = 0;

        check_value({24'b0, dut.memory[2]}, 32'h00000080,
                    "Store halfword low byte");
        check_value({24'b0, dut.memory[3]}, 32'h000000FF,
                    "Store halfword high byte");

        @(negedge clk);
        addr = 4;
        write_data = 32'd13;
        funct3 = 3'b010;
        mem_write = 1;

        @(posedge clk);
        #1;
        mem_write = 0;
        mem_read = 1;
        #1;

        check_value(read_data, 32'd13, "Store and read word");

        addr = 0;
        #1;
        check_value(read_data, 32'hFF800080,
                    "Read combined byte and halfword");

        mem_read = 0;

        @(negedge clk);
        addr = 1;
        write_data = 32'h000000AA;
        funct3 = 3'b000;
        mem_write = 1;

        @(posedge clk);
        #1;
        mem_write = 0;
        mem_read = 1;
        #1;

        check_value(read_data, 32'hFF80AA80,
                    "Byte store preserves neighboring bytes");

        mem_read = 0;

        @(negedge clk);
        addr = 2;
        write_data = 32'h0000BEEF;
        funct3 = 3'b001;
        mem_write = 1;

        @(posedge clk);
        #1;
        mem_write = 0;
        mem_read = 1;
        #1;

        check_value(read_data, 32'hBEEFAA80,
                    "Halfword store preserves neighboring bytes");

        mem_read = 0;
        #1;
        check_value(read_data, 32'b0, "Read disabled");

        addr = 32'h00000400;
        mem_read = 1;
        #1;
        check_value(read_data, 32'b0, "Out-of-range read");

        $display("--------------------------------");
        $display("DATA MEMORY TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule