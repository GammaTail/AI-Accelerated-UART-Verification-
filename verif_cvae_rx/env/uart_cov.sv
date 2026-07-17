class uart_cov;
    mailbox #(uart_item) mon2cov;
    uart_item req;

    covergroup cg with function sample(bit [7:0] d);
        cp_data: coverpoint d {
            bins ones = {8'h00};
            bins zeros = {8'hFF};
            bins misc = default;
        }
    endgroup

    function new(mailbox #(uart_item) m2c);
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