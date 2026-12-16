
module alu_32bit (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [2:0]  alu_op,
    output logic [31:0] result,
    output logic        zero
);

    always_comb begin

        
        result = 32'b0;

        case (alu_op)

            3'b000: result = a + b;  // to ADD

            3'b001: result = a - b;  // to SUB

            3'b010: result = a & b;  // to AND

            3'b011: result = a | b;  // to OR

            3'b100: result = a ^ b;  // to XOR

            default: result = 32'b0;

        endcase

    end

    
    assign zero = (result == 32'b0);

endmodule
