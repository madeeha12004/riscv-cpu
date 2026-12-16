module mux_4bit (
    input  logic [3:0] a,
    input  logic [3:0] b,
    input  logic       sel,
    output logic [3:0] y
);

    assign y = sel ? b : a;

endmodule