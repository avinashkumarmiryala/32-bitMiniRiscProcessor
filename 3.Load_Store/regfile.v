`timescale 1ns / 1ps

 module regfile(
    input  wire        clk,
    input  wire        wrReg,
    input  wire [31:0] destin,
    input  wire [3:0]  src1,
    input  wire [3:0]  src2,
    input  wire [3:0]  dest,
    input  wire [3:0]  disp_idx,
    output reg  [31:0] src1out,
    output reg  [31:0] src2out,
    output reg  [31:0] disp_out,
    input  wire        rst
);
    reg [31:0] registerFile [15:0];
    integer i;

    // combinational reads
    always @(*) begin
        src1out = registerFile[src1];
        src2out = registerFile[src2];
        disp_out = registerFile[disp_idx];
    end

    // synchronous reset and write
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 16; i = i + 1)
                registerFile[i] <= i;
        end
        else begin
            if (wrReg) begin
                if (dest != 4'd0)
                    registerFile[dest] <= destin;
            end
        end
    end
endmodule
