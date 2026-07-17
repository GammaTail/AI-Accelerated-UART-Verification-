class uart_tx_mon;
    virtual uart_tx_if.MON vif;
    mailbox #(uart_tx_item) mon2scb;
    mailbox #(uart_tx_item) mon2cov;

    function new(virtual uart_tx_if.MON v, mailbox #(uart_tx_item) m2s, mailbox #(uart_tx_item) m2c);
        vif = v;
        mon2scb = m2s;
        mon2cov = m2c;
    endfunction

    task run();
        uart_tx_item req;
        int tick_cnt;
        bit [7:0] rcv_data;

        wait(vif.rst == 0);

        forever begin
            @(vif.mon_cb);
            if (vif.mon_cb.tx == 0) begin
                tick_cnt = 0;
                while (tick_cnt < 8) begin
                    @(vif.mon_cb);
                    if (vif.mon_cb.s_tick) tick_cnt++;
                end

                for (int i=0; i<8; i++) begin
                    tick_cnt = 0;
                    while (tick_cnt < 16) begin
                        @(vif.mon_cb);
                        if (vif.mon_cb.s_tick) tick_cnt++;
                    end
                    rcv_data[i] = vif.mon_cb.tx;
                end

                tick_cnt = 0;
                while (tick_cnt < 16) begin
                    @(vif.mon_cb);
                    if (vif.mon_cb.s_tick) tick_cnt++;
                end

                req = new();
                req.data = rcv_data;
                mon2scb.put(req);
                mon2cov.put(req);
            end
        end
    endtask
endclass