`timescale 1ns / 1ps

module right_arithmetic_barrel_shifter_32(
    input [31:0] in1,
    input [31:0] in2,
    output [31:0] out
);
wire [4:0] shamt;
assign shamt=in2[4:0];
wire msb=in1[31];
wire [31:0] stage1,stage2,stage3,stage4;

assign stage1 = shamt[0] ? {{1{msb}},in1[31:1]} : in1;
assign stage2 = shamt[1] ? {{2{msb}},stage1[31:2]} : stage1;
assign stage3 = shamt[2] ? {{4{msb}},stage2[31:4]} : stage2;
assign stage4 = shamt[3] ? {{8{msb}},stage3[31:8]} : stage3;

assign out = shamt[4] ? {{16{msb}},stage4[31:16]} : stage4;

endmodule

