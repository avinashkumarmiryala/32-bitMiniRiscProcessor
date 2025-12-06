`timescale 1ns / 1ps

module register_file(
    input           clk,
    input           reset,      // Synchronous reset signal
    input           RegWrite,   // Write enable signal from control unit
    input    [4:0]  ReadAddr1,  // 5-bit Address for Read Port 1 (rs) 
    input    [4:0]  ReadAddr2,  // 5-bit Address for Read Port 2 (rt) 
    input    [4:0]  WriteAddr,  // 5-bit Address for Write Port (rd/rt)
    input    [31:0] WriteData,  // Data to be written
    output   [31:0] ReadData1,
    output   [31:0] ReadData2
);

  
    reg [31:0] registers [31:0];

    // Asynchronous read ports.
    // R0 is hardwired to zero [cite: 41]
    assign ReadData1 = (ReadAddr1 == 5'b00000) ? 32'b0 : registers[ReadAddr1];
    assign ReadData2 = (ReadAddr2 == 5'b00000) ? 32'b0 : registers[ReadAddr2];

    // Synchronous write and reset logic
    integer i;
    always @(posedge clk) begin
        if (reset) begin
            // On reset, load initial values for R0-R15 
            registers[0]  <= 32'h00000000; // $R0 
            registers[1]  <= 32'h11111111; 
            registers[2]  <= 32'h12345678; 
            registers[3]  <= 32'h00000080; 
            registers[4]  <= 32'h00000200; 
            registers[5]  <= 32'h00000100; 
            registers[6]  <= 32'h66666666;
            registers[7]  <= 32'h77777777;
            registers[8]  <= 32'h88888888;
            registers[9]  <= 32'h99999999;
            registers[10] <= 32'hAAAAAAAA;
            registers[11] <= 32'hBBBBBBBB; 
            registers[12] <= 32'hCCCCCCCC; 
            registers[13] <= 32'hDDDDDDDD; 
            registers[14] <= 32'hEEEEEEEE;
            registers[15] <= 32'hFFFFFFFF;
            registers[16] <= 32'h00000000; 
            
            // Initialize remaining registers to 0
            for (i = 17; i < 32; i = i + 1) begin
                registers[i] <= 32'h00000000;
            end
            
        end else if (RegWrite && (WriteAddr != 5'b00000)) begin
            // If not resetting, perform the write operation if enabled
            registers[WriteAddr] <= WriteData; 
            $display("%0t REG WRITE: R%0d <= 0x%08h", $time, WriteAddr, WriteData);
        end
    end
    

    


endmodule