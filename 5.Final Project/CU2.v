`timescale 1ns / 1ps

// Control Unit for the RISC Processor
// This version includes SAFE DEFAULTS to prevent latches and "sticky" signals.
module CU2 (
    input  [5:0] Opcode, // Instruction[31:26]
    input  [4:0] func,   // Instruction[4:0]
    
    // Control Signals
    output reg [4:0] aluOp,
    output reg [2:0] brOp,      
    output reg       aluSrc,    
    output reg       regAluOut, 
    output reg       rdMem,     
    output reg       wrMem,     
    output reg       wrReg,     
    output reg       mToReg,    
    output reg       immSel,    
    output reg       isCmov     
);

    // ALU Opcodes 
    localparam ALU_ADD = 5'b00001;
    localparam ALU_SUB = 5'b00010;
    localparam ALU_AND = 5'b00011;
    localparam ALU_OR  = 5'b00100;
    localparam ALU_XOR = 5'b00101;
    localparam ALU_NOR = 5'b00110;
    localparam ALU_SL  = 5'b00111;
    localparam ALU_SRL = 5'b01000;
    localparam ALU_SRA = 5'b01001;
    localparam ALU_SLT = 5'b01010;
    localparam ALU_SGT = 5'b01011;
    localparam ALU_NOT = 5'b01100;
    localparam ALU_INC = 5'b01101;
    localparam ALU_DEC = 5'b01110;
    localparam ALU_HAM = 5'b01111;
    localparam ALU_LUI = 5'b10000;

    // Instruction Opcodes 
    localparam OP_RTYPE = 6'b000000; 
    localparam OP_ADDI  = 6'b000001; 
    localparam OP_SUBI  = 6'b000010; 
    localparam OP_ANDI  = 6'b000011; 
    localparam OP_ORI   = 6'b000100; 
    localparam OP_XORI  = 6'b000101; 
    localparam OP_NORI  = 6'b000110; 
    localparam OP_SLI   = 6'b000111; 
    localparam OP_SRLI  = 6'b001000; 
    localparam OP_SRAI  = 6'b001001; 
    localparam OP_SLTI  = 6'b001010; 
    localparam OP_SGTI  = 6'b001011; 
    localparam OP_NOTI  = 6'b001100; 
    localparam OP_INCI  = 6'b001101; 
    localparam OP_DECI  = 6'b001110; 
    localparam OP_HAMI  = 6'b001111; 
    localparam OP_LUI   = 6'b010000; 
    localparam OP_LD    = 6'b010001; 
    localparam OP_ST    = 6'b010010; 
    localparam OP_MOVE  = 6'b010100; 
    localparam OP_CMOV  = 6'b010101; 
    localparam OP_BR    = 6'b100000; 
    localparam OP_BMI   = 6'b100001; 
    localparam OP_BPL   = 6'b100010; 
    localparam OP_BZ    = 6'b100011; 
    localparam OP_HALT  = 6'b100100; 
    localparam OP_NOP   = 6'b100101; 
    localparam OP_CALL  = 6'b100110; 
    
    // R-Type Func Codes 
    localparam FUNC_ADD = 5'b00001;
    localparam FUNC_SUB = 5'b00010;
    localparam FUNC_AND = 5'b00011;
    localparam FUNC_OR  = 5'b00100;
    localparam FUNC_XOR = 5'b00101;
    localparam FUNC_NOR = 5'b00110;
    localparam FUNC_SL  = 5'b00111;
    localparam FUNC_SRL = 5'b01000;
    localparam FUNC_SRA = 5'b01001;
    localparam FUNC_SLT = 5'b01010;
    localparam FUNC_SGT = 5'b01011;
    localparam FUNC_NOT = 5'b01100;
    localparam FUNC_INC = 5'b01101;
    localparam FUNC_DEC = 5'b01110;
    localparam FUNC_HAM = 5'b01111;
    
    always @(*) begin
        // SET SAFE DEFAULTS to prevent latches and X values
        aluOp     = ALU_ADD; // Default to ADD (was 5'b0)
        brOp      = 3'b100;  // Not a branch 
        aluSrc    = 1'b0;    // Default to immediate 
        regAluOut = 1'b0;    // Default to rt (was 1'bX)
        rdMem     = 1'b0;    // Don't read memory 
        wrMem     = 1'b0;    // Don't write memory 
        wrReg     = 1'b0;    // Don't write to register 
        mToReg    = 1'b0;    // Default to ALUOut (was 1'bX)
        immSel    = 1'b0;    // Default to 16-bit (was 1'bX)
        isCmov    = 1'b0;    // Not CMOV 
        
        case (Opcode)
            OP_RTYPE: begin // R-Type instructions 
                aluSrc    = 1'b1;     // Select rt 
                regAluOut = 1'b1;     // Dest is rd 
                wrReg     = 1'b1;     // Write result 
                mToReg    = 1'b0;     // Select ALUOut 
                
                case (func) // Decode R-Type func code 
                    FUNC_ADD: aluOp = ALU_ADD;
                    FUNC_SUB: aluOp = ALU_SUB;
                    FUNC_AND: aluOp = ALU_AND;
                    FUNC_OR:  aluOp = ALU_OR;
                    FUNC_XOR: aluOp = ALU_XOR;
                    FUNC_NOR: aluOp = ALU_NOR;
                    FUNC_SL:  aluOp = ALU_SL;
                    FUNC_SRL: aluOp = ALU_SRL;
                    FUNC_SRA: aluOp = ALU_SRA;
                    FUNC_SLT: aluOp = ALU_SLT;
                    FUNC_SGT: aluOp = ALU_SGT;
                    FUNC_NOT: aluOp = ALU_NOT;
                    FUNC_INC: aluOp = ALU_INC;
                    FUNC_DEC: aluOp = ALU_DEC;
                    FUNC_HAM: aluOp = ALU_HAM;
                    default:  ; 
                endcase
            end
            
            // I-Type Instructions 
            OP_ADDI, OP_SUBI, OP_ANDI, OP_ORI, OP_XORI, OP_NORI,
            OP_SLI, OP_SRLI, OP_SRAI, OP_SLTI, OP_SGTI: begin
                aluSrc    = 1'b0;     // Select imm 
                regAluOut = 1'b0;     // Dest is rt 
                wrReg     = 1'b1;     // Write result 
                mToReg    = 1'b0;     // Select ALUOut 
                immSel    = 1'b0;     // Sign-extend 16-bit 
                
                if (Opcode == OP_ADDI) aluOp = ALU_ADD;
                if (Opcode == OP_SUBI) aluOp = ALU_SUB;
                if (Opcode == OP_ANDI) aluOp = ALU_AND;
                if (Opcode == OP_ORI)  aluOp = ALU_OR;
                if (Opcode == OP_XORI) aluOp = ALU_XOR;
                if (Opcode == OP_NORI) aluOp = ALU_NOR;
                if (Opcode == OP_SLI)  aluOp = ALU_SL;
                if (Opcode == OP_SRLI) aluOp = ALU_SRL;
                if (Opcode == OP_SRAI) aluOp = ALU_SRA;
                if (Opcode == OP_SLTI) aluOp = ALU_SLT;
                if (Opcode == OP_SGTI) aluOp = ALU_SGT;
            end
            
            OP_NOTI, OP_INCI, OP_DECI, OP_HAMI: begin // I-Type, op on imm
                aluSrc    = 1'b0;     // Select imm 
                regAluOut = 1'b0;     // Dest is rt 
                wrReg     = 1'b1;     // Write result
                mToReg    = 1'b0;     // Select ALUOut 
                immSel    = 1'b0;     // Sign-extend 16-bit 
                if (Opcode == OP_NOTI) aluOp = ALU_NOT;
                if (Opcode == OP_INCI) aluOp = ALU_INC;
                if (Opcode == OP_DECI) aluOp = ALU_DEC;
                if (Opcode == OP_HAMI) aluOp = ALU_HAM;
            end

            // Load/Store
            OP_LUI: begin
                aluOp     = ALU_LUI;  // LUI op 
                aluSrc    = 1'b0;     // Select imm 
                regAluOut = 1'b0;     // Dest is rt 
                wrReg     = 1'b1;     // Write result 
                mToReg    = 1'b0;     // Select ALUOut 
                immSel    = 1'b0;     // Sign-extend 16-bit 
            end
            OP_LD: begin
                aluOp     = ALU_ADD;  // Add for address calc 
                aluSrc    = 1'b0;     // Select imm 
                regAluOut = 1'b0;     // Dest is rt 
                rdMem     = 1'b1;     // READ memory 
                wrReg     = 1'b1;     // Write result 
                mToReg    = 1'b1;     // Select MemData 
                immSel    = 1'b0;     // Sign-extend 16-bit 
            end
            OP_ST: begin
                aluOp     = ALU_ADD;  // Add for address calc 
                aluSrc    = 1'b0;     // Select imm 
                wrMem     = 1'b1;     // WRITE memory 
                immSel    = 1'b0;     // Sign-extend 16-bit 
            end
            
            // Custom MOVES (Fixed OP_MOVE)
            OP_MOVE: begin
                aluOp     = ALU_ADD;  // Implement as ADD rd, rs, R0 
                aluSrc    = 1'b1;     // FIX: Select rt (which should be R0)
                regAluOut = 1'b1;     // Dest is rd 
                wrReg     = 1'b1;     // Write result 
                mToReg    = 1'b0;     // Select ALUOut 
            end
            OP_CMOV: begin
                aluOp     = ALU_ADD;
                aluSrc    = 1'b1;     // Select rt 
                regAluOut = 1'b1;     // Dest is rd 
                wrReg     = 1'b1;     // Write result 
                mToReg    = 1'b0;     // Select ALUOut 
                isCmov    = 1'b1;     // Enable CMOV logic 
            end
            
            // Branches
            OP_BR: begin
                aluOp     = ALU_ADD;  // For address calc 
                brOp      = 3'b000;   // Unconditional 
                immSel    = 1'b1;     // J-Type immediate 
            end
            OP_BMI: begin
                aluOp     = ALU_ADD;  // For address calc 
                brOp      = 3'b001;   // Branch on Minus 
                immSel    = 1'b0;     // I-Type immediate 
            end
            OP_BPL: begin
                aluOp     = ALU_ADD;  // For address calc
                brOp      = 3'b010;   // Branch on Plus 
                immSel    = 1'b0;     // I-Type immediate 
            end
            OP_BZ: begin
                aluOp     = ALU_ADD;  // For address calc 
                brOp      = 3'b011;   // Branch on Zero 
                immSel    = 1'b0;     // I-Type immediate 
            end

            // Program Control
            OP_HALT, OP_NOP, OP_CALL: begin
                // All control signals are 0 (default)
            end

            default: ; // All signals are default (0)
        endcase
    end
endmodule