`timescale 1ns / 1ps

module tb_hamming;

    // --- Parameters ---
    localparam CLK_PERIOD = 20; // 20ns = 50MHz clock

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
        
        // This program has a 5-iteration loop with stalls.
        // Give it 200 cycles to be safe.
        #(CLK_PERIOD * 200);

        // 3. Check the result (Lower bits)
        // Program puts result in R3. Your datapath is hardwired
        // to show R2 on the LEDs.
        //
        // !!! IMPORTANT !!!
        // This test will FAIL unless you modify your datapath.v
        // to show R3 when halted.
        //
        // Your datapath.v [datapath.v, line 51] says:
        // wire [4:0] ReadAddr1_muxed = is_halted ? 5'b00010 : Addr_rs; 
        //
        // To test this program, you must change 5'b00010 (R2)
        // to 5'b00011 (R3)
        
        
        // Expected result is 58 (0x0000003A)
        $display("Time: %0t | --- Hamming Program Halted ---", $time);
        $display("Time: %0t | Checking lower 16 bits (sw=0)...", $time);
        
        if (led === 16'h003A) begin
            $display("Time: %0t | PASS: led = %h (Expected 16'h003A)", $time, led);
        end else begin
            $display("Time: %0t | FAIL: led = %h (Expected 16'h003A)", $time, led);
            $display("             (Did you change datapath.v to output R3?)");
        end

        // 4. Toggle switch and check upper bits
        #(CLK_PERIOD * 2);
        sw = 1; // Set switch to show upper 16 bits
        #(CLK_PERIOD * 2); // Wait for combinatorial logic
        
        $display("Time: %0t | Checking upper 16 bits (sw=1)...", $time);
        
        if (led === 16'h0000) begin
            $display("Time: %0t | PASS: led = %h (Expected 16'h0000)", $time, led);
        end else begin
            $display("Time: %0t | FAIL: led = %h (Expected 16'h0000)", $time, led);
        end

        // 5. End simulation
        #(CLK_PERIOD * 10);
        $stop;
    end

endmodule