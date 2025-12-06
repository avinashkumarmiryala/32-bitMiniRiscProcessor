`timescale 1ns / 1ps

module processor_top (
    input         clk,
    input         reset,
    input  [0:0]  sw,
    output [15:0] led
);

    wire [31:0] final_result;
    wire        is_halted;

    processor uut (
        .clk(clk),
        .reset(reset),
        .display_data_out(final_result),
        .is_halted_out(is_halted)
    );
    
    assign led = sw[0] ? final_result[31:16] : final_result[15:0];

endmodule
