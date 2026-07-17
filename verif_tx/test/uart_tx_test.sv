import uart_tx_pkg::*;

program uart_tx_test(uart_tx_if vif);
    uart_tx_env env;

    initial begin
        env = new(vif);
        env.gen.count = 500;
        
        fork
            env.run();
        join_none
        
        while (env.scb.checked_count < env.gen.count) begin
            #100;
        end
        
        #100;
        $finish;
    end
endprogram