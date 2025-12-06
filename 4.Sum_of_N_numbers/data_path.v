`timescale 1ns / 1ps

module datapath (
    input         clk,
    input         reset,
    input  [4:0]  aluOp,
    input  [2:0]  brOp,
    input         aluSrc,
    input         regAluOut,
    input         rdMem,
    input         wrMem,
    input         wrReg,
    input         mToReg,
    input         immSel,
    input         isCmov,
    input  [31:0] instruction,
    input  [31:0] MemReadData,
    output [31:0] MemWriteData,
    output [31:0] MemAddress,
    output reg    take_branch,
    output [31:0] immSelOut_from_dp,
    output [31:0] display_data_out,
    input         is_halted
);

    wire [4:0] Addr_rs = instruction[25:21]; 
    wire [4:0] Addr_rt = instruction[20:16];
    wire [4:0] Addr_rd = instruction[15:11]; 
    wire [4:0] func    = instruction[4:0];   
    wire [15:0] Imm16  = instruction[15:0];
    wire [25:0] Imm26  = instruction[25:0];  

    wire [31:0] ReadData1, ReadData2, WriteRegData;
    wire [4:0]  Addr_Write;
    
    wire [4:0] ReadAddr1_muxed = is_halted ? 5'b00010 : Addr_rs; 
    
    register_file rf (
        .clk(clk),
        .reset(reset),
        .RegWrite(wrReg),
        .ReadAddr1(ReadAddr1_muxed),
        .ReadAddr2(Addr_rt),
        .WriteAddr(Addr_Write),
        .WriteData(WriteRegData),
        .ReadData1(ReadData1),
        .ReadData2(ReadData2)
    );
    
    assign display_data_out = ReadData1;
    assign MemWriteData = ReadData2; 

    wire [31:0] SignExtImm16 = {{16{Imm16[15]}}, Imm16};
    wire [31:0] J_Imm        = {Imm26, 2'b00};
    wire [31:0] immSelOut;
    
    assign immSelOut = immSel ? J_Imm : SignExtImm16; 
    assign immSelOut_from_dp = immSelOut;

    wire [31:0] ALU_Input_A;
    wire [31:0] ALU_Input_B;
    wire [31:0] ALU_Result;
    wire        ALU_Zero;

    wire        cmov_condition = $signed(ReadData1) < $signed(ReadData2);
    wire [31:0] cmov_result = cmov_condition ? ReadData1 : ReadData2; 
    
    assign ALU_Input_A = ReadData1;
    assign ALU_Input_B = aluSrc ? ReadData2 : immSelOut; 

    ALU alu (
        .A(ALU_Input_A),
        .B(ALU_Input_B),
        .ALUControl(aluOp),
        .Result(ALU_Result),
        .Zero(ALU_Zero)
    );
    
    assign MemAddress = ALU_Result;
    
    wire rs_is_zero = (ReadData1 == 32'b0);
    wire rs_is_minus = ReadData1[31];
    wire rs_is_plus = ~rs_is_minus && ~rs_is_zero; 
    
    always @(*) begin
        case(brOp)
            3'b000: take_branch = 1'b1;
            3'b001: take_branch = rs_is_minus;
            3'b010: take_branch = rs_is_plus;
            3'b011: take_branch = rs_is_zero;
            default: take_branch = 1'b0; 
        endcase
    end
    
    assign Addr_Write = regAluOut ? Addr_rd : Addr_rt; 
    
    assign WriteRegData = mToReg ? MemReadData : 
                          isCmov ? cmov_result : 
                          ALU_Result; 
endmodule
