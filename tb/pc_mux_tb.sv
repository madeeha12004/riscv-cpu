`timescale 1ns/1ps

module pc_mux_tb;

    logic [31:0] pc_plus_4;
    logic [31:0] branch_target;
    logic [31:0] jump_target;
    logic [31:0] jalr_target;
    logic [1:0] pc_sel;
    logic [31:0] next_pc;

    integer passed = 0;
    integer failed = 0;

    pc_mux dut (
        .pc_plus_4(pc_plus_4),
        .branch_target(branch_target),
        .jump_target(jump_target),
        .jalr_target(jalr_target),
        .pc_sel(pc_sel),
        .next_pc(next_pc)
    );

    task automatic check_pc(input logic [31:0] expected);
        begin
            #1;
            if (next_pc === expected) begin
                $display("PASS: pc_sel=%b next_pc=%h", pc_sel, next_pc);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: pc_sel=%b expected=%h got=%h",
                         pc_sel, expected, next_pc);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("sim/pc_mux.vcd");
        $dumpvars(0, pc_mux_tb);

        pc_plus_4 = 32'h00000004;
        branch_target = 32'h00000020;
        jump_target = 32'h00000100;
        jalr_target = 32'h00000024;

        pc_sel = 2'b00;
        check_pc(32'h00000004);

        pc_sel = 2'b01;
        check_pc(32'h00000020);

        pc_sel = 2'b10;
        check_pc(32'h00000100);

        pc_sel = 2'b11;
        check_pc(32'h00000024);

        pc_plus_4 = 32'h00000104;
        branch_target = 32'h00000200;
        jump_target = 32'h00000300;
        jalr_target = 32'h00000400;

        pc_sel = 2'b00;
        check_pc(32'h00000104);

        pc_sel = 2'b01;
        check_pc(32'h00000200);

        pc_sel = 2'b10;
        check_pc(32'h00000300);

        pc_sel = 2'b11;
        check_pc(32'h00000400);

        $display("--------------------------------");
        $display("PC MUX TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;
    end

endmodule