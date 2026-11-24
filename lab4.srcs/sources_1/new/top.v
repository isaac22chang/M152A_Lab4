`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2026 03:13:05 PM
// Design Name: 
// Module Name: top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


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
    
    
    // Connections to/from neural network
    wire [7:0] rx_byte; // from uart_top to neural network
    wire rx_valid; // from uart_top to neural network
    
    wire [7:0] tx_byte; // from neural network to uart_top (+ 7 segment display)
    wire tx_start; // from neural network to uart_top
    wire tx_busy; // from uart_top to neural network
    
    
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
    
    // neural network
    
    seven_segment u_seven_segment (
        .digit(tx_byte),
        .seg(seg),
        .an(an),
        .dp(dp)
    );
endmodule
