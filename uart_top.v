`timescale 1ns / 1ps

module uart_top(
    input clk,
    input rst,
    input RsRx,
    output RsTx,

    output [6:0] seg,
    output dp,
    output [3:0] an
);

    parameter CLKS_PER_BIT = 868;

    wire [7:0] rx_data;
    wire rx_done;
    wire tx_busy;

    reg tx_start;
    reg [7:0] tx_data;

    reg [7:0] display_data;

    //Receiver
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) receiver (
        .clk(clk),
        .rst(rst),
        .rx(RsRx),
        .data_out(rx_data),
        .rx_done(rx_done)
    );

    //Transmitter
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) transmitter (
        .clk(clk),
        .rst(rst),
        .wr_en(tx_start),
        .data_in(tx_data),
        .tx(RsTx),
        .busy(tx_busy)
    );

    // Store received 
    always @(posedge clk) begin

        if(rst) begin
            tx_start <= 0;
            tx_data <= 0;
            display_data <= 0;
        end

        else begin

            tx_start <= 0;

            if(rx_done) begin
                display_data <= rx_data;
            end

            if(rx_done && !tx_busy) begin
                tx_data <= rx_data;
                tx_start <= 1;
            end

        end
    end

    // Seven segment display
    uart_display display_unit(
        .clk(clk),
        .data(display_data),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

endmodule
