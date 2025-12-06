`timescale 1ns / 1ps

module cla_16bit_rca(input [15:0] in1,input [15:0] in2,output [15:0] out,output cout,input cin);
wire [2:0] c;
cla cla1(in1[3:0],in2[3:0],out[3:0],c[0],cin);
cla cla2(in1[7:4],in2[7:4],out[7:4],c[1],c[0]);
cla cla3(in1[11:8],in2[11:8],out[11:8],c[2],c[1]);
cla cla4(in1[15:12],in2[15:12],out[15:12],cout,c[2]);

endmodule
