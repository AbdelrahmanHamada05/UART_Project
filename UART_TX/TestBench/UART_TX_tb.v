`timescale 1ns/1ps

module UART_TX_tb;

    localparam CLK_PERIOD = 5;

    reg CLK;
    reg RST;
    reg PAR_EN;
    reg PAR_TYP;
    reg DATA_VALID;
    reg [7:0] P_DATA;

    wire TX_OUT;
    wire BUSY;

    UART_TX DUT (
        .CLK(CLK),
        .RST(RST),
        .PAR_EN(PAR_EN),
        .PAR_TYP(PAR_TYP),
        .DATA_VALID(DATA_VALID),
        .P_DATA(P_DATA),
        .TX_OUT(TX_OUT),
        .BUSY(BUSY)
    );

    initial begin
        CLK = 1'b0;
        forever #(CLK_PERIOD / 2) CLK = ~CLK;
    end

    task check_frame;
        input [7:0] data;
        input parity_enable;
        input parity_type;

        reg [10:0] expected_frame;
        reg expected_parity;
        integer frame_length;
        integer i;

        begin
            expected_frame = 11'h7FF;
            expected_frame[0] = 1'b0;
            expected_frame[8:1] = data;

            expected_parity = parity_type ? (~^data) : (^data);

            if (parity_enable) begin
                expected_frame[9] = expected_parity;
                expected_frame[10] = 1'b1;
                frame_length = 11;
            end
            else begin
                expected_frame[9] = 1'b1;
                frame_length = 10;
            end

            // Present a one-cycle request while the transmitter is idle.
            @(negedge CLK);
            P_DATA = data;
            PAR_EN = parity_enable;
            PAR_TYP = parity_type;
            DATA_VALID = 1'b1;

            @(posedge CLK);
            @(negedge CLK);

            // Change all transaction inputs immediately after acceptance.
            // The active frame must still use the values that were latched.
            DATA_VALID = 1'b0;
            P_DATA = ~data;
            PAR_EN = ~parity_enable;
            PAR_TYP = ~parity_type;

            if (BUSY !== 1'b1)
                $fatal(1, "BUSY did not assert after DATA_VALID for data %h", data);

            // UART symbols are LSB first and each symbol lasts one CLK.
            if (TX_OUT !== expected_frame[0])
                $fatal(1, "Start bit mismatch for data %h", data);

            for (i = 1; i < frame_length; i = i + 1) begin
                @(negedge CLK);
                if (TX_OUT !== expected_frame[i])
                    $fatal(1,
                        "Frame mismatch for data %h at symbol %0d: expected %b, got %b",
                        data, i, expected_frame[i], TX_OUT);
            end

            for (i = 0; (BUSY !== 1'b0) && (i < 3); i = i + 1)
                @(posedge CLK);
            if (BUSY !== 1'b0)
                $fatal(1, "BUSY did not return low after data %h", data);

            $display("[PASS] data=%h parity_enable=%b parity_type=%b",
                     data, parity_enable, parity_type);
        end
    endtask

    initial begin
        RST = 1'b0;
        PAR_EN = 1'b0;
        PAR_TYP = 1'b0;
        DATA_VALID = 1'b0;
        P_DATA = 8'h00;

        repeat (2) @(negedge CLK);
        RST = 1'b1;
        repeat (2) @(negedge CLK);

        check_frame(8'hA5, 1'b0, 1'b0);
        check_frame(8'hF3, 1'b1, 1'b1);
        check_frame(8'hBA, 1'b1, 1'b0);
        check_frame(8'h13, 1'b1, 1'b1);
        check_frame(8'h45, 1'b1, 1'b0);

        $display("UART_TX_tb: ALL TESTS PASSED");
        $finish;
    end

endmodule