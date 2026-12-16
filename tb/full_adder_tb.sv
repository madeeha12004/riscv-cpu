
module full_adder_tb;

    logic a;
    logic b;
    logic cin;
    logic sum;
    logic cout;

    full_adder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        $dumpfile("sim/full_adder.vcd");
        $dumpvars(0, full_adder_tb);

        
        a = 0; b = 0; cin = 0;
        #10;
        if ({cout, sum} !== 2'b00)
            $fatal(1, "FAIL: 000");
        else
            $display("PASS: 000 -> %b%b", cout, sum);

        
        a = 0; b = 0; cin = 1;
        #10;
        if ({cout, sum} !== 2'b01)
            $fatal(1, "FAIL: 001");
        else
            $display("PASS: 001 -> %b%b", cout, sum);

        
        a = 0; b = 1; cin = 0;
        #10;
        if ({cout, sum} !== 2'b01)
            $fatal(1, "FAIL: 010");
        else
            $display("PASS: 010 -> %b%b", cout, sum);

        
        a = 0; b = 1; cin = 1;
        #10;
        if ({cout, sum} !== 2'b10)
            $fatal(1, "FAIL: 011");
        else
            $display("PASS: 011 -> %b%b", cout, sum);

        
        a = 1; b = 0; cin = 0;
        #10;
        if ({cout, sum} !== 2'b01)
            $fatal(1, "FAIL: 100");
        else
            $display("PASS: 100 -> %b%b", cout, sum);

        
        a = 1; b = 0; cin = 1;
        #10;
        if ({cout, sum} !== 2'b10)
            $fatal(1, "FAIL: 101");
        else
            $display("PASS: 101 -> %b%b", cout, sum);

        
        a = 1; b = 1; cin = 0;
        #10;
        if ({cout, sum} !== 2'b10)
            $fatal(1, "FAIL: 110");
        else
            $display("PASS: 110 -> %b%b", cout, sum);

        
        a = 1; b = 1; cin = 1;
        #10;
        if ({cout, sum} !== 2'b11)
            $fatal(1, "FAIL: 111");
        else
            $display("PASS: 111 -> %b%b", cout, sum);

        $display("All full adder tests passed.");
        $finish;
    end

endmodule
