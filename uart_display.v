`timescale 1ns / 1ps

module uart_display(
    input clk,
    input [7:0] data,
    output reg [6:0] seg,
    output reg dp,
    output reg [3:0] an
);

    reg [15:0] refresh;
    reg [3:0] digit;

    wire [6:0] decoded_seg;

    // Display refresh counter
    always @(posedge clk) begin
        refresh <= refresh + 1'b1;
    end

    always @(*) begin

        if(refresh[15] == 0) begin
            digit = data[3:0];
            an = 4'b1110;
        end

        else begin
            digit = data[7:4];
            an = 4'b1101;
        end

    end

    // Seven segment decoder
    seven_seg decoder(
        .digit(digit),
        .seg(decoded_seg)
    );

    // Display outputs
    always @(*) begin
        seg = decoded_seg;
        dp = 1'b1;
    end

endmodule
