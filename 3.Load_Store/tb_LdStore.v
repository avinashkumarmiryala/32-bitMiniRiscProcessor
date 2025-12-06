module tb_LdStore();
    reg clk;
    reg rst;
    reg execute;
    reg [15:0] sw;
    wire [15:0] led;

    // Instantiate DUT
    LdStore uut (
        .sw(sw),
        .clk(clk),
        .rst(rst),
        .execute(execute),
        .led(led)
    );

    // Clock: 10ns period (100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // Test sequence
    initial begin
        $display("========================================");
        $display("Simple Memory System Test (Behavioral)");
        $display("========================================\n");

        // Initialize
        rst = 1;
        execute = 0;
        sw = 16'h0000;

        // hold reset for a few cycles so data_mem INIT runs
        repeat(10) @(posedge clk);
        rst = 0;

        $display("Waiting for BRAM initialization (DM.state -> READY = 2'b01) ...");
        wait(uut.DM.state == 2'b01);
        #10;
        $display("BRAM ready!\n");

        // Print initial register values (0..15)
        $display("Initial Register Values:");
        $display("R0=%d, R1=%d, R2=%d, R3=%d", 
                 uut.RF.registerFile[0], uut.RF.registerFile[1],
                 uut.RF.registerFile[2], uut.RF.registerFile[3]);
        $display("R4=%d, R5=%d, R6=%d, R7=%d\n", 
                 uut.RF.registerFile[4], uut.RF.registerFile[5],
                 uut.RF.registerFile[6], uut.RF.registerFile[7]);

        // -----------------------
        // TEST 1: LD R5, 10(R0)
        // -----------------------
        $display("\n--- TEST 1: LD R5, 10(R0) ---");
        $display("Expect: Mem[10] == 10; After LD R5 should be 10");

        // Prepare switches (SW[14]=0 => LD; dest=R5; base=R0; offset=10)
        sw = 16'h0000;
        sw[14] = 1'b0;       // LD
        sw[13:10] = 4'd5;    // dest R5
        sw[9:6]   = 4'd0;    // base R0
        sw[5:0]   = 6'd10;   // offset 10

        #10;
        // press execute button (single-cycle pulse)
        execute = 1;
        #10;
        execute = 0;

        $display("Execute pressed, waiting 3 cycles for LD to complete...");
        repeat(6) @(posedge clk);

        $display("R5 = %d (expected: 10)", uut.RF.registerFile[5]);
        $display("LED = 0x%h\n", led);

        // -----------------------
        // TEST 2: LD R7, 3(R2)
        // -----------------------
        $display("\n--- TEST 2: LD R7, 3(R2) ---");
        $display("Expect: Mem[5] == 5; After LD R7 should be 5");

        sw[14] = 1'b0;       // LD
        sw[13:10] = 4'd7;    // dest R7
        sw[9:6]   = 4'd2;    // base R2
        sw[5:0]   = 6'd3;    // offset 3

        #10;
        execute = 1;
        #10;
        execute = 0;

        repeat(6) @(posedge clk);

        $display("R7 = %d (expected: 5)", uut.RF.registerFile[7]);
        $display("LED = 0x%h\n", led);

        // -----------------------
        // TEST 3: ST R3, 20(R0)
        // -----------------------
        $display("\n--- TEST 3: ST R3, 20(R0) ---");
        $display("R3 = %d (data to store)", uut.RF.registerFile[3]);
        $display("Store to Address = 0 + 20 = 20");

        sw[14] = 1'b1;        // ST
        sw[13:10] = 4'd3;    // src = R3
        sw[9:6]   = 4'd0;    // base R0
        sw[5:0]   = 6'd20;   // offset 20

        #10;
        execute = 1;
        #10;
        execute = 0;

        // wait a couple cycles to let write propagate into BRAM
        repeat(6) @(posedge clk);
        $display("Store completed\n");
        #20;
        // -----------------------
        // TEST 4: Verify ST by reading back - LD R8, 20(R0)
        // -----------------------
        $display("\n--- TEST 4: Verify ST - LD R8, 20(R0) ---");

        sw[14] = 1'b0;        // LD
        sw[13:10] = 4'd8;     // dest = R8
        sw[9:6]   = 4'd0;     // base R0
        sw[5:0]   = 6'd20;    // offset 20

        #10;
        execute = 1;
        #10;
        execute = 0;

        repeat(6) @(posedge clk);

        $display("R8 = %d (expected: %d, value from R3)", uut.RF.registerFile[8], uut.RF.registerFile[3]);
        if (uut.RF.registerFile[8] == uut.RF.registerFile[3])
            $display("? Store verified successfully!\n");
        else
            $display("? Store verification FAILED!\n");

        // -----------------------
        // TEST 5: Negative Offset - LD R9, -2(R4)
        // -----------------------
        $display("\n--- TEST 5: Negative Offset - LD R9, -2(R4) ---");
        $display("Address = R4 + (-2) -> expecting Mem[2] == 2 to be loaded");

        sw[14] = 1'b0;        // LD
        sw[13:10] = 4'd9;    // dest R9
        sw[9:6] = 4'd4;      // base R4
        sw[5:0] = 6'b111110; // offset = -2 (sign-extended)

        #10;
        execute = 1;
        #10;
        execute = 0;

        repeat(6) @(posedge clk);

        $display("R9 = %d (expected: 2)", uut.RF.registerFile[9]);
        $display("LED = 0x%h\n", led);

        // -----------------------
        // TEST 6: Reset Button - Restore to Initial State
        // -----------------------
        $display("\n--- TEST 6: Reset Button Test ---");
        $display("Before reset: R8 = %d, R9 = %d", 
                 uut.RF.registerFile[8], uut.RF.registerFile[9]);

        #10;
        rst = 1;
        #10;
        rst = 0;

        $display("Reset pressed, waiting for re-initialization...");
        wait(uut.DM.state == 2'b01);
        #20;

        $display("After reset: R8 = %d, R9 = %d (expected: 8, 9)", 
                 uut.RF.registerFile[8], uut.RF.registerFile[9]);
        $display("Memory should be restored to 0-63\n");

        // -----------------------
        // TEST 7: Display Multiplexing - Upper/Lower 16 bits
        // -----------------------
        $display("\n--- TEST 7: Display Multiplexing ---");
        $display("Set switches to display R5 (sw[13:10] = 5). Show lower and upper halves.");

        // Show lower half
        sw[15] = 1'b0;
        sw[13:10] = 4'd5;
        #10;
        $display("SW[15]=0 (Lower): LED = 0x%h", led);

        // Show upper half
        sw[15] = 1'b1;
        #10;
        $display("SW[15]=1 (Upper): LED = 0x%h", led);

        $display("\n========================================");
        $display("All tests completed!");
        $display("========================================\n");

        #100;
        $finish;
    end

    // Monitor for debugging (prints time, rst, execute, sw, led, DM state)
    initial begin
        $monitor("Time=%0t | rst=%b exe=%b | sw=%h | led=%h | DM.state=%b", 
                 $time, rst, execute, sw, led, uut.DM.state);
    end

endmodule