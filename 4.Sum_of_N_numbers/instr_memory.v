`timescale 1ns / 1ps

module instr_memory (
    input         clk,
    input  [31:0] ReadAddress,
    output [31:0] Instruction
);

    wire [9:0] bram_addr = ReadAddress[11:2];

    blk_mem_gen_0 inst_rom (
        .clka(clk),
        .ena(1'b1),
        .addra(bram_addr),
        .douta(Instruction)
    );

endmodule
