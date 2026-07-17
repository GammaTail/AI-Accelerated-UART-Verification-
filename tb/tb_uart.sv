// Define ports explicitly
module tb_top;
    logic clk;
    logic rst;
    logic s_tick;
    logic [1:0] tick_cnt;

    // Internal clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // Internal reset generation
    initial begin
        rst = 1;
        #100;
        rst = 0;
    end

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

    uart_if vif(clk, rst);
    uart_test test(vif);

    // Instantiate DUT
    uart_rx dut (
        .clk(clk),
        .rst(rst),
        .rx(vif.rx),
        .s_tick(s_tick),
        .rx_done_tick(vif.rx_done_tick),
        .dout(vif.dout)
    );

    // REMOVED the initial block that drove rst, 
    // because main.cpp will now drive the reset state if needed.
endmodule