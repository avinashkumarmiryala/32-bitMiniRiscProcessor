`timescale 1ns / 1ps

module ALU(
    input  [31:0] A,          // 32-bit operand A
    input  [31:0] B,          // 32-bit operand B
    input  [4:0]  ALUControl, // 5-bit control signal to select the operation
    output reg [31:0] Result, // 32-bit result of the operation
    output        Zero        // Zero flag, high if the result is 0
);

    // Operation control codes 
    parameter ADD   = 5'b00001;
    parameter SUB   = 5'b00010;
    parameter AND   = 5'b00011;
    parameter OR    = 5'b00100;
    parameter XOR   = 5'b00101;
    parameter NOR   = 5'b00110;
    parameter SL    = 5'b00111; // Shift Left
    parameter SRL   = 5'b01000; // Shift Right Logical
    parameter SRA   = 5'b01001; // Shift Right Arithmetic
    parameter SLT   = 5'b01010;
    parameter SGT   = 5'b01011;
    parameter NOT   = 5'b01100;
    parameter INC_A = 5'b01101;
    parameter DEC_A = 5'b01110;
    parameter HAM   = 5'b01111;
    parameter LUI   = 5'b10000; 

    // Internal signals for controlling the structural adder 
    wire [31:0] adder_sum;
    wire        adder_cout;
    reg  [31:0] adder_b_input;
    reg         adder_cin;

    // Instantiate the 32-bit adder 
    ripple_carry_adder_32bit structural_adder (
        .A(A),
        .B(adder_b_input),
        .Cin(adder_cin),
        .Sum(adder_sum),
        .Cout(adder_cout)
    );
    integer i;
    reg [5:0] count;

    // Main control logic
    always @(*) begin
        // Default assignments to prevent latches
        adder_b_input = B;
        adder_cin = 1'b0;
        
        case (ALUControl)
            // STRUCTURAL ARITHMETIC INSTRUCTIONS 
            ADD: begin
                adder_b_input = B;
                adder_cin = 1'b0;
                Result = adder_sum; // Result = A + B 
            end
            SUB: begin
                adder_b_input = ~B;
                adder_cin = 1'b1;   // Cin = 1 for two's complement 
                Result = adder_sum; // Result = A + (~B + 1) => A - B
            end
            INC_A: begin
                adder_b_input = 32'd0;
                adder_cin = 1'b1;
                Result = adder_sum; // Result = A + 0 + 1 => A + 1 
            end
            DEC_A: begin
                adder_b_input = 32'hFFFFFFFF; // -1
                adder_cin = 1'b0;
                Result = adder_sum; // Result = A + (-1) => A - 1 
            end

            //  BEHAVIORAL LOGICAL INSTRUCTIONS 
            AND:     Result = A & B; 
            OR:      Result = A | B; 
            XOR:     Result = A ^ B; 
            NOR:     Result = ~(A | B); 
            NOT:     Result = ~B; 

            // OTHER INSTRUCTIONS (BEHAVIORAL) 
            // Shift amount is taken from B
            SL:      Result = A << B; 
            SRL:     Result = A >> B; 
            SRA:     Result = $signed(A) >>> B; 
            SLT:     Result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0; 
            SGT:     Result = ($signed(A) > $signed(B)) ? 32'd1 : 32'd0; 
            HAM:     
            begin
            count = 0;
            for (i = 0; i < 32; i = i + 1) begin
                if (B[i] == 1'b1) begin
                    count = count + 1;
                end
            end
            Result = count;
        end
            
            // LUI: Load upper immediate. Result = B << 16
            // The 'B' input will be the sign-extended immediate.
            LUI:     Result = B << 16; 

            default: Result = 32'hxxxxxxxx;
        endcase
    end

    // Assign the Zero flag
    assign Zero = (Result == 32'b0);

endmodule