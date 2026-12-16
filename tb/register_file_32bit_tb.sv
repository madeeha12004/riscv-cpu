module register_file_32bit_tb;

    logic clk;
    logic reset;
    logic we;
    logic [4:0] rs1, rs2, rd;
    logic [31:0] write_data;
    logic [31:0] read_data1, read_data2;

    integer passed = 0;
    integer failed = 0;

    
    register_file_32bit dut (
        .clk(clk),
        .reset(reset),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    
    always #5 clk = ~clk;

    
    task automatic write_register(
        input logic [4:0] address,
        input logic [31:0] data
    );
        begin
            @(negedge clk);
            rd = address;
            write_data = data;
            we = 1'b1;

            @(posedge clk);
            #1;
            we = 1'b0;
        end
    endtask

    
    task automatic check_read(
        input logic [4:0] address1,
        input logic [4:0] address2,
        input logic [31:0] expected1,
        input logic [31:0] expected2
    );
        begin
            rs1 = address1;
            rs2 = address2;

            #1;

            if ((read_data1 === expected1) &&
                (read_data2 === expected2)) begin

                $display("PASS: rs1=%0d data1=%h | rs2=%0d data2=%h",
                         rs1, read_data1, rs2, read_data2);

                passed = passed + 1;
            end
            else begin
                $display("FAIL: rs1=%0d expected=%h actual=%h | rs2=%0d expected=%h actual=%h",
                         rs1, expected1, read_data1,
                         rs2, expected2, read_data2);

                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/register_file_32bit.vcd");
        $dumpvars(0, register_file_32bit_tb);

        
        clk = 0;
        reset = 1;
        we = 0;
        rs1 = 0;
        rs2 = 0;
        rd = 0;
        write_data = 0;

        
        @(posedge clk);
        #1;
        reset = 0;

        
        check_read(5'd0, 5'd0, 32'd0, 32'd0);        
        write_register(5'd1, 32'd10);
        write_register(5'd2, 32'd20);        
        check_read(5'd1, 5'd2, 32'd10, 32'd20);        
        write_register(5'd3, 32'd30);        
        check_read(5'd2, 5'd3, 32'd20, 32'd30);        
        write_register(5'd0, 32'd999);
        check_read(5'd0, 5'd1, 32'd0, 32'd10);
        write_register(5'd1, 32'd100);
        check_read(5'd1, 5'd2, 32'd100, 32'd20);
        write_register(5'd31, 32'hABCDEF12);
        check_read(5'd31, 5'd0, 32'hABCDEF12, 32'd0);

    
        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;
        reset = 0;

        
        check_read(5'd1, 5'd31, 32'd0, 32'd0);

        
        $display("--------------------------------");
        $display("REGISTER FILE TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule