`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 03:01:12 PM
// Design Name: 
// Module Name: uart_rx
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


module uart_rx(
        input clk,
        input reset,
        input baud_tick,
        
        input i_rx,
        output reg [7:0] o_rx_byte,
        output reg o_rx_valid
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
    
    
    // 2 stage flip flop synchronizer for RX bit
    (* ASYNC_REG = "TRUE" *) reg sync_ff1_rx = 1'b1;
    (* ASYNC_REG = "TRUE" *) reg sync_ff2_rx = 1'b1;
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            sync_ff1_rx <= 1;
            sync_ff2_rx <= 1;
        end 
        else begin
            sync_ff1_rx <= i_rx;
            sync_ff2_rx <= sync_ff1_rx;
        end
    end
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            bit_count <= 0;
            tick_count <= 0;
            data_reg <= 8'b00000000;
            o_rx_byte <= 8'b00000000;
            o_rx_valid <= 1'b0;
        end
        else begin
            o_rx_valid <= 1'b0;
            
            case (state)
                IDLE: begin
                    if (sync_ff2_rx == 0) begin
                        state <= START;
                        tick_count <= 0;
                    end
                end
                START: begin
                    if (baud_tick) begin
                        if (tick_count == 7) begin
                            tick_count <= 0;
                            
                            if (sync_ff2_rx == 0) begin
                                state <= DATA;
                                bit_count <= 0;
                            end
                            else begin
                                state <= IDLE;
                            end
                        end
                        else 
                            tick_count <= tick_count + 1;
                    end
                end
                DATA: begin
                    if (baud_tick) begin
                        if (tick_count == 15) begin
                            tick_count <= 0;
                            
                            data_reg[bit_count] <= sync_ff2_rx;
                            
                            if (bit_count == 7)
                                state <= STOP;
                            else    
                                bit_count <= bit_count + 1;
                        end
                        else
                            tick_count <= tick_count + 1;
                    end
                end
                STOP: begin
                    if (baud_tick) begin
                        if (tick_count == 15) begin
                            tick_count <= 0;
                            state <= IDLE;
                            
                            if (sync_ff2_rx == 1) begin
                                o_rx_byte <= data_reg;
                                o_rx_valid <= 1;
                            end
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
