class uart_tx_drv;
    virtual uart_tx_if.DRV vif;
    mailbox #(uart_tx_item) gen2drv;

    function new(virtual uart_tx_if.DRV v, mailbox #(uart_tx_item) g2d);
        vif = v;
        gen2drv = g2d;
    endfunction

    task run();
        vif.drv_cb.tx_start <= 0;
        vif.drv_cb.din <= 0;

        wait(vif.rst == 0);

        forever begin
            uart_tx_item req;
            gen2drv.get(req);

            @(vif.drv_cb);
            vif.drv_cb.din <= req.data;
            vif.drv_cb.tx_start <= 1;

            repeat(5) @(vif.drv_cb);
            vif.drv_cb.tx_start <= 0;

            wait (vif.drv_cb.tx_done_tick == 1);
        end
    endtask
endclass