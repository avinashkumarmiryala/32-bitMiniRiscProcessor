`timescale 1ns / 1ps

module left_barrel_shifter_32(input [31:0] in1,input [31:0] in2,output [31:0] out);
wire [4:0] shamt;
assign shamt=in2[4:0];
wire c;
wire [31:0] stage1,stage2,stage3,stage4;
assign c = in1[31];
assign stage1 = shamt[0] ? {in1[30:0],1'b0} : in1;
assign stage2 = shamt[1] ? {stage1[29:0],2'b0} : stage1;
assign stage3 = shamt[2] ? {stage2[27:0],4'b0} : stage2;
assign stage4 = shamt[3] ? {stage3[23:0],8'b0} : stage3;

assign out = shamt[4] ? {stage4[15:0],16'b0} : stage4;

assign out[31]=c;
endmodule
