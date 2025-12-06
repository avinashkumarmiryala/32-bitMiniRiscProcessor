`timescale 1ns / 1ps

module datapath (
    input         clk,
    input         reset,
    
    // Control Signals from CU
    input  [4:0]  aluOp,
    input  [2:0]  brOp,
    input         aluSrc,
    input         regAluOut,
    input         rdMem,
    input         wrMem,         // Now comes from processor stall logic
    input         wrReg,         // Now comes from processor stall logic
    input         mToReg,        // Now comes from processor stall logic
    input         immSel,
    input         isCmov,
    
    // Instruction and Memory
    input  [31:0] instruction,
    input  [31:0] MemReadData,
    output [31:0] MemWriteData,
    output [31:0] MemAddress,
    
    // PC Logic
    output reg    take_branch,
    output [31:0] immSelOut_from_dp, 
    
    // Display Output
    output [31:0] display_data_out,
    input         is_halted,
    
    // New signals for stalling
    input  [4:0]  Addr_Write_final, // Final (stalled) write address
    output [4:0]  Addr_Write_out    // Current (unstalled) write address
);

    // Instruction Decoding 
    wire [4:0] Addr_rs = instruction[25:21]; 
    wire [4:0] Addr_rt = instruction[20:16];
    wire [4:0] Addr_rd = instruction[15:11]; 
    wire [4:0] func    = instruction[4:0];   
    wire [15:0] Imm16  = instruction[15:0];
    wire [25:0] Imm26  = instruction[25:0];  

    // Register File 
    wire [31:0] ReadData1, ReadData2, WriteRegData;
    
    wire [4:0] ReadAddr1_muxed = is_halted ? 5'b00010 : Addr_rs; 
    
    register_file rf (
        .clk(clk),
        .reset(reset),
        .RegWrite(wrReg), // Use the final signal from processor
        .ReadAddr1(ReadAddr1_muxed),
        .ReadAddr2(Addr_rt),
        .WriteAddr(Addr_Write_final), // Use the final signal from processor
        .WriteData(WriteRegData),
        .ReadData1(ReadData1),
        .ReadData2(ReadData2)
    );
    
    assign display_data_out = ReadData1;
    assign MemWriteData = ReadData2; 

    // Immediate Generation 
    wire [31:0] SignExtImm16 = {{16{Imm16[15]}}, Imm16};
    wire [31:0] J_Imm        = {Imm26, 2'b00};
    wire [31:0] immSelOut;
    
    assign immSelOut = immSel ? J_Imm : SignExtImm16; 
    assign immSelOut_from_dp = immSelOut; 

    // ALU 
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
    
    // Branch Comparator 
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
    
    // Write-Back Muxes 
    // This is the *current* write address. We output it to the processor.
    assign Addr_Write_out = regAluOut ? Addr_rd : Addr_rt; 
    
    // This MUX uses the final (stalled) mToReg signal
    assign WriteRegData = mToReg ? MemReadData : 
                          isCmov ? cmov_result : 
                          ALU_Result; 
endmodule