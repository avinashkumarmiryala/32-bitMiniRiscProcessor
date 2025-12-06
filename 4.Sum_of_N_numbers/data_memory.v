`timescale 1ns / 1ps

module data_memory (
    input         clk,
    input         MemWrite,
    input  [31:0] Address,
    input  [31:0] WriteData,
    output [31:0] ReadData
);

    wire [9:0] bram_addr = Address[11:2];
    
    blk_mem_gen_1 bram_instance (
      .clka(clk),
      .ena(1'b1),
      .wea(MemWrite),
      .addra(bram_addr),
      .dina(WriteData),
      .douta(ReadData)
    );
    
    always@(posedge clk) begin
        if (MemWrite) begin
            $display("%0t MEM WRITE: addr=0x%08h data=0x%08h", $time, Address, WriteData);
        end
    end

endmodule
