`timescale 1ns / 1ps

module uart_rx(
    input clk,
    input rst,
    input rx,
    output reg [7:0] data_out,
    output reg rx_done
);

    parameter CLKS_PER_BIT = 868;

    parameter IDLE  = 2'b00,
              START = 2'b01,
              DATA  = 2'b10,
              STOP  = 2'b11;

    reg [1:0] state = IDLE;
    reg [7:0] data;
    reg [2:0] index;
    reg [15:0] count;

    always @(posedge clk) begin

        if(rst) begin
            state <= IDLE;
            data <= 0;
            index <= 0;
            count <= 0;
            data_out <= 0;
            rx_done <= 0;
        end

        else begin

            rx_done <= 0;

            case(state)

                IDLE:
                begin
                    count <= 0;
                    if(rx == 0) begin
                        state <= START;
                    end
                end

                START:
                begin
                    if(count == (CLKS_PER_BIT/2)-1) begin
                        if(rx == 0) begin
                            count <= 0;
                            index <= 0;
                            state <= DATA;
                        end
                        else begin
                            state <= IDLE;
                            count <= 0;
                        end
                    end
                    else
                        count <= count + 1'b1;
                end

                DATA:
                begin
                    if(count == CLKS_PER_BIT-1) begin
                        count <= 0;
                        data[index] <= rx;

                        if(index == 3'h7)
                            state <= STOP;
                        else
                            index <= index + 1'b1;
                    end
                    else
                        count <= count + 1'b1;
                end

                STOP:
                begin
                    if(count == CLKS_PER_BIT-1) begin
                        count <= 0;

                        if(rx == 1'b1) begin
                            data_out <= data;
                            rx_done <= 1;
                        end

                        state <= IDLE;
                    end
                    else
                        count <= count + 1'b1;
                end

                default:
                begin
                    state <= IDLE;
                    count <= 0;
                end

            endcase
        end
    end

endmodule
