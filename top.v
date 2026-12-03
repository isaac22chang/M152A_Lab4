`timescale 1ns / 1ps

module top(
    input clk,
    input reset,
    input i_rx,
    output o_tx,
    output [6:0] seg,
    output [3:0] an,
    output dp
);

    wire sync_reset;

    wire [7:0] rx_byte;
    wire rx_valid;

    wire [7:0] tx_byte;
    wire tx_start;
    wire tx_busy;

    wire pixel_we;
    wire [9:0] pixel_write_addr;
    wire [7:0] pixel_write_data;

    reg [9:0] pixel_count;
    reg start;

    wire [3:0] prediction;
    wire done;
    wire busy;

    debouncer u_debouncer (
        .clk(clk),
        .async_reset(reset),
        .sync_reset(sync_reset)
    );

    uart_top u_uart_top (
        .clk(clk),
        .reset(sync_reset),
        .i_rx(i_rx),
        .o_rx_byte(rx_byte),
        .o_rx_valid(rx_valid),
        .i_tx_byte(tx_byte),
        .i_tx_start(tx_start),
        .o_tx(o_tx),
        .o_tx_busy(tx_busy)
    );

    assign pixel_we = rx_valid && !busy &&
                      !start && !sync_reset;

    assign pixel_write_addr = pixel_count;
    assign pixel_write_data = rx_byte;

    always @(posedge clk) begin
        if (sync_reset) begin
            pixel_count <= 0;
            start <= 0;
        end
        else begin
            start <= 0;

            if (pixel_we) begin
                if (pixel_count == 10'd783) begin
                    pixel_count <= 0;
                    start <= 1;
                end
                else begin
                    pixel_count <= pixel_count + 1'b1;
                end
            end
        end
    end

    nn_top u_nn_top (
        .clk(clk),
        .rst(sync_reset),
        .pixel_we(pixel_we),
        .pixel_write_addr(pixel_write_addr),
        .pixel_write_data(pixel_write_data),
        .start(start),
        .prediction(prediction),
        .done(done),
        .busy(busy)
    );

    assign tx_byte = {4'b0, prediction};
    assign tx_start = done && !tx_busy;

    seven_segment u_seven_segment (
        .digit(tx_byte),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

endmodule
