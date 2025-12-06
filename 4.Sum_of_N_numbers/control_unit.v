`timescale 1ns / 1ps

module control_unit (
    input  [5:0] Opcode,
    input  [4:0] func,
    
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
        aluOp     = 5'b00000;
        brOp      = 3'b100;
        aluSrc    = 1'b0;
        regAluOut = 1'bX;
        rdMem     = 1'b0;
        wrMem     = 1'b0;
        wrReg     = 1'b0;
        mToReg    = 1'bX;
        immSel    = 1'bX;
        isCmov    = 1'b0;
        
        case (Opcode)
            OP_RTYPE: begin
                aluSrc    = 1'b1;
                regAluOut = 1'b1;
                wrReg     = 1'b1;
                mToReg    = 1'b0;
                
                case (func)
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
            
            OP_ADDI, OP_SUBI, OP_ANDI, OP_ORI, OP_XORI, OP_NORI,
            OP_SLI, OP_SRLI, OP_SRAI, OP_SLTI, OP_SGTI: begin
                aluSrc    = 1'b0;
                regAluOut = 1'b0;
                wrReg     = 1'b1;
                mToReg    = 1'b0;
                immSel    = 1'b0;
                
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
            
            OP_NOTI, OP_INCI, OP_DECI, OP_HAMI: begin
                aluSrc    = 1'b0;
                regAluOut = 1'b0;
                wrReg     = 1'b1;
                mToReg    = 1'b0;
                immSel    = 1'b0;
                if (Opcode == OP_NOTI) aluOp = ALU_NOT;
                if (Opcode == OP_INCI) aluOp = ALU_INC;
                if (Opcode == OP_DECI) aluOp = ALU_DEC;
                if (Opcode == OP_HAMI) aluOp = ALU_HAM;
            end

            OP_LUI: begin
                aluOp     = ALU_LUI;
                aluSrc    = 1'b0;
                regAluOut = 1'b0;
                wrReg     = 1'b1;
                mToReg    = 1'b0;
                immSel    = 1'b0;
            end
            OP_LD: begin
                aluOp     = ALU_ADD;
                aluSrc    = 1'b0;
                regAluOut = 1'b0;
                rdMem     = 1'b1;
                wrReg     = 1'b1;
                mToReg    = 1'b1;
                immSel    = 1'b0;
            end
            OP_ST: begin
                aluOp     = ALU_ADD;
                aluSrc    = 1'b0;
                wrMem     = 1'b1;
                immSel    = 1'b0;
            end
            
            OP_MOVE: begin
                aluOp     = ALU_ADD;
                aluSrc    = 1'b0;
                regAluOut = 1'b1;
                wrReg     = 1'b1;
                mToReg    = 1'b0;
                immSel    = 1'b0;
            end
            OP_CMOV: begin
                aluOp     = ALU_ADD;
                aluSrc    = 1'b1;
                regAluOut = 1'b1;
                wrReg     = 1'b1;
                mToReg    = 1'b0;
                isCmov    = 1'b1;
            end
            
            OP_BR: begin
                aluOp     = ALU_ADD;
                brOp      = 3'b000;
                immSel    = 1'b1;
            end
            OP_BMI: begin
                aluOp     = ALU_ADD;
                brOp      = 3'b001;
                immSel    = 1'b0;
            end
            OP_BPL: begin
                aluOp     = ALU_ADD;
                brOp      = 3'b010;
                immSel    = 1'b0;
            end
            OP_BZ: begin
                aluOp     = ALU_ADD;
                brOp      = 3'b011;
                immSel    = 1'b0;
            end

            OP_HALT, OP_NOP, OP_CALL: begin
            end

            default: ;
        endcase
    end
endmodule
