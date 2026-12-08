module UART_RX(
    input wire CLK,
    input wire RST,
    input wire RX_IN,
    input wire [5:0] prescale,
    input wire PAR_EN,
    input wire PAR_TYP,

    output wire [7:0] P_DATA,
    output wire Parity_Error,
    output wire Stop_Error,
    output wire data_valid
);

wire [3:0] bit_cnt;
wire [4:0] edge_cnt;
wire strt_glitch, edge_bit_en, data_samp_en, sampled_bit;
wire strt_check_en, stp_check_en, par_check_en, deser_en;


FSM fsm(
    .CLK(CLK),
    .RST(RST),
    .RX_IN(RX_IN),
    .PAR_EN(PAR_EN),
    .bit_cnt(bit_cnt),
    .edge_cnt(edge_cnt),
    .par_err(Parity_Error),
    .stp_err(Stop_Error),
    .strt_glitch(strt_glitch),
    .prescale(prescale),

    .edge_bit_en(edge_bit_en),
    .dat_samp_en(data_samp_en),
    .par_check_en(par_check_en),
    .strt_check_en(strt_check_en),
    .stp_check_en(stp_check_en),
    .deser_en(deser_en),
    .data_valid(data_valid)
);

edge_bit_counter edge_bit_cnt(
    .CLK(CLK),
    .RST(RST),
    .enable(edge_bit_en),

    .prescale(prescale),
    .edge_cnt(edge_cnt),
    .bit_cnt(bit_cnt)
);

data_sampling data_sampler(
    .CLK(CLK),
    .RST(RST),
    .data_samp_en(data_samp_en),
    .RX_IN(RX_IN),
    .edge_cnt(edge_cnt),
    .prescale(prescale),

    .sampled_bit(sampled_bit)
);

deserializer deser(
    .CLK(CLK),
    .RST(RST),
    .deser_en(deser_en),
    .sampled_bit(sampled_bit),
    
    .P_DATA(P_DATA)
);

start_check start_chk(
    .CLK(CLK),
    .RST(RST),
    .strt_check_en(strt_check_en),
    .RX_IN(RX_IN),
    .edge_cnt(edge_cnt),
    .prescale(prescale),

    .strt_glitch(strt_glitch)
);

parity_check par_chk(
    .CLK(CLK),
    .RST(RST),
    .par_check_en(par_check_en),
    .sampled_bit(sampled_bit),
    .PAR_TYP(PAR_TYP),
    .P_DATA(P_DATA),
    
    .par_err(Parity_Error)
);

stop_check stop_chk(
    .CLK(CLK),
    .RST(RST),
    .stp_check_en(stp_check_en),
    .RX_IN(RX_IN),
    .edge_cnt(edge_cnt),
    .prescale(prescale),

    .stp_err(Stop_Error)
);

// stop_check_comp stop_chk(
//     .stp_check_en(stp_check_en),
//     .sampled_bit(sampled_bit),
        
//     .stp_err(Stop_Error)
// );

endmodule