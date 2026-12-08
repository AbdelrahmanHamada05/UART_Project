module start_check(
    input wire CLK,
    input wire RST,
    input wire strt_check_en,
    input wire RX_IN,
    input wire [4:0] edge_cnt,
    input wire [5:0] prescale,

    output reg strt_glitch
);

// Sample the raw RX line at the middle of the start bit. Hold the result
// until START ends so the FSM can use it before the bit counter expires.
always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        strt_glitch <= 1'b0;
    end
    else if (!strt_check_en) begin
        strt_glitch <= 1'b0;
    end
    else if (edge_cnt == (prescale >> 1)) begin
        strt_glitch <= RX_IN;
    end
end

endmodule