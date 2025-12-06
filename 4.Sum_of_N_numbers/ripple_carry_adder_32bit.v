`timescale 1ns / 1ps

module ripple_carry_adder_32bit(
    input  [31:0] A,
    input  [31:0] B,
    input         Cin,
    output [31:0] Sum,
    output        Cout
);

    wire [31:0] carry_chain;

    full_adder fa0 (
        .a(A[0]),
        .b(B[0]),
        .cin(Cin),
        .sum(Sum[0]),
        .cout(carry_chain[0])
    );

    genvar i;
    generate
        for (i = 1; i < 32; i = i + 1) begin : fa_generate_block
            full_adder fa_inst (
                .a(A[i]),
                .b(B[i]),
                .cin(carry_chain[i-1]),
                .sum(Sum[i]),
                .cout(carry_chain[i])
            );
        end
    endgenerate

    assign Cout = carry_chain[31];

endmodule
