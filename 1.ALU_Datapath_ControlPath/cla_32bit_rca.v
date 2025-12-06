`timescale 1ns / 1ps

module cla_32bit_rca(input [31:0] in1,input [31:0] in2,output [31:0] out,output cout,input cin);
wire c;
cla_16bit_rca cla_inst1(in1[15:0],in2[15:0],out[15:0],c,cin);
cla_16bit_rca cla_inst2(in1[31:16],in2[31:16],out[31:16],cout,c);
endmodule
