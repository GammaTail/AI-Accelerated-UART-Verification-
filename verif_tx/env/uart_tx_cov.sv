class uart_tx_cov;
    mailbox #(uart_tx_item) mon2cov;
    uart_tx_item req;

    // 1. Define the sample function arguments
    covergroup cg with function sample(bit [7:0] d);
        // 2. Reference the argument 'd' instead of 'req.data'
        cp_data: coverpoint d {
            bins zeros = {8'h00};
            bins ones = {8'hFF};
            bins misc = default;
        }
    endgroup

    function new(mailbox #(uart_tx_item) m2c);
        mon2cov = m2c;
        cg = new();
    endfunction

    task run();
        forever begin
            mon2cov.get(req);
            cg.sample(req.data);
        end
    endtask
endclass