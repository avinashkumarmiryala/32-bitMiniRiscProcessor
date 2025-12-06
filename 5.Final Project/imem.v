`timescale 1ns / 1ps

module instr_memory (
    input         clk,         // BRAM clock (must be driven)
    input  [31:0] ReadAddress, // Byte Address from PC
    output [31:0] Instruction  // 32-bit Instruction
);

    // Word address (assumes 32-bit words, byte-addressed PC)
    wire [9:0] bram_addr = ReadAddress[11:2]; // 10 bits for 1024 depth

    // Connect clock (do NOT tie clka to 0)
    blk_mem_gen_0 inst_rom (
        .clka(clk),
        .ena(1'b1),
        .addra(bram_addr),
        .douta(Instruction)
    );

endmodule
