
module data_memory (
    input  logic        clk,
    input  logic        mem_read,
    input  logic        mem_write,
    input  logic [2:0]  funct3,
    input  logic [31:0] addr,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);

    logic [7:0] memory [0:1023];

    always_ff @(posedge clk) begin
        if (mem_write && (addr[31:10] == 0)) begin
            case (funct3)
                3'b000: begin
                    memory[addr[9:0]] <= write_data[7:0];
                end

                3'b001: begin
                    if ((addr[0] == 0) && (addr[9:0] <= 10'd1022)) begin
                        memory[addr[9:0]] <= write_data[7:0];
                        memory[addr[9:0] + 10'd1] <= write_data[15:8];
                    end
                end

                3'b010: begin
                    if ((addr[1:0] == 0) && (addr[9:0] <= 10'd1020)) begin
                        memory[addr[9:0]] <= write_data[7:0];
                        memory[addr[9:0] + 10'd1] <= write_data[15:8];
                        memory[addr[9:0] + 10'd2] <= write_data[23:16];
                        memory[addr[9:0] + 10'd3] <= write_data[31:24];
                    end
                end

                default: begin
                end
            endcase
        end
    end

    always_comb begin
        if (mem_read && (addr[31:10] == 0)) begin
            read_data = {
                memory[{addr[9:2], 2'b11}],
                memory[{addr[9:2], 2'b10}],
                memory[{addr[9:2], 2'b01}],
                memory[{addr[9:2], 2'b00}]
            };
        end
        else begin
            read_data = 32'b0;
        end
    end

endmodule
