
module mux_4to1_4bit_tb;

    logic [3:0] a;
    logic [3:0] b;
    logic [3:0] c;
    logic [3:0] d;
    logic [1:0] sel;
    logic [3:0] y;

    mux_4to1_4bit dut (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .sel(sel),
        .y(y)
    );

    initial begin
        $dumpfile("sim/mux_4to1_4bit.vcd");
        $dumpvars(0, mux_4to1_4bit_tb);

        
        a = 4'b1010;
        b = 4'b0101;
        c = 4'b1100;
        d = 4'b0011;

        
        sel = 2'b00;
        #10;
        if (y !== a)
            $fatal(1, "FAIL: A selected, expected %b, got %b", a, y);
        else
            $display("PASS: A selected, y=%b", y);

        
        sel = 2'b01;
        #10;
        if (y !== b)
            $fatal(1, "FAIL: B selected, expected %b, got %b", b, y);
        else
            $display("PASS: B selected, y=%b", y);

        
        sel = 2'b10;
        #10;
        if (y !== c)
            $fatal(1, "FAIL: C selected, expected %b, got %b", c, y);
        else
            $display("PASS: C selected, y=%b", y);

        
        sel = 2'b11;
        #10;
        if (y !== d)
            $fatal(1, "FAIL: D selected, expected %b, got %b", d, y);
        else
            $display("PASS: D selected, y=%b", y);

        $display("All 4-bit 4:1 MUX tests passed.");
        $finish;
    end

endmodule
