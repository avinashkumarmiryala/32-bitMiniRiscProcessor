`timescale 1ns / 1ps

//M Avinash Kumar 23CS10045
//R Harsha Vardhan 23CS10056



module rf_alu(
    input clk,
    input rst,
    input active,          //  push button to execute instruction
    input [15:0] ins,
    output reg [15:0] led
);

wire [3:0] src1, src2, dest;
wire [2:0] op;
reg [3:0] opcode;
wire [31:0] outData, src1out, src2out;
reg wrReg;

// Decode instruction
assign sw   = ins[15];
assign op   = ins[14:12];
assign dest = ins[11:8];
assign src1 = ins[7:4];
assign src2 = ins[3:0];

always @(*) begin
    case(op)
        3'b000: opcode = 4'b0000;
        3'b001: opcode = 4'b0001;
        3'b010: opcode = 4'b0010;
        3'b011: opcode = 4'b0011;
        3'b100: opcode = 4'b0100;
        3'b101: opcode = 4'b0111;
        3'b110: opcode = 4'b1000;
        3'b111: opcode = 4'b1100;
        default: opcode = 4'b0000;
    endcase
end

// Instantiate ALU and register file
regfile REG (
    .clk(clk),
    .wrReg(wrReg),
    .destin(outData),
    .src1(src1),
    .src2(src2),
    .dest(dest),
    .src1out(src1out),
    .src2out(src2out),
    .rst(rst)
);

ALU alu(src1out, src2out, opcode, outData);

// Button edge detection 
reg active_prev;
wire execute_pulse;

always @(posedge clk or posedge rst) begin
    if (rst)
        active_prev <= 1'b0;
    else
        active_prev <= active;
end

assign execute_pulse = active & ~active_prev;  // one-cycle pulse on rising edge

//  Write enable logic 
always @(posedge clk or posedge rst)
begin
    if (rst)
        wrReg <= 1'b0;
    else
        wrReg <= execute_pulse;  //  execute only on button press
end

//  LED display logic 
always @(posedge clk) begin
    if (active)
        led <= sw ? outData[31:16] : outData[15:0];
end

endmodule


