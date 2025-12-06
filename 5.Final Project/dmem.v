`timescale 1ns / 1ps

// Wrapper for the Data RAM BRAM
module data_memory (
    input         clk,
    input         MemWrite,   // Write Enable
    input  [31:0] Address,    // Byte Address from ALU
    input  [31:0] WriteData,  // Data from Register File
    output [31:0] ReadData    // Data to Register File
);

    // BRAMs use word-aligned addresses.
    wire [9:0] bram_addr = Address[11:2]; // 10 bits for 1024 depth
    
    // Instantiate the Block Memory Generator IP from Vivado
    // !!! YOU MUST GENERATE THIS IP and name it "blk_mem_gen_data" !!!
    // Config: True Dual Port RAM, 32-bit width, 1024 depth
    
    // Port A is configured as the Write Port
    // Port B is configured as the Read Port
    
    blk_mem_gen_1 bram_instance (
      .clka(clk),        // Clock
      .ena(1'b1),        // Port Enable (always on)
      .wea(MemWrite),          // Write Enable (1 bit, controlled by 'we' input)
      .addra(bram_addr), // Word Address (10 bits)
      .dina(WriteData),      // Data In
      .douta(ReadData) // Data Out
    );
    
    always@(posedge clk) begin
    if (MemWrite) begin
    $display("%0t MEM WRITE: addr=0x%08h data=0x%08h", $time, Address, WriteData);
    end
    end

endmodule