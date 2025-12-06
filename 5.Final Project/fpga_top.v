`timescale 1ns / 1ps

module processor_top (
    input         clk,    
    input         reset,  // CPU Reset Button (BTNC) 
    input  [0:0]  sw,     // Display Select Switch (SW[0])
    output [15:0] led     // 16 Green LEDs 
);

    wire [31:0] final_result;
    wire        is_halted;

    // Instantiate the full processor
    processor uut (
        .clk(clk),
        .reset(reset),
        .display_data_out(final_result),
        .is_halted_out(is_halted)
    );
    
    // Multiplexed LED Output Logic 
    // SW[0] = 0: Show lower 16 bits (16'h000F)
    // SW[0] = 1: Show upper 16 bits (16'h0000) 
    assign led = sw[0] ? final_result[31:16] : final_result[15:0];

endmodule