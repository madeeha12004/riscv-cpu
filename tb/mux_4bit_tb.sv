module mux_4bit_tb;

    logic [3:0] a;
    logic [3:0] b;
    logic sel;
    logic [3:0] y;

    mux_4bit dut (
        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    initial begin
        $dumpfile("sim/mux_4bit.vcd");
        $dumpvars(0, mux_4bit_tb);

        
        a = 4'b1010;
        b = 4'b1100;
        sel = 0;
        #10;
        if (y !== 4'b1010)
            $fatal(1, "FAIL: Test 1, got %b", y);
        else
            $display("PASS: Test 1");

        
        sel = 1;
        #10;
        if (y !== 4'b1100)
            $fatal(1, "FAIL: Test 2, got %b", y);
        else
            $display("PASS: Test 2");

        
        a = 4'b0001;
        b = 4'b1110;
        sel = 0;
        #10;
        if (y !== 4'b0001)
            $fatal(1, "FAIL: Test 3, got %b", y);
        else
            $display("PASS: Test 3");

        
        sel = 1;
        #10;
        if (y !== 4'b1110)
            $fatal(1, "FAIL: Test 4, got %b", y);
        else
            $display("PASS: Test 4");

        
        a = 4'b0000;
        b = 4'b1111;
        sel = 0;
        #10;
        if (y !== 4'b0000)
            $fatal(1, "FAIL: Test 5, got %b", y);
        else
            $display("PASS: Test 5");

        
        sel = 1;
        #10;
        if (y !== 4'b1111)
            $fatal(1, "FAIL: Test 6, got %b", y);
        else
            $display("PASS: Test 6");

        $display("All 4-bit MUX tests passed.");
        $finish;
    end

endmodule