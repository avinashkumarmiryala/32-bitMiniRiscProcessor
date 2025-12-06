`timescale 1ns / 1ps

//M Avinash Kumar 23CS10045
//R Harsha Vardhan 23CS10056

module regfile(input clk,input wrReg,input [31:0] destin,input [3:0] src1,
input [3:0] src2,input [3:0] dest,output reg [31:0] src1out,output reg [31:0] src2out,input rst);

reg [31:0] registerFile [15:0];  // 16 registers (R0-R15)
always@(*)
begin
    src1out = registerFile[src1];
    src2out = registerFile[src2];
end

always @(posedge clk or posedge rst)
begin
    if (rst) begin
        registerFile[0] <= 32'd0;
        registerFile[1] <= 32'd1;
        registerFile[2] <= 32'd2;
        registerFile[3] <= 32'd3;
        registerFile[4] <= 32'd4;
        registerFile[5] <= 32'd5;
        registerFile[6] <= 32'd6;
        registerFile[7] <= 32'd7;
        registerFile[8] <= 32'd8;
        registerFile[9] <= 32'd9;
        registerFile[10] <= 32'd10;
        registerFile[11] <= 32'd11;
        registerFile[12] <= 32'd12;
        registerFile[13] <= 32'd13;
        registerFile[14] <= 32'd14;
        registerFile[15] <= 32'd15;
    end
    else if (wrReg) begin
        //  Don't write to R0; keep it zero
        if (dest != 4'd0)
            registerFile[dest] <= destin;
    end
end

endmodule
