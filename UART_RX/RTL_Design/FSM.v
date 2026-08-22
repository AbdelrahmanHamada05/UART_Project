module FSM(
    input wire CLK,
    input wire RST,
    input wire RX_IN,
    input wire PAR_EN,
    input wire [3:0] bit_cnt,
    input wire [4:0] edge_cnt,
    input wire par_err,
    input wire stp_err,
    input wire strt_glitch,
    input wire [5:0] prescale,

    output reg edge_bit_en,
    output reg dat_samp_en,
    output reg par_check_en,
    output reg stp_check_en,
    output reg strt_check_en,
    output reg deser_en,
    output reg data_valid
);

/* State Encoding */
localparam  IDLE = 3'd0,
            START = 3'd1,
            DATA = 3'd2,
            PARITY = 3'd3,
            STOP = 3'd4;

reg [2:0] current_state, next_state;


/* State Transition */
always @(posedge CLK or negedge RST) begin
    if(!RST) begin
        current_state <= IDLE;
    end
    else begin
        current_state <= next_state;
    end
end

/* Next State Logic */
always @(*) begin
    case(current_state)
        IDLE: begin
            if(!RX_IN) begin
                next_state = START;
            end
            else begin
                next_state = IDLE;
            end
        end
        START: begin
            if(strt_glitch) begin
                next_state = IDLE;
            end
            else if (edge_cnt == prescale - 1) begin
                next_state = DATA;
            end
            else begin
                next_state = START;
            end
        end
        DATA: begin
            if(bit_cnt == 4'd8 && edge_cnt == prescale - 1) begin
                if(PAR_EN) begin
                    next_state = PARITY;
                end
                else begin
                    next_state = STOP;
                end
            end
            else begin
                next_state = DATA;
            end
        end
        PARITY: begin
            if(bit_cnt == 4'd9 && edge_cnt == prescale - 1) begin
                next_state = STOP;              
            end
            else begin
                next_state = PARITY;
            end
        end
        STOP: begin
            if(((bit_cnt == 4'd9 && !PAR_EN) || (bit_cnt == 4'd10 && PAR_EN))
                && (edge_cnt == prescale - 1)) begin
                if(RX_IN) begin
                    next_state = IDLE;
                end
                else begin
                    next_state = START;
                end
            end
            else begin
                next_state = STOP;
            end
        end
        default: begin
            next_state = IDLE;
        end
    endcase
end

always @(*) begin
    strt_check_en = 1'b0;
    par_check_en = 1'b0;
    stp_check_en = 1'b0;
    dat_samp_en = 1'b0;
    edge_bit_en = 1'b0;
    deser_en = 1'b0;
    data_valid = 1'b0;

    case(current_state)
        IDLE: begin

        end
        START: begin
            strt_check_en = 1'b1;
            dat_samp_en = 1'b1;
            edge_bit_en = 1'b1;


        end
        DATA: begin
            dat_samp_en = 1'b1;
            edge_bit_en = 1'b1;
            if(prescale == 6'd4) begin
                deser_en = (edge_cnt == (prescale >> 1) + 5'd1);
            end
            else begin
                deser_en = (edge_cnt == (prescale >> 1) + 5'd3);
            end
            data_valid = 1'b0;
        end
        PARITY: begin
            par_check_en = 1'b1;
            dat_samp_en = 1'b1;
            edge_bit_en = 1'b1;
        end
        STOP: begin
            stp_check_en = 1'b1;
            dat_samp_en = 1'b1;
            edge_bit_en = 1'b1;
            if((edge_cnt == prescale - 1'b1) && (!PAR_EN || !par_err) && !stp_err) begin
                data_valid = 1'b1;
            end
        end
        default: begin

        end
    endcase
end

endmodule