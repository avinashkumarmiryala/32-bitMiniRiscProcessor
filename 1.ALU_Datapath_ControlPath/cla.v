`timescale 1ns / 1ps


module cla(input [3:0] in1,input [3:0] in2,output [3:0] out,output cout,input cin);
wire [3:0] c,p,g;
wire [11:0] t;
//halfadder h1(in1[0],in2[0],out[0],c1);

xor xor1(p[0],in1[0],in2[0]);
and a1(g[0],in1[0],in2[0]);
and a2(t[0],p[0],cin);
or or2(c[1],t[0],g[0]);
xor xor2(out[0],p[0],cin);


xor xor3(p[1],in1[1],in2[1]);
and a3(g[1],in1[1],in2[1]);
and a4(t[1],p[1],g[0]);
and a5(t[2],p[1],p[0],cin);
or or4(c[2],t[1],g[1],t[2]);
xor xor4(out[1],p[1],c[1]);


xor xor5(p[2],in1[2],in2[2]);
and a6(g[2],in1[2],in2[2]);
and a7(t[3],t[1],p[2]);
and a8(t[5],g[1],p[2]);
and a9(t[4],t[2],p[2]);
or or6(c[3],t[3],g[2],t[4],t[5]);
xor xor6(out[2],p[2],c[2]);

xor xor7(p[3],in1[3],in2[3]);
and a10(g[3],in1[3],in2[3]);
and a11(t[6],p[3],t[5]);
and a12(t[7],p[3],t[3]);
and a13(t[8],p[3],t[4]);
and a14(t[9],p[3],g[2]);
or or7(t[10],t[6],t[7],t[8],t[9]);
or or8(cout,t[10],g[3]);
xor xor8(out[3],p[3],c[3]);


endmodule
