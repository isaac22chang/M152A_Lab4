`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2026 02:09:24 PM
// Design Name: 
// Module Name: uart_tx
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


module uart_tx(
    input clk,
    input reset,
    input baud_tick,
    
    input [7:0] i_tx_byte, 
    input i_tx_start,
    output reg o_tx,
    output reg o_tx_busy
    );
    
    reg [7:0] data_reg = 8'b00000000; // temporary data register
    reg [2:0] bit_count = 0;
    reg [3:0] tick_count = 0;
    
    // FSM States
    localparam IDLE = 2'b00;
    localparam START = 2'b01;
    localparam DATA = 2'b10;
    localparam STOP = 2'b11;
    
    reg [1:0] state = IDLE;
    
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            bit_count <= 0;
            tick_count <= 0;
            data_reg <= 8'b00000000;
            o_tx <= 1'b1;
            o_tx_busy <= 1'b0;
        end
        else begin
            
            case (state)
                IDLE: begin
                    o_tx_busy <= 0;
                    o_tx <= 1'b1;
                    if (i_tx_start) begin
                        state <= START;
                        data_reg <= i_tx_byte;
                        o_tx_busy <= 1;
                        tick_count <= 0;
                        bit_count <= 0;
                    end
                end
                START: begin
                    o_tx <= 1'b0;
                    if (baud_tick) begin
                        if (tick_count == 15) begin
                            state <= DATA;
                            tick_count <= 0;
                        end
                        else
                            tick_count <= tick_count + 1;
                    end
                end
                DATA: begin
                    o_tx <= data_reg[bit_count];
                    if (baud_tick) begin
                        if (tick_count == 15) begin
                            tick_count <= 0;
                            
                            if (bit_count == 7) begin
                                state <= STOP;
                            end
                            else
                                bit_count <=  bit_count + 1;
                            
                        end
                        else
                            tick_count <= tick_count + 1;
                            
                    end
                end
                STOP: begin
                   o_tx <= 1;
                   if (baud_tick) begin
                       if (tick_count == 15) begin
                           tick_count <= 0;
                           o_tx_busy <= 0;
                           state <= IDLE;
                       end
                       else
                           tick_count <= tick_count + 1;
                   end
                    
                end
                default: state <= IDLE;
            endcase
        end
    end
    
endmodule
