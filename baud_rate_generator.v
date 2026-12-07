
`timescale 1ns / 1ps

module baud_rate_generator(
    input clk,
    input rst,
    input restart,
    output tick,
    output mid_tick
);

    parameter CLKS_PER_BIT = 868;

    reg [15:0] count = 0;

    assign tick = (count == CLKS_PER_BIT-1);
    assign mid_tick = (count == CLKS_PER_BIT/2);

    always @(posedge clk)
    begin
        if (rst)
            count <= 0;

        else if (restart)
            count <= 0;

        else if (tick)
            count <= 0;

        else
            count <= count + 1'b1;
    end

endmodule
