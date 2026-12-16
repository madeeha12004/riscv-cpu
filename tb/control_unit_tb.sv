`timescale 1ns/1ps

module control_unit_tb;

    logic [6:0] opcode;

    logic reg_write;
    logic alu_src;
    logic mem_read;
    logic mem_write;
    logic mem_to_reg;
    logic branch;
    logic jump;
    logic [2:0] imm_type;

    integer passed = 0;
    integer failed = 0;

    logic [6:0] actual_controls;

    control_unit dut (
        .opcode(opcode),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .jump(jump),
        .imm_type(imm_type)
    );

    
    task automatic check(
        input logic [6:0] test_opcode,
        input logic [6:0] expected_controls,
        input logic [2:0] expected_imm_type
    );

        begin
            opcode = test_opcode;
            #10;

            actual_controls = {
                reg_write,
                alu_src,
                mem_read,
                mem_write,
                mem_to_reg,
                branch,
                jump
            };

            if ((actual_controls === expected_controls) &&
                (imm_type === expected_imm_type)) begin

                $display(
                    "PASS: opcode=%b controls=%b imm_type=%b",
                    opcode, actual_controls, imm_type
                );

                passed = passed + 1;
            end

            else begin

                $display(
                    "FAIL: opcode=%b expected_controls=%b actual_controls=%b expected_imm=%b actual_imm=%b",
                    opcode,
                    expected_controls,
                    actual_controls,
                    expected_imm_type,
                    imm_type
                );

                failed = failed + 1;
            end
        end
    endtask

    
    initial begin

        $dumpfile("sim/control_unit.vcd");
        $dumpvars(0, control_unit_tb);

        check(7'b0110011, 7'b1000000, 3'b000);
        check(7'b0010011, 7'b1100000, 3'b000);
        check(7'b0000011, 7'b1110100, 3'b000);
        check(7'b0100011, 7'b0101000, 3'b001);
        check(7'b1100011, 7'b0000010, 3'b010);
        check(7'b1101111, 7'b1000001, 3'b100);
        check(7'b1111111, 7'b0000000, 3'b000);

        
        $display("--------------------------------");
        $display("CONTROL UNIT TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        $finish;

    end

endmodule