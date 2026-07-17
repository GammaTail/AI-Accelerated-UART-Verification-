class uart_scb;
    mailbox #(uart_item) mon2scb;
    mailbox #(uart_item) gen2scb;
    int checked_count;

    function new(mailbox #(uart_item) mon2scb,  mailbox #(uart_item) gen2scb);
        this.mon2scb = mon2scb;
        this.gen2scb = gen2scb;
        this.checked_count = 0;
    endfunction

    task run();
        uart_item actual, expected;

        forever begin
            mon2scb.get(actual);
            gen2scb.get(expected);

            if (actual.data == expected.data)
                $display("[SCOREBOARD] PASS: Expected %h, Received %h", expected.data, actual.data);
            else 
                $display("[SCOREBOARD] FAIL: Expected %h, Received %h", expected.data, actual.data);
                
            checked_count++;
        end
    endtask
endclass