module half_adder_tb;

    logic a;
    logic b;
    logic sum;
    logic carry;

    half_adder dut (
        .a(a),
        .b(b),
        .sum(sum),
        .carry(carry)
    );

    initial begin
        $dumpfile("sim/half_adder.vcd");
        $dumpvars(0, half_adder_tb);

        
        a = 0; b = 0;
        #10;
        if ({carry, sum} !== 2'b00)
            $fatal(1, "FAIL: 0 + 0");
        else
            $display("PASS: 0 + 0 = %b%b", carry, sum);

        
        a = 0; b = 1;
        #10;
        if ({carry, sum} !== 2'b01)
            $fatal(1, "FAIL: 0 + 1");
        else
            $display("PASS: 0 + 1 = %b%b", carry, sum);

        
        a = 1; b = 0;
        #10;
        if ({carry, sum} !== 2'b01)
            $fatal(1, "FAIL: 1 + 0");
        else
            $display("PASS: 1 + 0 = %b%b", carry, sum);

        
        a = 1; b = 1;
        #10;
        if ({carry, sum} !== 2'b10)
            $fatal(1, "FAIL: 1 + 1");
        else
            $display("PASS: 1 + 1 = %b%b", carry, sum);

        $display("All half adder tests passed.");
        $finish;
    end

endmodule
