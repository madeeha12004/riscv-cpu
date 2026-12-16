`timescale 1ns/1ps

module instruction_decode_tb;

    logic clk;
    logic reset;
    logic instruction_valid;
    logic [31:0] instruction;
    logic [31:0] write_data;

    logic [31:0] read_data1;
    logic [31:0] read_data2;

    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;

    logic reg_write;
    logic alu_src;
    logic mem_read;
    logic mem_write;
    logic mem_to_reg;
    logic branch;
    logic jump;
    logic jalr;
    logic [2:0] imm_type;

    integer passed = 0;
    integer failed = 0;

    instruction_decode dut (
        .clk(clk),
        .reset(reset),
        .instruction_valid(instruction_valid),
        .instruction(instruction),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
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

    always #5 clk = ~clk;

    task automatic check_value(
        input logic [31:0] actual,
        input logic [31:0] expected,
        input string test_name
    );
        begin
            if (actual === expected) begin
                $display("PASS: %s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s Expected=%h Got=%h",
                         test_name, expected, actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("sim/instruction_decode.vcd");
        $dumpvars(0, instruction_decode_tb);

        clk = 0;
        reset = 1;
        instruction_valid = 1;
        instruction = 0;
        write_data = 0;

        @(negedge clk);
        reset = 0;

        instruction = 32'h00500093;
        write_data = 32'd5;
        #1;

        check_value({27'b0, rd}, 32'd1, "ADDI destination register");
        check_value({31'b0, reg_write}, 32'd1, "ADDI register write");
        check_value({31'b0, alu_src}, 32'd1, "ADDI ALU source");
        check_value({28'b0, imm_type}, 32'd0, "ADDI immediate type");

        @(posedge clk);
        #1;

        instruction = 32'h002081B3;
        #1;

        check_value({27'b0, rs1}, 32'd1, "ADD source register 1");
        check_value({27'b0, rs2}, 32'd2, "ADD source register 2");
        check_value({27'b0, rd}, 32'd3, "ADD destination register");
        check_value(read_data1, 32'd5, "Read value from x1");
        check_value(read_data2, 32'd0, "Read value from x2");
        check_value({31'b0, reg_write}, 32'd1, "ADD register write");

        instruction = 32'h00002083;
        #1;

        check_value({31'b0, mem_read}, 32'd1, "LOAD memory read");
        check_value({31'b0, mem_to_reg}, 32'd1, "LOAD memory writeback");

        instruction = 32'h0020A023;
        #1;

        check_value({31'b0, mem_write}, 32'd1, "STORE memory write");
        check_value({28'b0, imm_type}, 32'd1, "STORE immediate type");

        instruction = 32'h00208463;
        #1;

        check_value({31'b0, branch}, 32'd1, "BRANCH control");
        check_value({28'b0, imm_type}, 32'd2, "BRANCH immediate type");

        instruction = 32'h008000EF;
        #1;

        check_value({31'b0, jump}, 32'd1, "JAL jump control");
        check_value({28'b0, imm_type}, 32'd4, "JAL immediate type");

        instruction = 32'h000000E7;
        #1;

        check_value({31'b0, jalr}, 32'd1, "JALR control");

        instruction = 32'h00000013;
        #1;

        check_value({31'b0, reg_write}, 32'd1, "ADDI x0 control");
        check_value(read_data1, 32'd0, "x0 always reads zero");

        instruction_valid = 0;
        #1;

        check_value({31'b0, reg_write}, 32'd0, "Invalid instruction blocks register write");
        check_value({31'b0, mem_write}, 32'd0, "Invalid instruction blocks memory write");
        check_value({31'b0, mem_read}, 32'd0, "Invalid instruction blocks memory read");
        check_value({31'b0, branch}, 32'd0, "Invalid instruction blocks branch");
        check_value({31'b0, jump}, 32'd0, "Invalid instruction blocks jump");
        check_value({31'b0, jalr}, 32'd0, "Invalid instruction blocks JALR");

        $display("--------------------------------");
        $display("INSTRUCTION DECODE TEST SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed != 0)
            $fatal(1, "Instruction decode tests failed");

        $finish;
    end

endmodule