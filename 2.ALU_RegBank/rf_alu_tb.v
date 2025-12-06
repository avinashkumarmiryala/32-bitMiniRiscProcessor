
//M Avinash Kumar 23CS10045
//R Harsha Vardhan 23CS10056

`timescale 1ns / 1ps
module tb_rf_alu;
    reg clk, rst;
    reg active;              // push button
    reg [15:0] ins;
    wire [15:0] led;

    rf_alu DUT (
        .clk(clk),
        .rst(rst),
        .active(active),
        .ins(ins),
        .led(led)
    );

    // Clock generation: 10ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Stimulus
    initial begin
        $display("Starting simulation...");
        rst = 1;
        active = 0;
        ins = 16'b0;
        #20 rst = 0;   // release reset
        #20;

        // Each instruction:
        //   Load instruction
        //   Press button for 20 ns (2 clock cycles)
        //   Display LED WHILE button is pressed
        //   Then release button

        // ADD R3 = R1 + R2
        ins = 16'b0_000_0011_0001_0010;
        #5  active = 1;  // press button before clock edge
        #10;             // hold for 1 clock
        $display("ADD: LED=%h, wrReg=%b", led, DUT.wrReg);
        #10 active = 0;  // release
        #30;

        // SUB R4 = R3 - R1
        ins = 16'b0_001_0100_0011_0001;
        #5  active = 1;
        #10;
        $display("SUB: LED=%h, wrReg=%b", led, DUT.wrReg);
        #10 active = 0;
        #30;

        // AND R5 = R2 & R3
        ins = 16'b0_010_0101_0010_0011;
        #5  active = 1;
        #10;
        $display("AND: LED=%h, wrReg=%b", led, DUT.wrReg);
        #10 active = 0;
        #30;

        // OR R6 = R1 | R2
        ins = 16'b0_011_0110_0001_0010;
        #5  active = 1;
        #10;
        $display("OR: LED=%h, wrReg=%b", led, DUT.wrReg);
        #10 active = 0;
        #30;
        
        // XOR R7 = R1 ^ R2
        ins = 16'b0_100_0111_0001_0010;
        #5  active = 1;
        #10;
        $display("XOR: LED=%h, wrReg=%b", led, DUT.wrReg);
        #10 active = 0;
        #30;

        // SL R8 = R4 << R1
        ins = 16'b0_101_1000_0100_0001;
        #5  active = 1;
        #10;
        $display("SL: LED=%h, wrReg=%b", led, DUT.wrReg);
        #10 active = 0;
        #30;

        // SRL R9 = R2 >> R3
        ins = 16'b0_110_1001_0010_0011;
        #5  active = 1;
        #10;
        $display("SRL: LED=%h, wrReg=%b", led, DUT.wrReg);
        #10 active = 0;
        #30;

        // SLT R10 = SLT R1 , R2
        ins = 16'b0_111_1010_0001_0010;
        #5  active = 1;
        #10;
        $display("SLT: LED=%h, wrReg=%b", led, DUT.wrReg);
        #10 active = 0;
        #30;

        // Check register contents
        $display("\n Register contents ");
        $display("R1=%0d  R2=%0d  R3=%0d  R4=%0d  R5=%0d  R6=%0d  R7=%0d  R8=%0d  R9=%0d  R10=%0d",
                 DUT.REG.registerFile[1],
                 DUT.REG.registerFile[2],
                 DUT.REG.registerFile[3],
                 DUT.REG.registerFile[4],
                 DUT.REG.registerFile[5],
                 DUT.REG.registerFile[6],
                 DUT.REG.registerFile[7],
                 DUT.REG.registerFile[8],
                 DUT.REG.registerFile[9],
                 DUT.REG.registerFile[10]);

        $finish;
    end
endmodule

