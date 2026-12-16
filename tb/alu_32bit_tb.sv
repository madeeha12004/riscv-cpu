module alu_32bit_tb;

    logic [31:0] a, b;
    logic [3:0] alu_op;
    logic [31:0] result;
    logic zero;

    integer passed = 0;
    integer failed = 0;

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
        input logic [3:0]  test_op,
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
                passed = passed + 1;
            end
            else begin
                $display("FAIL: op=%b a=%h b=%h expected=%h actual=%h",
                         alu_op, a, b, expected, result);
                failed = failed + 1;
            end
        end

    endtask

    initial begin

        $dumpfile("sim/alu_32bit.vcd");
        $dumpvars(0, alu_32bit_tb);

        // ADD
        check_result(32'd10, 32'd5, 4'b0000, 32'd15);

        // SUB
        check_result(32'd10, 32'd5, 4'b0001, 32'd5);

        // AND
        check_result(32'h0F, 32'h03, 4'b0010, 32'h03);

        // OR
        check_result(32'h0F, 32'h03, 4'b0011, 32'h0F);

        // XOR
        check_result(32'h0F, 32'h03, 4'b0100, 32'h0C);

        
        check_result(32'd1, 32'd4, 4'b0101, 32'd16);

        
        check_result(32'hF0000000, 32'd4,
                     4'b0110, 32'h0F000000);

        
        check_result(32'hF0000000, 32'd4,
                     4'b0111, 32'hFF000000);

        
        check_result(32'hFFFFFFFF, 32'd1,
                     4'b1000, 32'd1);

        
        check_result(32'hFFFFFFFF, 32'd1,
                     4'b1001, 32'd0);

        
        check_result(32'd5, 32'd3,
                     4'b1000, 32'd0);

        
        check_result(32'hFFFFFFFF, 32'd1,
                     4'b0000, 32'd0);

        $display("--------------------------------");
        $display("ALU TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule
