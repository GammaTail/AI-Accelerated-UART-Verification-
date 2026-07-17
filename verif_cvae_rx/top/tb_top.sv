module tb_top;
    // Clock and Reset - Public so we can monitor/force from C++ if needed
    logic clk /*verilator public*/ = 0;
    logic rst /*verilator public*/ = 1;
    
    logic s_tick;
    logic [1:0] tick_cnt;

    // --- CLOCK GENERATOR ---
    // This MUST be here to advance simulation time
    always #5 clk = ~clk;

    // --- RESET LOGIC ---
    // Now that the clock toggles, this will finish after 100ns
    initial begin
        rst = 1;
        #100;
        rst = 0;
        $display("Reset finished at %0t", $time);
    end

    // Interface and Test
    uart_if vif(clk, rst);
    uart_test test(vif);

    // Baud rate generator
    always_ff @(posedge clk) begin
        if (rst) begin
            tick_cnt <= 0;
            s_tick <= 0;
        end else begin
            if (tick_cnt == 3) begin
                tick_cnt <= 0;
                s_tick <= 1;
            end else begin
                tick_cnt <= tick_cnt + 1;
                s_tick <= 0;
            end
        end
    end

    // Instantiate DUT
    uart_rx dut (
        .clk(clk),
        .rst(rst),
        .rx(vif.rx),
        .s_tick(s_tick),
        .rx_done_tick(vif.rx_done_tick),
        .dout(vif.dout)
    );
endmodule