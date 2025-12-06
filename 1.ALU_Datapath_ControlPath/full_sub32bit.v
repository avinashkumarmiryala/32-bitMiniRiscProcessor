`timescale 1ns / 1ps

module full_sub32bit(input [31:0] in1,input [31:0] in2,output [31:0] out,output cout,input cin);
wire [31:0] flip_in2;
assign flip_in2=~in2;
cla_32bit_rca inst1(.in1(in1),.in2(flip_in2),.out(out),.cout(cout),.cin(cin));
endmodule
