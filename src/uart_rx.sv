module uart_rx #(
    parameter DBIT = 8,
              SB_TICK = 16
) (
    input logic clk, rst,
    input logic rx, s_tick,
    output logic rx_done_tick,
    output logic [7: 0] dout
);

typedef enum logic [1: 0] { idle, start, data, stop } state_type;
state_type state_reg, state_next;

logic [3: 0] s_reg, s_next;
logic [2: 0] n_reg, n_next;
logic [7: 0] b_reg, b_next;

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        state_reg <= idle;
        s_reg <= 0;
        n_reg <= 0;
        b_reg <= 0;
    end else begin
        state_reg <= state_next;
        s_reg <= s_next;
        n_reg <= n_next;
        b_reg <= b_next;
    end
end

always_comb begin
    state_next = state_reg;
    s_next = s_reg;
    n_next = n_reg;
    b_next = b_reg;
    rx_done_tick = 1'b0;

    case (state_reg)
        idle: begin
            if (!rx) begin
                state_next = start;
                s_next = 0;
            end else begin
                state_next = idle; 
            end
        end
        start: begin
            if (s_tick) begin
                if (s_reg == 7) begin
                    state_next = data;
                    $display("[RX_SAMPLER] Time: %0t | Bit Sampled: %b", $time, rx);
                    s_next = 0;
                    n_next = 0;
                end else begin
                    s_next = s_reg + 1;
                end
            end else begin
                state_next = start; 
            end
        end
        data: begin
            if (s_tick) begin
                if (s_reg == 15) begin
                    s_next = 0;
                    b_next = {rx, b_reg[7:1]};
                    $display("[RX_SAMPLER] Time: %0t | Bit Sampled: %b", $time, rx);
                    if (n_reg == 3'(DBIT - 1)) begin
                        state_next = stop;
                    end else begin
                        n_next = n_reg + 1;
                    end
                end else begin
                    s_next = s_reg + 1;
                end
            end else begin
                state_next = data;
            end
        end
        stop: begin
            if (s_tick) begin
                if (s_reg == 4'(SB_TICK - 1)) begin
                    state_next = idle;
                    rx_done_tick = 1'b1;
                end else begin
                    s_next = s_reg + 1;
                end
            end else begin
                state_next = stop;
            end
        end
    endcase
end

assign dout = b_reg;
    
endmodule