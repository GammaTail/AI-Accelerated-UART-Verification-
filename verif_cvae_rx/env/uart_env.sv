class uart_env;
    uart_gen gen;
    uart_drv drv;
    uart_mon mon;
    uart_scb scb;
    uart_cov cov;

    mailbox #(uart_item) gen2drv;
    mailbox #(uart_item) gen2scb;
    mailbox #(uart_item) mon2scb;
    mailbox #(uart_item) mon2cov;

    function new(virtual uart_if vif);
        gen2drv = new();
        gen2scb = new();
        mon2scb = new();
        mon2cov = new();
        
        gen = new(gen2drv, gen2scb);
        drv = new(vif, gen2drv);
        mon = new(vif, mon2scb,  mon2cov);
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