interface uart_if(input logic clk, rst);
    logic rx;
    logic [7:0] dout;
    logic rx_done_tick;

    clocking cb_drv @(posedge clk);
        output rx;
    endclocking

    clocking cb_mon @(posedge clk);
        input dout;
        input rx_done_tick;
    endclocking

endinterface