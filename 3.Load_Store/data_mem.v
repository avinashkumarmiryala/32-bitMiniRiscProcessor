module data_mem(
    input  wire        clk,
    input  wire        rst,          // synchronous reset button
    input  wire [5:0]  address,
    input  wire [31:0] wrt_data,
    input  wire        wrt,
    output reg  [31:0] rd_data,
    output reg  [1:0]  state         // exported for TB visibility
);
    // internal
    reg [5:0] bram_addr;
    reg [31:0] bram_din;
    reg       bram_wrt;
    wire [31:0] bram_dout;
    reg [5:0] init_count;
    reg rst_prev;
    wire rst_edge;
    
    // BRAM instance
    bram_memory u_bram (
        .clka(clk),
        .wea(bram_wrt),
        .addra(bram_addr),
        .dina(bram_din),
        .douta(bram_dout),
        .ena(1'b1)
    );
    
    // detect synchronous rising edge of rst
    assign rst_edge = rst & ~rst_prev;
    
    localparam INIT = 2'b00;
    localparam READY = 2'b01;
    localparam RESETTING = 2'b10;
    
    // synchronous state machine
    always @(posedge clk) begin
        // update rst_prev for edge detection
        rst_prev <= rst;
        
        if (rst) begin
            // go to INIT immediately and start writing 0..63
            state <= INIT;
            init_count <= 6'd0;
            bram_wrt <= 1'b1;
            bram_addr <= 6'd0;
            bram_din <= {26'h0, 6'd0};
        end
        else begin
            case (state)
                INIT: begin
                    // write current init_count
                    bram_wrt  <= 1'b1;
                    bram_addr <= init_count;
                    bram_din  <= {26'h0, init_count};
                    if (init_count == 6'd63) begin
                        state <= READY;
                        // Don't disable write yet - will be controlled by input
                    end
                    else begin
                        init_count <= init_count + 1;
                    end
                end
                
                READY: begin
                    if (rst_edge) begin
                        state <= RESETTING;
                        init_count <= 6'd0;
                        bram_wrt <= 1'b1;
                        bram_addr <= 6'd0;
                        bram_din <= {26'h0, 6'd0};
                    end
                    else begin
                        // Normal memory operation - update EVERY cycle
                        // This ensures writes happen immediately
                        bram_wrt  <= wrt;
                        bram_addr <= address;
                        bram_din  <= wrt_data;
                    end
                end
                
                RESETTING: begin
                    bram_wrt  <= 1'b1;
                    bram_addr <= init_count;
                    bram_din  <= {26'h0, init_count};
                    if (init_count == 6'd63) begin
                        state <= READY;
                        // Don't disable write yet - will be controlled by input
                    end
                    else begin
                        init_count <= init_count + 1;
                    end
                end
                
                default: begin
                    state <= INIT;
                    init_count <= 6'd0;
                    bram_wrt <= 1'b1;
                end
            endcase
        end
    end
    
    
    always @(*) begin
        rd_data = bram_dout;
    end
    
endmodule