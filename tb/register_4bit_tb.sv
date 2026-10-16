
module register_4bit_tb;

    logic clk;
    logic [3:0] d;
    logic [3:0] q;

    register_4bit dut (
        .clk(clk),
        .d(d),
        .q(q)
    );

    
    initial clk = 0;
    always #5 clk = ~clk;

    
    initial begin
        $dumpfile("sim/register_4bit.vcd");
        $dumpvars(0, register_4bit_tb);

        d = 4'b0000;

        
        @(posedge clk);
        #1;
        if (q !== 4'b0000)
            $fatal(1, "FAIL: expected 0000, got %b", q);
        else
            $display("PASS: q = %b", q);

        @(negedge clk);
        d = 4'b1010;
        @(posedge clk);
        #1;
        if (q !== 4'b1010)
            $fatal(1, "FAIL: expected 1010, got %b", q);
        else
            $display("PASS: q = %b", q);

        @(negedge clk);
        d = 4'b0101;
        @(posedge clk);
        #1;
        if (q !== 4'b0101)
            $fatal(1, "FAIL: expected 0101, got %b", q);
        else
            $display("PASS: q = %b", q);

        @(negedge clk);
        d = 4'b1111;
        @(posedge clk);
        #1;
        if (q !== 4'b1111)
            $fatal(1, "FAIL: expected 1111, got %b", q);
        else
            $display("PASS: q = %b", q);

        @(negedge clk);
        d = 4'b0011;
        @(posedge clk);
        #1;
        if (q !== 4'b0011)
            $fatal(1, "FAIL: expected 0011, got %b", q);
        else
            $display("PASS: q = %b", q);

        $display("All 4-bit register tests passed.");
        $finish;
    end

endmodule
