module mux_4to1_tb;

    logic a;
    logic b;
    logic c;
    logic d;
    logic [1:0] sel;
    logic y;

    mux_4to1 dut (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .sel(sel),
        .y(y)
    );

    initial begin
        $dumpfile("sim/mux_4to1.vcd");
        $dumpvars(0, mux_4to1_tb);

        
        a = 0;
        b = 1;
        c = 0;
        d = 1;

        
        sel = 2'b00;
        #10;
        if (y !== a)
            $fatal(1, "FAIL: A selected");
        else
            $display("PASS: A selected, y=%b", y);

        
        sel = 2'b01;
        #10;
        if (y !== b)
            $fatal(1, "FAIL: B selected");
        else
            $display("PASS: B selected, y=%b", y);

        
        sel = 2'b10;
        #10;
        if (y !== c)
            $fatal(1, "FAIL: C selected");
        else
            $display("PASS: C selected, y=%b", y);

        
        sel = 2'b11;
        #10;
        if (y !== d)
            $fatal(1, "FAIL: D selected");
        else
            $display("PASS: D selected, y=%b", y);

        $display("All 4:1 MUX tests passed.");
        $finish;
    end

endmodule