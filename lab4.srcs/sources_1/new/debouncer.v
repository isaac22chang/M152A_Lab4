`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 02:21:14 PM
// Design Name: 
// Module Name: debouncer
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


module debouncer(
    input clk,
    input async_reset,
    output reg sync_reset = 1'b0
    );
    
    (* ASYNC_REG = "TRUE" *) reg sync_ff1_reset = 0;
    (* ASYNC_REG = "TRUE" *) reg sync_ff2_reset = 0;
    
    always @(posedge clk) begin
        sync_ff1_reset <= async_reset;
        sync_ff2_reset <= sync_ff1_reset;
    end
    
    
    // generating 400 Hz clock tick from 100 MHz master clk
    localparam EN_FREQ = 400;
    localparam MAX_COUNT = (100_000_000 / EN_FREQ);
    reg [$clog2(MAX_COUNT)-1:0] counter = 0;
    wire tick = (counter == MAX_COUNT-1);
    
    always @(posedge clk) begin
        if (tick)
            counter <= 0;
        else 
            counter <= counter + 1;
    end
    
    reg [2:0] debounce_history_reset = 0;
     
    
    always @(posedge clk) begin
       if (tick) begin
           debounce_history_reset <= {debounce_history_reset[1:0], sync_ff2_reset};
                       
           if (debounce_history_reset == 3'b111) begin
               sync_reset <= 1'b1;
           end
           else if (debounce_history_reset == 3'b000) begin
               sync_reset <= 1'b0;
           end
       end
    end
    
endmodule
