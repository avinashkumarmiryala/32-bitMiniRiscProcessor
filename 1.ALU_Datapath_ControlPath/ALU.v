`timescale 1ns / 1ps


module ALU(input [31:0] in1,input [31:0] in2,input [3:0] opcode,output reg [31:0] out);
reg msb;

wire cout_add,cout_sub,cout_dec,cout_inc;
wire [31:0] add_out,sub_out,inc_out,dec_out,shift_left_out,srl_out,sr_out,ham_out,lui_out;

cla_32bit_rca cla32_bit_inst(in1,in2,add_out,cout_add,1'b0);
full_sub32bit full_sub32bit_inst(in1,in2,sub_out,cout_sub,1'b1);

left_barrel_shifter_32 sl_inst(in1,in2,shift_left_out);             //SL
right_logical_barrel_shifter_32 srl_inst(in1,in2,srl_out);          //SRl
right_arithmetic_barrel_shifter_32 sr_inst(in1,in2,sr_out);         //SR

cla_32bit_rca inc_inst(in1,32'd1,inc_out,cout_inc,1'b0);            //INC
full_sub32bit dec_inst(in1,32'd1,dec_out,cout_dec,1'b1);            //DEC

ham_32bit ham_inst(in1,ham_out);                                    //HAM

always@(*)
begin
    case(opcode)
        4'b0000: out = add_out;                 //ADD
        4'b0001: out = sub_out;                 //SUB
        4'b0010: out = in1 & in2;               //AND 
        4'b0011: out = in1 | in2;               //OR 
        4'b0100: out = in1 ^ in2;               //XOR 
        4'b0101: out = ~(in1 | in2);            //NOR 
        4'b0110: out = ~in1;                    // NOT         //in2 is don't care

        4'b0111: out = shift_left_out;          //SL
        
        4'b1000: out = srl_out;                 //SRL
        
        4'b1001: out = sr_out;                  //SR
        
        4'b1010: out = inc_out;                 //INC           //in2 is don't care
        4'b1011: out = dec_out;                 //DEC           //in2 is don't care
        
        4'b1100: out = (sub_out[31]==1) ? 32'd1 : 32'd0;  //SLT
        4'b1101: out = (sub_out[31]==0) ? 32'd1 : 32'd0;  //SGT
        4'b1110: out = {in1[15:0],16'd0};
        4'b1111: out = ham_out;
        
        default: out = 32'd0;
        
        
    endcase
    
end
endmodule
