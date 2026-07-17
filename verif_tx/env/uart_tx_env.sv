class uart_tx_env;
    uart_tx_gen gen;
    uart_tx_drv drv;
    uart_tx_mon mon;
    uart_tx_scb scb;
    uart_tx_cov cov;

    mailbox #(uart_tx_item) gen2drv;
    mailbox #(uart_tx_item) gen2scb;
    mailbox #(uart_tx_item) mon2scb;
    mailbox #(uart_tx_item) mon2cov;

    function new(virtual uart_tx_if vif);
        gen2drv = new();
        gen2scb = new();
        mon2scb = new();
        mon2cov = new();

        gen = new(gen2drv, gen2scb);
        drv = new(vif.DRV, gen2drv);
        mon = new(vif.MON, mon2scb, mon2cov);
        scb = new(gen2scb, mon2scb);
        cov = new(mon2cov);
    endfunction

    task run();
        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
            cov.run();
        join_any
    endtask
endclass