class uart_tx_gen;
    mailbox #(uart_tx_item) gen2drv;
    mailbox #(uart_tx_item) gen2scb;
    int count;

    function new(mailbox #(uart_tx_item) g2d, mailbox #(uart_tx_item) g2s);
        gen2drv = g2d;
        gen2scb = g2s;
    endfunction

    task run();
        uart_tx_item req;
        repeat (count) begin
            req = new();
            assert(req.randomize());
            gen2drv.put(req);
            gen2scb.put(req);
        end
    endtask
endclass