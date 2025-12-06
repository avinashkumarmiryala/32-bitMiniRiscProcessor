`timescale 1ns / 1ps

module ham_32bit(
    input [31:0] n,
    output [31:0] count
);

// Stage 1: Count bits in pairs (16 pairs, each producing 2-bit sums)
wire [1:0] stage1 [15:0];  // 16 pairs, each 2 bits wide

// Generate half adders for each pair
genvar i;
generate
    for (i = 0; i < 16; i = i + 1) begin : pair_adders
        halfadder ha(
            .in1(n[2*i]),
            .in2(n[2*i + 1]),
            .out(stage1[i][0]),
            .cout(stage1[i][1])
        );
    end
endgenerate

// Stage 2: Add pairs together using 4-bit CLA
wire [3:0] stage2 [7:0];   // 8 sums, each 4 bits wide

generate
    for (i = 0; i < 8; i = i + 1) begin : stage2_adders
        wire cout_temp;
        cla cla_inst(
            .in1({2'b00, stage1[2*i]}),
            .in2({2'b00, stage1[2*i+1]}),
            .cin(1'b0),
            .out(stage2[i]),
            .cout(cout_temp)
        );
    end
endgenerate

// Stage 3: Add stage2 pairs using 4-bit CLA
wire [3:0] stage3 [3:0];   // 4 sums, each 4 bits wide

generate
    for (i = 0; i < 4; i = i + 1) begin : stage3_adders
        wire cout_temp1;
        cla cla_inst(
            .in1(stage2[2*i]),
            .in2(stage2[2*i+1]),
            .cin(1'b0),
            .out(stage3[i]),
            .cout(cout_temp1)
        );
    end
endgenerate

// Stage 4: Add stage3 pairs using 8-bit CLA (since result can be > 15)
wire [7:0] stage4 [1:0];   // 2 sums, each 8 bits wide

generate
    for (i = 0; i < 2; i = i + 1) begin : stage4_adders
        wire cout_temp2;
        cla_8bit cla_inst(
            .in1({4'b0000, stage3[2*i]}),
            .in2({4'b0000, stage3[2*i+1]}),
            .cin(1'b0),
            .out(stage4[i]),
            .cout(cout_temp2)
        );
    end
endgenerate

// Stage 5: Final addition using 8-bit CLA
wire [7:0] final_result;
wire final_cout;
cla_8bit final_cla(
    .in1(stage4[0]),
    .in2(stage4[1]),
    .cin(1'b0),
    .out(final_result),
    .cout(final_cout)
);

assign count = {26'd0,final_result[5:0]};  // Take only 6 bits (max count is 32)

endmodule
