class uart_tx_scb;
    mailbox #(uart_tx_item) gen2scb;
    mailbox #(uart_tx_item) mon2scb;
    int checked_count;

    function new(mailbox #(uart_tx_item) g2s, mailbox #(uart_tx_item) m2s);
        gen2scb = g2s;
        mon2scb = m2s;
        checked_count = 0;
    endfunction

    task run();
        uart_tx_item req_a, req_b;

        forever begin
            gen2scb.get(req_a);
            mon2scb.get(req_b);
            
            if (req_a.data == req_b.data) begin
                $display("[%0t] PASS: Transmitted %0h successfully", $time, req_a.data);
            end else begin
                $display("[%0t] ERROR: Expected %0h, Got %0h", $time, req_a.data, req_b.data);
            end 
            checked_count++;
        end
    endtask
endclass