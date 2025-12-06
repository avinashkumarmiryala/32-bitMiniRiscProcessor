module LdStore(
    input  wire [15:0] sw,
    input  wire        clk,
    input  wire        rst,
    input  wire        execute,
    output reg  [15:0] led
);
    // Switch assignments (same mapping as before)
    reg         op_done;
    wire msb         = sw[15];
    wire ldst        = sw[14];      // 0=LD, 1=ST
    wire [3:0] srcdest = sw[13:10];
    wire [3:0] base    = sw[9:6];
    wire [5:0] offset  = sw[5:0];

    // Internal signals
    wire [31:0] src1out, src2out, seoffset, address;
    wire [31:0] mem_rd_data;
    reg wrReg;
    reg [31:0] reg_wr_data;

    // Button edge detection (execute pulse)
    reg execute_prev;
    wire execute_pulse;
    always @(posedge clk) begin
        if (rst) execute_prev <= 1'b0;
        else     execute_prev <= execute;
    end
    assign execute_pulse = execute & ~execute_prev;

    // Sign extend offset
    sign_ext #(.N(6), .M(32)) SGEXT (.in(offset), .out(seoffset));

    // Calculate address
    assign address = src1out + seoffset;

    // Register file instance (unchanged interface)
    regfile RF (
        .clk(clk),
        .wrReg(wrReg),
        .destin(reg_wr_data),
        .src1(base),           // Base register (Rb)
        .src2(srcdest),        // Source for ST (Rs)
        .dest(srcdest),        // Destination for LD (Rd)
        .disp_idx(srcdest),    // use same index for LED display
        .src1out(src1out),
        .src2out(src2out),
        .disp_out(),           // not used here
        .rst(rst)
    );

    // Data memory instance (unchanged interface)
    wire [1:0] dm_state;
    data_mem DM (
        .clk(clk),
        .rst(rst),
        .address(address[5:0]),
        .wrt_data(src2out),
        .wrt(ldst & execute_pulse),  // write on ST + execute pulse
        .rd_data(mem_rd_data),
        .state(dm_state)
    );

    // ========================================================================
    // FIXED Control Logic: Use a 3-cycle LD pipeline to respect BRAM + reg timing
    // Cycle mapping (relative to execute_pulse asserted at posedge of cycle N):
    //   N   : address applied to DM (execute_pulse)    <-- stage 0
    //   N+2 : BRAM internal output (bram_dout) becomes valid  <-- stage 1 (BRAM)
    //   N+3 : data_mem registers rd_data <= bram_dout            <-- stage 2 (dm reg)
    //   N+3 : sample mem_rd_data (now stable) and write to reg   <-- WRITE happens here (combinatorial)
    // Therefore we need 3-stage ld_delay and assert wrReg when ld_delay[2] is true.
    // ========================================================================

    reg [2:0] ld_delay;  // 3-bit shift register for tracking LD pipeline
    always @(posedge clk) begin
        if (rst) begin
            wrReg <= 1'b0;
            ld_delay <= 3'b000;
            reg_wr_data <= 32'h0;
            op_done <= 1'b0;
        end
        else begin
            // default clear op_done each cycle
            op_done <= 1'b0;

            // Shift pipeline: new LD request enters at ld_delay[0]
            ld_delay <= {ld_delay[1:0], (execute_pulse && !ldst)};

            // When LD completes after 3 cycles, ld_delay[2] will be 1.
            // At that posedge, mem_rd_data contains the loaded data from DM (stable from previous cycle).
            if (ld_delay[2]) begin
                wrReg <= 1'b1;
                reg_wr_data <= mem_rd_data;
                op_done <= 1'b1; // signal instruction completion
            end
            else begin
                wrReg <= 1'b0;
            end

            // For ST operation, we directly generate a one-cycle op_done when execute_pulse & ldst
            if (execute_pulse && ldst) begin
                // ST writes are handled by DM through .wrt = ldst & execute_pulse
                // indicate completion (store to memory) immediately on that cycle
                op_done <= 1'b1;
            end
        end
    end

    
    reg [31:0] disp_reg;
    always @(*) begin
        
        disp_reg = src2out;
    end

    always @(posedge clk) begin
        if (rst)
            led <= 16'h0000;
        else
            led <= msb ? disp_reg[31:16] : disp_reg[15:0];
    end

endmodule
