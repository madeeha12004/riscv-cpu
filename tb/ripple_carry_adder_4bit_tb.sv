module ripple_carry_adder_4bit_tb;

    logic [3:0] a;
    logic [3:0] b;
    logic cin;
    logic [3:0] sum;
    logic cout;

    logic [4:0] expected;

    ripple_carry_adder_4bit dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        $dumpfile("sim/ripple_carry_adder_4bit.vcd");
        $dumpvars(0, ripple_carry_adder_4bit_tb);

        
        a = 4'b0101; b = 4'b0011; cin = 0;
        expected = 5'b01000;
        #10;
        if ({cout, sum} !== expected)
            $fatal(1, "FAIL Test 1: got %b, expected %b",
                   {cout, sum}, expected);
        else
            $display("PASS Test 1: %b + %b = %b",
                     a, b, {cout, sum});

        
        a = 4'b0010; b = 4'b0100; cin = 0;
        expected = 5'b00110;
        #10;
        if ({cout, sum} !== expected)
            $fatal(1, "FAIL Test 2");
        else
            $display("PASS Test 2: %b + %b = %b",
                     a, b, {cout, sum});

        
        a = 4'b1111; b = 4'b0001; cin = 0;
        expected = 5'b10000;
        #10;
        if ({cout, sum} !== expected)
            $fatal(1, "FAIL Test 3");
        else
            $display("PASS Test 3: %b + %b = %b",
                     a, b, {cout, sum});

        
        a = 4'b0111; b = 4'b1000; cin = 0;
        expected = 5'b01111;
        #10;
        if ({cout, sum} !== expected)
            $fatal(1, "FAIL Test 4");
        else
            $display("PASS Test 4: %b + %b = %b",
                     a, b, {cout, sum});

        
        a = 4'b1111; b = 4'b1111; cin = 0;
        expected = 5'b11110;
        #10;
        if ({cout, sum} !== expected)
            $fatal(1, "FAIL Test 5");
        else
            $display("PASS Test 5: %b + %b = %b",
                     a, b, {cout, sum});

        
        a = 4'b0011; b = 4'b0100; cin = 1;
        expected = 5'b01000;
        #10;
        if ({cout, sum} !== expected)
            $fatal(1, "FAIL Test 6");
        else
            $display("PASS Test 6: %b + %b + cin = %b",
                     a, b, {cout, sum});

        
        a = 4'b0000; b = 4'b0000; cin = 1;
        expected = 5'b00001;
        #10;
        if ({cout, sum} !== expected)
            $fatal(1, "FAIL Test 7");
        else
            $display("PASS Test 7: %b + %b + cin = %b",
                     a, b, {cout, sum});

        
        a = 4'b1111; b = 4'b0000; cin = 1;
        expected = 5'b10000;
        #10;
        if ({cout, sum} !== expected)
            $fatal(1, "FAIL Test 8");
        else
            $display("PASS Test 8: %b + %b + cin = %b",
                     a, b, {cout, sum});

        $display("All 4-bit ripple-carry adder tests passed.");

        $finish;
    end

endmodule