module stop_check(
    input wire CLK,
    input wire RST,
    input wire stp_check_en,
    input wire sampled_bit,
    input wire [4:0] edge_cnt,
    input wire [5:0] prescale,

    output reg stp_err
);

always @(posedge CLK or negedge RST) begin
    if(!RST) begin
        stp_err <= 1'd0;
    end
    else if(stp_check_en) begin
        if(edge_cnt == ((prescale >> 2) + 2'd2)) begin
            stp_err <= (sampled_bit != 1'b1);
        end
        else begin
            stp_err <= 1'd0;
        end
    end
    else begin
        stp_err <= 1'd0;
    end
end

endmodule