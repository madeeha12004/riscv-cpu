module instruction_memory (
    input  logic [31:0] addr,
    output logic [31:0] instruction
);

    logic [31:0] memory [0:255];

    always_comb begin
        if (addr[31:10] == 0)
            instruction = memory[addr[9:2]];
        else
            instruction = 32'h00000013;
    end

endmodule