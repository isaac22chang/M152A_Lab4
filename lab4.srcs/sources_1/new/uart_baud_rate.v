`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 02:33:35 PM
// Design Name: 
// Module Name: uart_baud_rate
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


module uart_baud_rate #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input clk,
    input reset,
    output baud_tick
    );
    
    localparam integer OVERSAMPLE = 16;
    localparam integer MAX_COUNT = CLK_FREQ / (BAUD_RATE * OVERSAMPLE); // clock cycles per tick
    localparam integer COUNTER_WIDTH = (MAX_COUNT > 1) ? $clog2(MAX_COUNT) : 1;
    
    reg [COUNTER_WIDTH - 1:0] counter;
    
    always @(posedge reset or posedge clk) begin
        if (reset)
            counter <= 0;
        else if (counter == MAX_COUNT - 1)
            counter <= 0;
        else
            counter <= counter + 1;
    end
    
    assign baud_tick = (counter == MAX_COUNT - 1);
   
endmodule
