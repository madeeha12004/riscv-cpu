module r_type_alu_integration_tb;

    reg clk;
    reg reset;
    reg enable;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire [31:0] alu_result;
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] immediate;
    wire branch_taken;
    wire illegal_instruction;

    integer passed;
    integer failed;
    integer i;

    reg [31:0] instructions [0:14];
    reg [31:0] expected_a [0:14];
    reg [31:0] expected_b [0:14];
    reg [31:0] expected_result [0:14];
    reg [4:0] expected_rd [0:14];

    rv32i_datapath dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .pc(pc),
        .instruction(instruction),
        .alu_result(alu_result),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .immediate(immediate),
        .branch_taken(branch_taken),
        .illegal_instruction(illegal_instruction)
    );

    always #5 clk = ~clk;

    function automatic [31:0] encode_i;
        input [11:0] imm;
        input [4:0] rs1;
        input [2:0] funct3;
        input [4:0] rd;
        begin
            encode_i = {imm, rs1, funct3, rd, 7'b0010011};
        end
    endfunction

    function automatic [31:0] encode_r;
        input [6:0] funct7;
        input [4:0] rs2;
        input [4:0] rs1;
        input [2:0] funct3;
        input [4:0] rd;
        begin
            encode_r = {funct7, rs2, rs1, funct3, rd, 7'b0110011};
        end
    endfunction

    task check_value;
        input [31:0] actual;
        input [31:0] expected;
        input string message;
        begin
            if (actual === expected) begin
                $display("PASS: %s", message);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s Expected=%h Got=%h",
                         message, expected, actual);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        enable = 0;
        passed = 0;
        failed = 0;

        for (i = 0; i < 256; i = i + 1)
            dut.imem.memory[i] = 32'h00000013;

        instructions[0] = encode_i(12'd20, 5'd0, 3'b000, 5'd1);
        instructions[1] = encode_i(12'd5, 5'd0, 3'b000, 5'd2);
        instructions[2] = encode_i(-12'sd16, 5'd0, 3'b000, 5'd3);
        instructions[3] = encode_i(12'd2, 5'd0, 3'b000, 5'd4);
        instructions[4] = encode_i(12'd1, 5'd0, 3'b000, 5'd5);

        instructions[5] = encode_r(7'b0000000, 5'd2, 5'd1, 3'b000, 5'd6);
        instructions[6] = encode_r(7'b0100000, 5'd2, 5'd1, 3'b000, 5'd7);
        instructions[7] = encode_r(7'b0000000, 5'd2, 5'd1, 3'b111, 5'd8);
        instructions[8] = encode_r(7'b0000000, 5'd2, 5'd1, 3'b110, 5'd9);
        instructions[9] = encode_r(7'b0000000, 5'd2, 5'd1, 3'b100, 5'd10);
        instructions[10] = encode_r(7'b0000000, 5'd4, 5'd2, 3'b001, 5'd11);
        instructions[11] = encode_r(7'b0000000, 5'd4, 5'd1, 3'b101, 5'd12);
        instructions[12] = encode_r(7'b0100000, 5'd4, 5'd3, 3'b101, 5'd13);
        instructions[13] = encode_r(7'b0000000, 5'd2, 5'd3, 3'b010, 5'd14);
        instructions[14] = encode_r(7'b0000000, 5'd3, 5'd2, 3'b011, 5'd15);

        expected_a[0] = 32'd0;
        expected_a[1] = 32'd0;
        expected_a[2] = 32'd0;
        expected_a[3] = 32'd0;
        expected_a[4] = 32'd0;

        expected_b[0] = 32'd0;
        expected_b[1] = 32'd0;
        expected_b[2] = 32'd0;
        expected_b[3] = 32'd5;
        expected_b[4] = 32'd20;

        expected_result[0] = 32'd20;
        expected_result[1] = 32'd5;
        expected_result[2] = 32'hFFFFFFF0;
        expected_result[3] = 32'd2;
        expected_result[4] = 32'd1;

        expected_rd[0] = 5'd1;
        expected_rd[1] = 5'd2;
        expected_rd[2] = 5'd3;
        expected_rd[3] = 5'd4;
        expected_rd[4] = 5'd5;

        expected_a[5] = 32'd20;
        expected_b[5] = 32'd5;
        expected_result[5] = 32'd25;
        expected_rd[5] = 5'd6;

        expected_a[6] = 32'd20;
        expected_b[6] = 32'd5;
        expected_result[6] = 32'd15;
        expected_rd[6] = 5'd7;

        expected_a[7] = 32'd20;
        expected_b[7] = 32'd5;
        expected_result[7] = 32'd4;
        expected_rd[7] = 5'd8;

        expected_a[8] = 32'd20;
        expected_b[8] = 32'd5;
        expected_result[8] = 32'd21;
        expected_rd[8] = 5'd9;

        expected_a[9] = 32'd20;
        expected_b[9] = 32'd5;
        expected_result[9] = 32'd17;
        expected_rd[9] = 5'd10;

        expected_a[10] = 32'd5;
        expected_b[10] = 32'd2;
        expected_result[10] = 32'd20;
        expected_rd[10] = 5'd11;

        expected_a[11] = 32'd20;
        expected_b[11] = 32'd2;
        expected_result[11] = 32'd5;
        expected_rd[11] = 5'd12;

        expected_a[12] = 32'hFFFFFFF0;
        expected_b[12] = 32'd2;
        expected_result[12] = 32'hFFFFFFFC;
        expected_rd[12] = 5'd13;

        expected_a[13] = 32'hFFFFFFF0;
        expected_b[13] = 32'd5;
        expected_result[13] = 32'd1;
        expected_rd[13] = 5'd14;

        expected_a[14] = 32'd5;
        expected_b[14] = 32'hFFFFFFF0;
        expected_result[14] = 32'd1;
        expected_rd[14] = 5'd15;

        for (i = 0; i < 15; i = i + 1)
            dut.imem.memory[i] = instructions[i];

        repeat (2) @(negedge clk);

        reset = 0;
        enable = 1;

        #1;

        for (i = 0; i < 15; i = i + 1) begin

            check_value(pc, i * 4, "PC points to correct instruction");
            check_value(instruction, instructions[i], "Correct instruction fetched");
            check_value({31'd0, illegal_instruction}, 32'd0, "Instruction is legal");
            check_value(read_data1, expected_a[i], "First source register is correct");
            check_value(read_data2, expected_b[i], "Second source register is correct");
            check_value(alu_result, expected_result[i], "ALU result is correct");

            @(posedge clk);
            #1;

            check_value(pc, (i + 1) * 4, "PC advances correctly");
            check_value(
                dut.decoder.rf.rf.registers[expected_rd[i]],
                expected_result[i],
                "Register write-back is correct"
            );

            if (i < 14)
                @(negedge clk);
        end

        $display("--------------------------------");
        $display("R-TYPE ALU INTEGRATION SUMMARY");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL R-TYPE ALU TESTS PASSED");
        else
            $fatal(1, "R-type ALU integration tests failed");

        $finish;
    end

    initial begin
        $dumpfile("sim/r_type_alu_integration.vcd");
        $dumpvars(0, r_type_alu_integration_tb);
    end

endmodule