`timescale 1ns / 1ps

module tb_booth_multiplier;

    // --- Parameters ---
    localparam CLK_PERIOD = 10; // 10ns = 100MHz clock

    // --- Signals ---
    reg        clk;
    reg        reset;
    reg  [0:0] sw;
    wire [15:0] led;

    // --- Instantiate the Device Under Test (DUT) ---
    processor_top uut (
        .clk(clk),
        .reset(reset),
        .sw(sw),
        .led(led)
    );

    // --- Clock Generation ---
    initial begin
        clk = 0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    // --- Test Sequence ---
    initial begin
        // 1. Initialize and Reset
        reset = 1; // Assert reset
        sw = 0;    // Set switch to show lower 16 bits
        
        // Wait 5 cycles while in reset
        #(CLK_PERIOD * 5);

        // 2. De-assert reset and let the program run
        reset = 0;
        
        // Wait 400 cycles. The Booth's program has a 16-iteration
        // loop and needs significantly more time than the sample.
        #(CLK_PERIOD * 400);

        // 3. Check the result (Lower bits)
        $display("Time: %0t | --- Booth Program Halted ---", $time);
        $display("Time: %0t | Checking lower 16 bits (sw=0)...", $time);
        
        // Expected result is 0xFFFFFFEB (-21)
        if (led === 16'hFFEB) begin
            $display("Time: %0t | PASS: led = %h (Expected 16'hFFEB)", $time, led);
        end else begin
            $display("Time: %0t | FAIL: led = %h (Expected 16'hFFEB)", $time, led);
        end

        // 4. Toggle switch and check upper bits
        #(CLK_PERIOD * 2);
        sw = 1; // Set switch to show upper 16 bits
        #(CLK_PERIOD * 2); // Wait for combinatorial logic
        
        $display("Time: %0t | Checking upper 16 bits (sw=1)...", $time);
        
        if (led === 16'hFFFF) begin
            $display("Time: %0t | PASS: led = %h (Expected 16'hFFFF)", $time, led);
        end else begin
            $display("Time: %0t | FAIL: led = %h (Expected 16'hFFFF)", $time, led);
        end

        // 5. End simulation
        #(CLK_PERIOD * 10);
        $stop;
    end

endmodule