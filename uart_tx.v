
`timescale 1ns / 1ps

module uart_tx(
    input clk,
    input wr_en,
    input rst,
    input [7:0] data_in,
    output reg tx,
    output busy
);

    parameter CLKS_PER_BIT = 868;

    parameter IDLE  = 2'b00,
              START = 2'b01,
              DATA  = 2'b10,
              STOP  = 2'b11;

    reg [1:0] state = IDLE;
    reg [7:0] data;
    reg [2:0] index;

    wire en;
    reg restart;

    baud_gen #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) baud (
        .clk(clk),
        .rst(rst),
        .restart(restart),
        .tick(en),
        .mid_tick()
    );

    always @(posedge clk) begin

        if(rst) begin
            tx <= 1'b1;
            state <= IDLE;
            index <= 0;
            data <= 0;
            restart <= 0;
        end

        else begin

            restart <= 0;

            case(state)

                IDLE:
                begin
                    tx <= 1'b1;

                    if(wr_en) begin
                        state <= START;
                        data <= data_in;
                        index <= 0;
                        restart <= 1;
                    end
                end

                START:
                begin
                    if(en) begin
                        tx <= 1'b0;
                        state <= DATA;
                    end
                end

                DATA:
                begin
                    if(en) begin
                        tx <= data[index];

                        if(index == 3'h7)
                            state <= STOP;
                        else
                            index <= index + 1'b1;
                    end
                end

                STOP:
                begin
                    if(en) begin
                        tx <= 1'b1;
                        state <= IDLE;
                    end
                end

                default:
                begin
                    tx <= 1'b1;
                    state <= IDLE;
                end

            endcase
        end
    end

    assign busy = (state != IDLE);

endmodule
