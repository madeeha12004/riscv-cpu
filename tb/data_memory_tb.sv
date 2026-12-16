module data_memory_tb;

    logic clk;
    logic mem_read;
    logic mem_write;
    logic [31:0] addr;
    logic [31:0] write_data;
    logic [31:0] read_data;

    integer passed;
    integer failed;

    data_memory dut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .addr(addr),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    task check_value(
        input logic [31:0] expected,
        input string test_name
    );
        begin
            if (read_data === expected) begin
                $display("PASS: %s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s Expected=%h Got=%h",
                         test_name, expected, read_data);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        mem_read = 0;
        mem_write = 0;
        addr = 0;
        write_data = 0;
        passed = 0;
        failed = 0;
            for (integer i = 0; i < 256; i = i + 1)
        dut.memory[i] = 32'b0;

        
        @(negedge clk);
        addr = 32'h00000000;
        write_data = 32'h12345678;
        mem_write = 1;

        @(posedge clk);
        #1;
        mem_write = 0;
        mem_read = 1;
        #1;
        check_value(32'h12345678, "Store and load at address 0");

        
        @(negedge clk);
        mem_read = 0;
        addr = 32'h00000004;
        write_data = 32'hAABBCCDD;
        mem_write = 1;

        @(posedge clk);
        #1;
        mem_write = 0;
        mem_read = 1;
        #1;
        check_value(32'hAABBCCDD, "Store and load at address 4");

        
        addr = 32'h00000000;
        #1;
        check_value(32'h12345678, "First memory location preserved");

        
        mem_read = 0;
        #1;
        check_value(32'h00000000, "Read disabled");

        
        addr = 32'h00000008;
        mem_read = 1;
        #1;
        check_value(32'h00000000, "Unused memory location");

        
        addr = 32'h00000400;
        #1;
        check_value(32'h00000000, "Out-of-range address");

        $display("--------------------------------");
        $display("DATA MEMORY TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

    initial begin
        $dumpfile("sim/data_memory.vcd");
        $dumpvars(0, data_memory_tb);
    end

endmodule