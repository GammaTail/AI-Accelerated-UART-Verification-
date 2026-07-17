class uart_tx_item;
    rand bit [7:0] data;

    constraint bath_tub_dist {
        data dist {
            [8'h00 : 8'h1F] := 10,
            [8'h20 : 8'hDF] := 1,
            [8'hE0 : 8'hFF] := 10
        };
    }
endclass