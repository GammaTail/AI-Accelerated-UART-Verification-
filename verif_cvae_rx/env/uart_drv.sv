class uart_drv;
    virtual uart_if vif;
    mailbox #(uart_item) gen2drv;

    function new(virtual uart_if vif, mailbox #(uart_item) gen2drv);
        this.vif = vif;
        this.gen2drv = gen2drv;
    endfunction

    task run();
        uart_item req;
        real waveform[640];
        int fd;
        string filename;
        int item_count = 0;

        vif.cb_drv.rx <= 1'b1;
        @(negedge vif.rst);

        forever begin
            if (gen2drv.try_get(req)) begin
                item_count++;
                
                // 1. Run Inference
                get_cvae_waveform({24'h0, req.data}, waveform);

                // 2. Dump the waveform to a file
                filename = $sformatf("waveform_item_%0d.csv", item_count);
                fd = $fopen(filename, "w");
                
                if (fd) begin
                    $display("[DRIVER] Dumping waveform to %s", filename);
                    $fdisplay(fd, "index,value"); // CSV Header
                    foreach (waveform[i]) begin
                        $fdisplay(fd, "%0d,%f", i, waveform[i]);
                    end
                    $fclose(fd);
                end

                // 3. Drive the signal
                for (int i = 0; i < 640; i++) begin
                    @(vif.cb_drv);
                    $display("[DRIVER] Driving bit at index %0d: %b (Value: %f)", i, (waveform[i] > 1.8), waveform[i]);
                    if (waveform[i] >= 2.8) 
                        vif.cb_drv.rx <= 1'b1;
                    else if (waveform[i] <= 1.0)
                        vif.cb_drv.rx <= 1'b0;
                    else 
                        vif.cb_drv.rx <= 1'bx; 
                end

                repeat(100) @(vif.cb_drv);
            end else begin
                @(vif.cb_drv);
            end
        end
    endtask
endclass