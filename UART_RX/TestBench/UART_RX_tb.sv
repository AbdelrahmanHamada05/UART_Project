`timescale 1ns/1ps

module UART_RX_tb();

reg CLK, RST, RX_IN;
reg [5:0] prescale;
reg PAR_EN, PAR_TYP;

wire [7:0] P_DATA;
wire Parity_Error;
wire Stop_Error;
wire data_valid;

real RX_CLK_PERIOD;
localparam real TX_CLK_PERIOD = 8680.55;

UART_RX DUT(
    .CLK(CLK),
    .RST(RST),
    .RX_IN(RX_IN),
    .prescale(prescale),
    .PAR_EN(PAR_EN),
    .PAR_TYP(PAR_TYP),

    .P_DATA(P_DATA),
    .Parity_Error(Parity_Error),
    .Stop_Error(Stop_Error),
    .data_valid(data_valid)
);

initial begin
    CLK = 1'b0;
    wait (RX_CLK_PERIOD > 0.0);
    forever begin
        #(RX_CLK_PERIOD / 2.0);
        CLK = ~CLK;
    end
end

task wait_for_data_valid;
    integer wait_cycles;
    begin
        wait_cycles = 0;
        while ((data_valid !== 1'b1) && (wait_cycles < (prescale + 6))) begin
            @(posedge CLK);
            wait_cycles = wait_cycles + 1;
        end
        if (data_valid !== 1'b1) begin
            $fatal(1, "UART_RX timed out waiting for data_valid (prescale=%0d)", prescale);
        end
    end
endtask

task send_frames;
    input [7:0] data;
    input par_en;
    input par_typ;

    reg parity;
    integer i;

    parity = (par_typ? (~^data) : (^data));

    RX_IN = 1'b0;
    #(TX_CLK_PERIOD);

    for(i = 0; i < 8; i = i + 1) begin
       RX_IN = data[i];
       #(TX_CLK_PERIOD); 
    end

    if(par_en) begin
        RX_IN = parity;
        #(TX_CLK_PERIOD);
    end

    RX_IN = 1'b1;

    wait_for_data_valid();
    
endtask

task send_frames_cons;
    input [7:0] data;
    input par_en;
    input par_typ;

    reg parity;
    integer i;

    parity = (par_typ? (~^data) : (^data));

    RX_IN = 1'b0;
    #(TX_CLK_PERIOD);

    for(i = 0; i < 8; i = i + 1) begin
       RX_IN = data[i];
       #(TX_CLK_PERIOD); 
    end

    if(par_en) begin
        RX_IN = parity;
        #(TX_CLK_PERIOD);
    end
    RX_IN = 1'b1;
    wait_for_data_valid();
    RX_IN = 1'b0;
    if(P_DATA == data && !Parity_Error && !Stop_Error) begin
        $display("[PASS] Received 0x%b accurately.", P_DATA);
    end
    else begin
        $fatal(1, "UART_RX mismatch: expected %h, received %h, ParErr=%b, StpErr=%b",
               data, P_DATA, Parity_Error, Stop_Error);
    end
endtask

initial begin
    RST = 1'b0;
    RX_IN = 1'b1;
    PAR_EN = 1'b0;
    PAR_TYP = 1'b0;
    prescale = 6'd8;
    RX_CLK_PERIOD = TX_CLK_PERIOD / 8.0;

    #100;
        RST = 1'b1;
    #200;

    $display("\n--- Test 1: Prescale = 8 | Data: 0x11011010 | Even Parity ---");
    prescale = 6'd8;
    RX_CLK_PERIOD = TX_CLK_PERIOD / 8.0;
    PAR_EN = 1'b1;
    PAR_TYP = 1'b0;

    send_frames(8'b11011010, PAR_EN, PAR_TYP);


    if(P_DATA == 8'b11011010 && !Parity_Error && !Stop_Error) begin
        $display("[PASS] Prescale 8: Received 0x%b accurately.", P_DATA);
    end
    else begin
        $fatal(1, "Prescale 8 even-parity frame mismatch: received %h, ParErr=%b, StpErr=%b",
               P_DATA, Parity_Error, Stop_Error);
    end

    #(TX_CLK_PERIOD * 2);


    $display("\n--- Test 2: Prescale = 16 | Data: 0x01101100 | Odd Parity ---");
    prescale = 6'd16;
    RX_CLK_PERIOD = TX_CLK_PERIOD / 16.0;
    PAR_EN = 1'b1;
    PAR_TYP = 1'b1;

    send_frames(8'b01101100, PAR_EN, PAR_TYP);


    if(P_DATA == 8'b01101100 && !Parity_Error && !Stop_Error) begin
        $display("[PASS] Prescale 16: Received 0x%b accurately.", P_DATA);
    end
    else begin
        $fatal(1, "Prescale 16 odd-parity frame mismatch: received %h, ParErr=%b, StpErr=%b",
               P_DATA, Parity_Error, Stop_Error);
    end

    #(TX_CLK_PERIOD * 2);
    $display("\n--- Test 3: Prescale = 32 | Data: 0xF4 | Odd Parity ---");
    prescale = 6'd32;
    RX_CLK_PERIOD = TX_CLK_PERIOD / 32.0;
    PAR_EN = 1'b1;
    PAR_TYP = 1'b1;

    send_frames(8'hF4, PAR_EN, PAR_TYP);


    if(P_DATA == 8'hF4 && !Parity_Error && !Stop_Error) begin
        $display("[PASS] Prescale 32: Received 0x%b accurately.", P_DATA);
    end
    else begin
        $fatal(1, "Prescale 32 odd-parity frame mismatch: received %h, ParErr=%b, StpErr=%b",
               P_DATA, Parity_Error, Stop_Error);
    end

    #(TX_CLK_PERIOD * 2);
    $display("\n--- Test 4: Prescale = 8 | Data: 0xA5 | No Parity ---");
    prescale = 6'd8;
    RX_CLK_PERIOD = TX_CLK_PERIOD / 8.0;
    PAR_EN = 1'b0;
    PAR_TYP = 1'b0;

    send_frames(8'hA5, PAR_EN, PAR_TYP);


    if(P_DATA == 8'hA5 && !Parity_Error && !Stop_Error) begin
        $display("[PASS] Prescale 8: Received 0x%b accurately.", P_DATA);
    end
    else begin
        $fatal(1, "Prescale 8 no-parity frame mismatch: received %h, ParErr=%b, StpErr=%b",
               P_DATA, Parity_Error, Stop_Error);
    end

    #(TX_CLK_PERIOD * 2);

    $display("\n--- Test 5: Prescale = 4 | Data: 0x69 | Even Parity ---");
    prescale = 6'd4;
    RX_CLK_PERIOD = TX_CLK_PERIOD / 4.0;
    PAR_EN = 1'b1;
    PAR_TYP = 1'b0;

    send_frames(8'h69, PAR_EN, PAR_TYP);

    if (P_DATA == 8'h69 && !Parity_Error && !Stop_Error) begin
        $display("[PASS] Prescale 4: Received 0x%b accurately.", P_DATA);
    end
    else begin
        $fatal(1, "Prescale 4 even-parity frame mismatch: received %h, ParErr=%b, StpErr=%b",
               P_DATA, Parity_Error, Stop_Error);
    end

    #(TX_CLK_PERIOD * 2);

    prescale = 6'd16;
    RX_CLK_PERIOD = TX_CLK_PERIOD / 16.0;
    PAR_EN = 1'b1;
    PAR_TYP = 1'b1;

    send_frames_cons(8'hA5, PAR_EN, PAR_TYP);
    send_frames_cons(8'h56, PAR_EN, PAR_TYP);
    send_frames_cons(8'h09, PAR_EN, PAR_TYP);

    #1000
    $finish;
end

initial begin
    $monitor("T=%0t | State=%0d | bit_cnt=%0d | edge_cnt=%0d | glitch=%b | par_err=%b | stp_err=%b | valid=%b", 
             $time, DUT.fsm.current_state, DUT.bit_cnt, DUT.edge_cnt, 
             DUT.strt_glitch, Parity_Error, Stop_Error, data_valid);
end

endmodule