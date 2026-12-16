
module subtractor_4bit (
    input  logic [3:0] a,
    input  logic [3:0] b,
    output logic [3:0] diff,
    output logic       cout
);

    logic [3:0] b_inverted;

    
    assign b_inverted = ~b;

    
    ripple_carry_adder_4bit adder (
        .a(a),
        .b(b_inverted),
        .cin(1'b1),
        .sum(diff),
        .cout(cout)
    );

endmodule
