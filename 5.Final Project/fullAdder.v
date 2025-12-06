`timescale 1ns / 1ps

module full_adder(
    input  a,    // 1-bit input a
    input  b,    // 1-bit input b
    input  cin,  // 1-bit carry-in
    output sum,  // 1-bit sum output
    output cout  // 1-bit carry-out
);

    assign sum = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);

endmodule
