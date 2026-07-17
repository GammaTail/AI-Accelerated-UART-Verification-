module baud_gen(
    input logic clk, rst,
    input logic [10: 0] dvsr,
    output logic tick
);

logic [10: 0] r_reg, r_next;

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        r_reg <= 0;
    end else begin
        r_reg <= r_next;
    end
end

always_comb begin
    if (r_reg == dvsr) begin
        r_next = 0;
    end else begin
        r_next = r_reg + 1;
    end

    tick = (r_reg == 1);
end
    
endmodule