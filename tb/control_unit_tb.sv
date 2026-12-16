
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
    logic jalr;
    logic [2:0] imm_type;

    logic [7:0] actual_controls;

    integer passed = 0;
    integer failed = 0;

    control_unit dut (
        .opcode(opcode),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .imm_type(imm_type)
    );

    task automatic check(
        input logic [6:0] test_opcode,
        input logic [7:0] expected_controls,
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
                jump,
                jalr
            };

            if ((actual_controls === expected_controls) &&
                (imm_type === expected_imm_type)) begin
                $display("PASS: opcode=%b controls=%b imm=%b",
                         opcode, actual_controls, imm_type);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: opcode=%b expected=%b actual=%b expected_imm=%b actual_imm=%b",
                         opcode, expected_controls, actual_controls,
                         expected_imm_type, imm_type);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("sim/control_unit.vcd");
        $dumpvars(0, control_unit_tb);

        check(7'b0110011, 8'b10000000, 3'b000); // R-type
        check(7'b0010011, 8'b11000000, 3'b000); // I-type
        check(7'b0000011, 8'b11101000, 3'b000); // Load
        check(7'b0100011, 8'b01010000, 3'b001); // Store
        check(7'b1100011, 8'b00000100, 3'b010); // Branch
        check(7'b1101111, 8'b10000010, 3'b100); // JAL
        check(7'b1100111, 8'b11000011, 3'b000); // JALR
        check(7'b0110111, 8'b10000000, 3'b011); // LUI
        check(7'b0010111, 8'b10000000, 3'b011); // AUIPC
        check(7'b1111111, 8'b00000000, 3'b000); // Unsupported

        $display("--------------------------------");
        $display("CONTROL UNIT TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed != 0)
            $fatal(1, "Control unit tests failed");

        $finish;
    end

endmodule
