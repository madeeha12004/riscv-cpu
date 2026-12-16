module mux_2to1_tb;

    logic a;
    logic b;
    logic sel;
    logic y;

    mux_2to1 dut (
        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    initial begin
        $dumpfile("sim/mux_2to1.vcd");
        $dumpvars(0, mux_2to1_tb);

        
        a = 0; b = 0; sel = 0;
        #10;
        if (y !== 0)
            $fatal(1, "FAIL: Test 1");
        else
            $display("PASS: Test 1");

        
        a = 0; b = 1; sel = 0;
        #10;
        if (y !== 0)
            $fatal(1, "FAIL: Test 2");
        else
            $display("PASS: Test 2");

        
        a = 1; b = 0; sel = 0;
        #10;
        if (y !== 1)
            $fatal(1, "FAIL: Test 3");
        else
            $display("PASS: Test 3");

        
        a = 1; b = 1; sel = 0;
        #10;
        if (y !== 1)
            $fatal(1, "FAIL: Test 4");
        else
            $display("PASS: Test 4");

        
        a = 0; b = 0; sel = 1;
        #10;
        if (y !== 0)
            $fatal(1, "FAIL: Test 5");
        else
            $display("PASS: Test 5");

        
        a = 0; b = 1; sel = 1;
        #10;
        if (y !== 1)
            $fatal(1, "FAIL: Test 6");
        else
            $display("PASS: Test 6");

        
        a = 1; b = 0; sel = 1;
        #10;
        if (y !== 0)
            $fatal(1, "FAIL: Test 7");
        else
            $display("PASS: Test 7");

        
        a = 1; b = 1; sel = 1;
        #10;
        if (y !== 1)
            $fatal(1, "FAIL: Test 8");
        else
            $display("PASS: Test 8");

        $display("All 2:1 MUX tests passed.");
        $finish;
    end

endmodule