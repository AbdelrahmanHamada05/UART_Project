module stop_check_comp (
    input wire stp_check_en,
    input wire sampled_bit,

    output wire stp_err
);

    // Combinational evaluation eliminates registration lag
    assign stp_err = stp_check_en ? (sampled_bit != 1'b1) : 1'b0;

endmodule