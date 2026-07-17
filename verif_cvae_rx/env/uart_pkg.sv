package uart_pkg;
    import "DPI-C" context function void get_cvae_waveform(input int data_byte, output real waveform[640]);

    `include "uart_item.sv"
    `include "uart_gen.sv"
    `include "uart_cov.sv"
    `include "uart_drv.sv"
    `include "uart_mon.sv"
    `include "uart_scb.sv"
    `include "uart_env.sv"
endpackage