`timescale 1ns / 1ps

module halfadder(input in1,input in2,output out,output cout);
and g1(cout,in1,in2);
xor g2(out,in1,in2);
endmodule
