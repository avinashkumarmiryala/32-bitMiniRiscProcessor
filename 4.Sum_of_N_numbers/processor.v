`timescale 1ns / 1ps

module processor (
    input         clk,
    input         reset,
    output [31:0] display_data_out,
    output        is_halted_out
);

    localparam STATE_IDLE = 1'b0;
    localparam STATE_RUN  = 1'b1;
    reg processor_state;
    
    wire [31:0] instruction;
    wire [31:0] MemReadData, MemWriteData, MemAddress;
    wire        take_branch;
    wire [31:0] PC_plus_4, PC_Next;
    
    wire [5:0]  Opcode = instruction[31:26];
    wire [4:0]  func   = instruction[4:0];  
    
    wire [4:0]  aluOp;
    wire [2:0]  brOp;
    wire        aluSrc;
    wire        regAluOut;
    wire        rdMem;
    wire        wrMem_cu;
    wire        wrReg_cu;
    wire        mToReg;
    wire        immSel;
    wire        isCmov;
    wire [31:0] immSelOut;

    wire is_halt_instr = (Opcode == 6'b100100);
    
    always @(posedge clk) begin
        if (reset)
            processor_state <= STATE_RUN;
        else if (is_halt_instr)
            processor_state <= STATE_IDLE;
    end
    
    assign is_halted_out = (processor_state == STATE_IDLE);

    wire PC_Enable = (processor_state == STATE_RUN) && !is_halt_instr; 
    wire wrMem = wrMem_cu && (processor_state == STATE_RUN);
    wire wrReg = wrReg_cu && (processor_state == STATE_RUN);
    
    reg [31:0] PC;
    
    always @(posedge clk) begin
        if (reset)
            PC <= 32'h00000000;
        else if (PC_Enable)
            PC <= PC_Next; 
    end
    
    assign PC_plus_4 = PC + 32'd4; 
    
    wire [31:0] BranchTarget_I = PC_plus_4 + (immSelOut << 2);
    wire [31:0] BranchTarget_J = immSelOut;
    wire [31:0] BranchTarget = immSel ? BranchTarget_J : BranchTarget_I;
    assign PC_Next = take_branch ? BranchTarget : PC_plus_4; 
    
    control_unit control_unit (
        .Opcode(Opcode), .func(func), .aluOp(aluOp), .brOp(brOp),
        .aluSrc(aluSrc), .regAluOut(regAluOut), .rdMem(rdMem),
        .wrMem(wrMem_cu), .wrReg(wrReg_cu), .mToReg(mToReg),
        .immSel(immSel), .isCmov(isCmov)
    ); 
    
    datapath dp (
        .clk(clk), .reset(reset), .aluOp(aluOp), .brOp(brOp),
        .aluSrc(aluSrc), .regAluOut(regAluOut), .rdMem(rdMem),
        .wrMem(wrMem), .wrReg(wrReg), .mToReg(mToReg),
        .immSel(immSel), .isCmov(isCmov), .instruction(instruction),
        .MemReadData(MemReadData), .MemWriteData(MemWriteData),
        .MemAddress(MemAddress), 
        .take_branch(take_branch),
        .immSelOut_from_dp(immSelOut),
        .display_data_out(display_data_out), 
        .is_halted(is_halted_out)
    ); 
    
    instr_memory inst_mem (
        .clk(clk),
        .ReadAddress(PC),
        .Instruction(instruction)
    ); 
    
    data_memory data_mem (
        .clk(clk),
        .MemWrite(wrMem),
        .Address(MemAddress),
        .WriteData(MemWriteData),
        .ReadData(MemReadData)
    ); 
endmodule
