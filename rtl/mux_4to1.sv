module mux_4to1 (
    input  logic a,
    input  logic b,
    input  logic c,
    input  logic d,
    input  logic [1:0] sel,
    output logic y
);

    always_comb begin
        case (sel)
            2'b00: y = a;
            2'b01: y = b;
            2'b10: y = c;
            2'b11: y = d;
        endcase
    end

endmodule