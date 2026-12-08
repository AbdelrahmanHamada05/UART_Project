module UART_TX(
    input wire CLK,
    input wire RST,          // Active-low asynchronous reset
    input wire PAR_EN,
    input wire PAR_TYP,       // 0: even parity, 1: odd parity
    input wire DATA_VALID,    // One-cycle request while BUSY is low
    input wire [7:0] P_DATA,

    output reg TX_OUT,
    output wire BUSY
);

wire serial_en;
wire serial_done;
wire serial_data;
wire PAR_BIT;
wire start_bit = 1'b0;
wire stop_bit = 1'b1;
wire [1:0] MUX_sel;
wire accept_data;

reg [7:0] data_latched;
reg par_en_latched;

// DATA_VALID is accepted only when the transmitter is idle.
assign accept_data = DATA_VALID && !BUSY;

// Hold the transaction inputs stable internally for the full frame.
always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        data_latched <= 8'h00;
        par_en_latched <= 1'b0;
    end
    else if (accept_data) begin
        data_latched <= P_DATA;
        par_en_latched <= PAR_EN;
    end
end

serializer ser (
    .CLK(CLK),
    .RST(RST),
    .serial_en(serial_en),
    .P_DATA(data_latched),

    .serial_done(serial_done),
    .serial_data(serial_data)
);

party_calc par (
    .CLK(CLK),
    .RST(RST),
    .P_DATA(P_DATA),
    .PAR_TYP(PAR_TYP),
    .DATA_VALID(accept_data),

    .PAR_BIT(PAR_BIT)
);

FSM_block fsm (
    .CLK(CLK),
    .RST(RST),
    .serial_done(serial_done),
    .PAR_EN(par_en_latched),
    .DATA_VALID(DATA_VALID),

    .serial_en(serial_en),
    .MUX_sel(MUX_sel),
    .BUSY(BUSY)
);

always @(*) begin
    case (MUX_sel)
        2'b00: TX_OUT = start_bit;
        2'b01: TX_OUT = serial_data;
        2'b10: TX_OUT = PAR_BIT;
        2'b11: TX_OUT = stop_bit;
        default: TX_OUT = stop_bit;
    endcase
end

endmodule