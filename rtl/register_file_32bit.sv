module register_file_32bit (
    input  logic        clk,
    input  logic        reset,
    input  logic        we,
    input  logic [4:0]  rs1,
    input  logic [4:0]  rs2,
    input  logic [4:0]  rd,
    input  logic [31:0] write_data,

    output logic [31:0] read_data1,
    output logic [31:0] read_data2
);


    logic [31:0] registers [0:31];

    
    always_ff @(posedge clk) begin

        if (reset) begin
            for (integer i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end

        else if (we && (rd != 5'd0)) begin
            registers[rd] <= write_data;
        end

    end

    
    always_comb begin
        if (rs1 == 5'd0)
            read_data1 = 32'b0;
        else
            read_data1 = registers[rs1];
    end

    
    always_comb begin
        if (rs2 == 5'd0)
            read_data2 = 32'b0;
        else
            read_data2 = registers[rs2];
    end

endmodule