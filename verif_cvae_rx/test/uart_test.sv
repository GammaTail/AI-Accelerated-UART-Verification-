import uart_pkg::*;

program uart_test(uart_if vif);
    uart_env env;

    initial begin
        env = new(vif);
        env.gen.count = 10;
        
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