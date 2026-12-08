module stop_check(
    input wire CLK,
    input wire RST,
    input wire stp_check_en,
    input wire RX_IN,
    input wire [4:0] edge_cnt,
    input wire [5:0] prescale,

    output reg stp_err
);

// Sample the physical RX line at the stop-bit midpoint. Keep the result
// through the remainder of STOP so data_valid can reject a bad stop bit.
always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        stp_err <= 1'b0;
    end
    else if (!stp_check_en) begin
        stp_err <= 1'b0;
    end
    else if (edge_cnt == (prescale >> 1)) begin
        stp_err <= (RX_IN != 1'b1);
    end
end

endmodule