`timescale 1ns / 1ps

module processor (
    input         clk,
    input         reset,
    output [31:0] display_data_out, // Data for LEDs
    output        is_halted_out     // Signal to top module
);

    // FSM States
    localparam STATE_IDLE = 2'b00;
    localparam STATE_RUN  = 2'b01;
    localparam STATE_MEM_WAIT = 2'b10; // New state for memory stall
    reg [1:0] processor_state;
    
    // Datapath Wires 
    wire [31:0] instruction;
    wire [31:0] MemReadData, MemWriteData, MemAddress;
    wire        take_branch;
    wire [31:0] PC_plus_4, PC_Next;
    
    // Control Signals 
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

    // ----- STALL LOGIC -----
    wire is_halt_instr = (Opcode == 6'b100100) && (processor_state == STATE_RUN); // OP_HALT
    wire is_load_instr = (Opcode == 6'b010001) && (processor_state == STATE_RUN); // OP_LD

    // FSM to control stalling
    always @(posedge clk) begin
        if (reset)
            processor_state <= STATE_RUN;
        else begin
            case (processor_state)
                STATE_RUN: begin
                    if (is_halt_instr)
                        processor_state <= STATE_IDLE;
                    else if (is_load_instr)
                        processor_state <= STATE_MEM_WAIT; // Go to wait state
                    // else, stay in STATE_RUN
                end
                
                STATE_MEM_WAIT: begin
                    // We have waited one cycle for memory.
                    processor_state <= STATE_RUN; // Go back to running
                end
                
                STATE_IDLE: begin
                    // Stay in IDLE until reset
                end
            endcase
        end
    end
    
    assign is_halted_out = (processor_state == STATE_IDLE);

    // PC Enable: Freeze the PC when we are in the MEM_WAIT state.
    wire PC_Enable = (processor_state == STATE_RUN) && !is_halt_instr;
    
    // We must register the write signals from the LD instruction
    // to be used in the *next* cycle (MEM_WAIT).
    reg        reg_wrReg_d;
    reg        reg_mToReg_d;
    wire [4:0] Addr_Write_from_dp; // Get write address from datapath
    reg [4:0]  reg_WriteAddr_d;

    always @(posedge clk) begin
        if (reset) begin
            reg_wrReg_d <= 1'b0;
            reg_mToReg_d <= 1'b0;
            reg_WriteAddr_d <= 5'b0;
        end else if (is_load_instr) begin
            // We are in STATE_RUN and see a LD. Latch its write signals.
            reg_wrReg_d <= wrReg_cu; // Latch the 1
            reg_mToReg_d <= mToReg;   // Latch the 1
            reg_WriteAddr_d <= Addr_Write_from_dp; // Latch the destination (rt)
        end else begin
            // We are not stalling, so don't carry over any writes.
            reg_wrReg_d <= 1'b0;
            reg_mToReg_d <= 1'b0;
        end
    end

    // Final Control Signals
    // wrMem: Only write to memory in the RUN state (for ST)
    wire wrMem_final = wrMem_cu && (processor_state == STATE_RUN);
    
    // wrReg: Write either in RUN state (for non-LD) or in MEM_WAIT (for LD)
    wire wrReg_final = ((wrReg_cu && (processor_state == STATE_RUN) && !is_load_instr)) || 
                       (reg_wrReg_d && (processor_state == STATE_MEM_WAIT));
                       
    // mToReg: Use the latched signal during the wait state
    wire mToReg_final = (processor_state == STATE_MEM_WAIT) ? reg_mToReg_d : mToReg;
    
    // Addr_Write: Use the latched address during the wait state
    wire [4:0] Addr_Write_final = (processor_state == STATE_MEM_WAIT) ? reg_WriteAddr_d : Addr_Write_from_dp;

    // PC Register 
    reg [31:0] PC;
    
    always @(posedge clk) begin
        if (reset)
            PC <= 32'h00000000;
        else if (PC_Enable) // Only enable when not halted or stalling
            PC <= PC_Next; 
    end
    
    assign PC_plus_4 = PC + 32'd4; 
    
    wire [31:0] BranchTarget_I = PC_plus_4 + (immSelOut << 2);
    wire [31:0] BranchTarget_J = immSelOut;
    wire [31:0] BranchTarget = immSel ? BranchTarget_J : BranchTarget_I;
    
    assign PC_Next = take_branch ? BranchTarget : PC_plus_4; 
    
    // Control Unit
    CU2 control_unit (
        .Opcode(Opcode), .func(func), .aluOp(aluOp), .brOp(brOp),
        .aluSrc(aluSrc), .regAluOut(regAluOut), .rdMem(rdMem),
        .wrMem(wrMem_cu), .wrReg(wrReg_cu), .mToReg(mToReg),
        .immSel(immSel), .isCmov(isCmov)
    ); 
    
    // Datapath
    datapath dp (
        .clk(clk), .reset(reset), .aluOp(aluOp), .brOp(brOp),
        .aluSrc(aluSrc), .regAluOut(regAluOut), .rdMem(rdMem),
        .wrMem(wrMem_final),      // Use final stalled signal
        .wrReg(wrReg_final),      // Use final stalled signal
        .mToReg(mToReg_final),    // Use final stalled signal
        .immSel(immSel), .isCmov(isCmov), .instruction(instruction),
        .MemReadData(MemReadData), .MemWriteData(MemWriteData),
        .MemAddress(MemAddress), 
        .take_branch(take_branch),
        .immSelOut_from_dp(immSelOut), 
        .display_data_out(display_data_out), 
        .is_halted(is_halted_out),
        .Addr_Write_final(Addr_Write_final),   // Send final stalled addr
        .Addr_Write_out(Addr_Write_from_dp)  // Get current addr
    ); 
    
    // Instruction Memory
    instr_memory inst_mem (
        .clk(clk),
        .ReadAddress(PC),
        .Instruction(instruction)
    ); 
    
    // Data Memory
    data_memory data_mem (
        .clk(clk),
        .MemWrite(wrMem_final),
        .Address(MemAddress),
        .WriteData(MemWriteData),
        .ReadData(MemReadData)
    ); 
endmodule