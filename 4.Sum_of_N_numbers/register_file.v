`timescale 1ns / 1ps

module register_file(
    input           clk,
    input           reset,
    input           RegWrite,
    input    [4:0]  ReadAddr1,
    input    [4:0]  ReadAddr2,
    input    [4:0]  WriteAddr,
    input    [31:0] WriteData,
    output   [31:0] ReadData1,
    output   [31:0] ReadData2
);

    reg [31:0] registers [31:0];

    assign ReadData1 = (ReadAddr1 == 5'b00000) ? 32'b0 : registers[ReadAddr1];
    assign ReadData2 = (ReadAddr2 == 5'b00000) ? 32'b0 : registers[ReadAddr2];

    integer i;
    always @(posedge clk) begin
        if (reset) begin
            registers[0]  <= 32'h0;
            registers[1]  <= 32'h1; 
            registers[2]  <= 32'h2; 
            registers[3]  <= 32'h3; 
            registers[4]  <= 32'h4; 
            registers[5]  <= 32'h5; 
            registers[6]  <= 32'h6;
            registers[7]  <= 32'h7;
            registers[8]  <= 32'h8;
            registers[9]  <= 32'h9;
            registers[10] <= 32'hA;
            registers[11] <= 32'hB; 
            registers[12] <= 32'hC; 
            registers[13] <= 32'hD; 
            registers[14] <= 32'hE;
            registers[15] <= 32'hF;
            registers[16] <= 32'h00000000;
            for (i = 17; i < 32; i = i + 1) begin
                registers[i] <= 32'h00000000;
            end
        end else if (RegWrite && (WriteAddr != 5'b00000)) begin
            registers[WriteAddr] <= WriteData; 
            $display("%0t REG WRITE: R%0d <= 0x%08h", $time, WriteAddr, WriteData);
        end
    end

endmodule
