`timescale 1ns / 1ps

module alu_tb;
reg [31:0] in1, in2;
reg [5:0] opcode;
wire [31:0] out;
//wire Zero;
ALU alu_inst(in1,in2,opcode,out);
initial
    begin
        // Monitor results
        $monitor("time=%0d A=%d B=%d Sel=%b Out=%d", $time, in1, in2, opcode, out);
        in1=32'd10;
        in2=32'd50;
        opcode<=4'b0000;
        #10;
        
        in1<=32'd100;
        in2<=32'd5;
        opcode<=4'b0001;
        #10;
        
        in1<=32'd10;
        in2<=32'd4;
        opcode<=4'b0010;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b0011;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b0100;
        #10;
        
        in1<=32'd10;
        in2<=32'd3;
        opcode<=4'b0101;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b0110;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b0111;
        #10;
        
        in1<=32'd16;
        in2<=32'd2;
        opcode<=4'b1000;
        #10;
        
        in1<=32'd32;
        in2<=32'd2;
        opcode<=4'b1001;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b1010;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b1011;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b1100;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b1101;
        #10;
        
        in1<=16'd10;
        in2<=16'd5;
        opcode<=4'b1110;
        #10;
        
        in1<=32'd10;
        in2<=32'd5;
        opcode<=4'b1111;
        #10;
    end
endmodule
