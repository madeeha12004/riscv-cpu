module subtractor_4bit_tb;

    logic [3:0] a, b;
    logic [3:0] diff;
    logic cout;

    subtractor_4bit dut (
        .a(a),
        .b(b),
        .diff(diff),
        .cout(cout)
    );

    initial begin
        $dumpfile("sim/subtractor_4bit.vcd");
        $dumpvars(0, subtractor_4bit_tb);

        
        a = 4'd7; b = 4'd3; #10;
        $display("7 - 3 = %0d, cout = %b", diff, cout);

        
        a = 4'd9; b = 4'd4; #10;
        $display("9 - 4 = %0d, cout = %b", diff, cout);

        
        a = 4'd5; b = 4'd5; #10;
        $display("5 - 5 = %0d, cout = %b", diff, cout);

        
        a = 4'd3; b = 4'd7; #10;
        $display("3 - 7 = %0d, cout = %b", diff, cout);

        
        a = 4'd15; b = 4'd1; #10;
        $display("15 - 1 = %0d, cout = %b", diff, cout);

        
        a = 4'd0; b = 4'd1; #10;
        $display("0 - 1 = %0d, cout = %b", diff, cout);

        $finish;
    end

endmodule