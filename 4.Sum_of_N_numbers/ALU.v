`timescale 1ns / 1ps

module ALU(
    input  [31:0] A,
    input  [31:0] B,
    input  [4:0]  ALUControl,
    output reg [31:0] Result,
    output        Zero
);

    parameter ADD   = 5'b00001;
    parameter SUB   = 5'b00010;
    parameter AND   = 5'b00011;
    parameter OR    = 5'b00100;
    parameter XOR   = 5'b00101;
    parameter NOR   = 5'b00110;
    parameter SL    = 5'b00111;
    parameter SRL   = 5'b01000;
    parameter SRA   = 5'b01001;
    parameter SLT   = 5'b01010;
    parameter SGT   = 5'b01011;
    parameter NOT   = 5'b01100;
    parameter INC_A = 5'b01101;
    parameter DEC_A = 5'b01110;
    parameter HAM   = 5'b01111;
    parameter LUI   = 5'b10000;

    wire [31:0] adder_sum;
    wire        adder_cout;
    reg  [31:0] adder_b_input;
    reg         adder_cin;

    ripple_carry_adder_32bit structural_adder (
        .A(A),
        .B(adder_b_input),
        .Cin(adder_cin),
        .Sum(adder_sum),
        .Cout(adder_cout)
    );

    function [5:0] hamming_weight (input [31:0] data);
        integer i;
        reg [5:0] count;
        begin
            count = 0;
            for (i = 0; i < 32; i = i + 1) begin
                if (data[i] == 1'b1) begin
                    count = count + 1;
                end
            end
            hamming_weight = count;
        end
    endfunction

    always @(*) begin
        adder_b_input = B;
        adder_cin = 1'b0;
        
        case (ALUControl)
            ADD: begin
                adder_b_input = B;
                adder_cin = 1'b0;
                Result = adder_sum;
            end
            SUB: begin
                adder_b_input = ~B;
                adder_cin = 1'b1;
                Result = adder_sum;
            end
            INC_A: begin
                adder_b_input = 32'd0;
                adder_cin = 1'b1;
                Result = adder_sum;
            end
            DEC_A: begin
                adder_b_input = 32'hFFFFFFFF;
                adder_cin = 1'b0;
                Result = adder_sum;
            end
            AND:     Result = A & B; 
            OR:      Result = A | B; 
            XOR:     Result = A ^ B; 
            NOR:     Result = ~(A | B); 
            NOT:     Result = ~B;
            SL:      Result = A << B[4:0]; 
            SRL:     Result = A >> B[4:0]; 
            SRA:     Result = $signed(A) >>> B[4:0]; 
            SLT:     Result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0; 
            SGT:     Result = ($signed(A) > $signed(B)) ? 32'd1 : 32'd0; 
            HAM:     Result = hamming_weight(A^B);
            LUI:     Result = B << 16; 
            default: Result = 32'hxxxxxxxx;
        endcase
    end

    assign Zero = (Result == 32'b0);

endmodule
