`timescale 1ns / 1ps

module ripple_carry_adder_32bit(
    input  [31:0] A,    // 32-bit operand A
    input  [31:0] B,    // 32-bit operand B
    input         Cin,  // 1-bit carry-in
    output [31:0] Sum,  // 32-bit sum output
    output        Cout  // 1-bit final carry-out
);

    // Internal wire to connect the carry chain between full adders
    wire [31:0] carry_chain;

    // Instantiate the first full adder (LSB)
    full_adder fa0 (
        .a(A[0]),
        .b(B[0]),
        .cin(Cin),
        .sum(Sum[0]),
        .cout(carry_chain[0])
    );

    // Instantiate the remaining 31 full adders using a generate block
    genvar i;
    generate
        for (i = 1; i < 32; i = i + 1) begin : fa_generate_block
            full_adder fa_inst (
                .a(A[i]),
                .b(B[i]),
                .cin(carry_chain[i-1]), // Connect carry chain
                .sum(Sum[i]),
                .cout(carry_chain[i])
            );
        end
    endgenerate

    // Assign the final carry-out
    assign Cout = carry_chain[31];

endmodule
