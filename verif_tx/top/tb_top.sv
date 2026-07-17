module tb_top;
    logic clk;
    logic rst;
    logic s_tick;
    int tick_cnt;

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst = 1;
        #20 rst = 0;
    end

    always_ff @(posedge clk or posedge rst) begin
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

    uart_tx_if vif(clk, rst);
    assign vif.s_tick = s_tick;

    uart_tx dut (
        .clk(vif.clk),
        .rst(vif.rst),
        .tx_start(vif.tx_start),
        .s_tick(vif.s_tick),
        .din(vif.din),
        .tx_done_tick(vif.tx_done_tick),
        .tx(vif.tx)
    );

    uart_tx_test test(vif);
endmodule