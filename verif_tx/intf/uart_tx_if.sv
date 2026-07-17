interface uart_tx_if(input logic clk, rst);
    logic tx_start;
    logic s_tick;
    logic [7:0] din;
    logic tx_done_tick;
    logic tx;

    clocking drv_cb @(posedge clk);
        output tx_start, din;
        input tx_done_tick;
    endclocking

    clocking mon_cb @(posedge clk);
        input tx, s_tick;
    endclocking

    modport DRV (clocking drv_cb, input clk, rst);
    modport MON (clocking mon_cb, input clk, rst);

    modport DUT (
        input clk, 
        input rst, 
        input tx_start, 
        input s_tick, 
        input din, 
        output tx_done_tick, 
        output tx
    );
endinterface