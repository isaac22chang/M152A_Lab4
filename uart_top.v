`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 02:29:49 PM
// Design Name: 
// Module Name: uart_top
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


module uart_top(
        input clk,
        input reset,
        
        input i_rx, //   UART serial recieve line
        output [7:0] o_rx_byte, // recieved UART data (1 byte)
        output o_rx_valid, // indicates a new byte has been proccessed and valid
        
        input [7:0] i_tx_byte, //  parallel data to transmit (1 byte)
        input i_tx_start, // signals i_tx_byte should be captured for transmission
        output o_tx, // UART serial transmit line
        output o_tx_busy // indicates module is busy transmitting a request
    );
    
    wire baud_tick;
    
    uart_baud_rate #(.CLK_FREQ(100_000_000), .BAUD_RATE(9600)) u_uart_baud_rate (
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick)
    );
    
    uart_rx u_uart_rx (
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick),
        .i_rx(i_rx),
        .o_rx_byte(o_rx_byte),
        .o_rx_valid(o_rx_valid)
    );
    
    uart_tx u_uart_tx (
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick),
        .i_tx_byte(i_tx_byte),
        .i_tx_start(i_tx_start),
        .o_tx(o_tx),
        .o_tx_busy(o_tx_busy)
    
    );
    
endmodule
