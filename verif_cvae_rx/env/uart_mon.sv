class uart_mon;
    virtual uart_if vif;
    mailbox #(uart_item) mon2scb;
    mailbox #(uart_item) mon2cov;

    function new(virtual uart_if vif, mailbox #(uart_item) mon2scb, mailbox #(uart_item) mon2cov);
        this.vif = vif;
        this.mon2scb = mon2scb;
        this.mon2cov = mon2cov;
    endfunction

    task run();
        uart_item req;
        forever begin

            @(vif.cb_mon);
            if (vif.cb_mon.rx_done_tick) begin
                req = new();
                req.data = vif.cb_mon.dout;
                void'(mon2scb.try_put(req));
                void'(mon2cov.try_put(req));
            end
        end
    endtask

endclass