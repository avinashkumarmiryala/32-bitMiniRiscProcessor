`timescale 1ns / 1ps

module cla_16bit_rca(input [7:0] in1,input [7:0] in2,output [7:0] out,output cout,input cin);
wire c;
cla cla1(in1[3:0],in2[3:0],out[3:0],c,cin);
cla cla2(in1[7:4],in2[7:4],out[7:4],cout,c);
endmodule