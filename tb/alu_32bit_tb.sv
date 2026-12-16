module alu_32bit_tb;

    logic [31:0] a, b;
    logic [2:0] alu_op;
    logic [31:0] result;
    logic zero;

    
    alu_32bit dut (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .result(result),
        .zero(zero)
    );

    
    task automatic check_result(
        input logic [31:0] test_a,
        input logic [31:0] test_b,
        input logic [2:0]  test_op,
        input logic [31:0] expected
    );
        begin
            a = test_a;
            b = test_b;
            alu_op = test_op;

            #10;

            if (result === expected) begin
                $display("PASS: op=%b a=%h b=%h result=%h zero=%b",
                         alu_op, a, b, result, zero);
            end
            else begin
                $display("FAIL: op=%b a=%h b=%h expected=%h actual=%h",
                         alu_op, a, b, expected, result);
            end
        end
    endtask

    initial begin

        $dumpfile("sim/alu_32bit.vcd");
        $dumpvars(0, alu_32bit_tb);

        
        check_result(32'd10, 32'd5, 3'b000, 32'd15);

        
        check_result(32'd10, 32'd5, 3'b001, 32'd5);

        
        check_result(32'h0000000F, 32'h00000003,
                     3'b010, 32'h00000003);

        
        check_result(32'h0000000F, 32'h00000003,
                     3'b011, 32'h0000000F);

        
        check_result(32'h0000000F, 32'h00000003,
                     3'b100, 32'h0000000C);

        
        check_result(32'hFFFFFFFF, 32'h00000001,
                     3'b000, 32'h00000000);

        
        check_result(32'd25, 32'd25,
                     3'b001, 32'h00000000);

        
        check_result(32'd10, 32'd5,
                     3'b101, 32'h00000000);

        $display("--------------------------------");
        $display("ALU testbench completed.");
        $finish;

    end

endmodule
