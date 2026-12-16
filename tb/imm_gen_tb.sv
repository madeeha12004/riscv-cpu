`timescale 1ns/1ps

module imm_gen_tb;

    logic [31:0] instr;
    logic [2:0] imm_type;
    logic [31:0] imm;

    integer passed = 0;
    integer failed = 0;

    imm_gen dut (
        .instr(instr),
        .imm_type(imm_type),
        .imm(imm)
    );

    task automatic check(
        input logic [2:0] test_type,
        input logic [31:0] test_instr,
        input logic [31:0] expected
    );
        begin
            imm_type = test_type;
            instr = test_instr;
            #10;

            if (imm === expected) begin
                $display("PASS: type=%b imm=%h",
                         imm_type, imm);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: type=%b expected=%h got=%h",
                         imm_type, expected, imm);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/imm_gen.vcd");
        $dumpvars(0, imm_gen_tb);

        
        check(3'b000, 32'h00A00093, 32'h0000000A);
        check(3'b000, 32'hFFF00093, 32'hFFFFFFFF);
        check(3'b001, 32'h00202623, 32'h0000000C);
        check(3'b001, 32'hFE002FA3, 32'hFFFFFFFF);
        check(3'b010, 32'h00000463, 32'h00000008);
        check(3'b010, 32'hFE000EE3, 32'hFFFFFFFC);
        check(3'b011, 32'h12345037, 32'h12345000);
        check(3'b100, 32'h0080006F, 32'h00000008);
        check(3'b100, 32'hFFDFF06F, 32'hFFFFFFFC);
        check(3'b101, 32'hFFFFFFFF, 32'h00000000);

        $display("--------------------------------");
        $display("IMM GEN TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

endmodule