`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2026 03:17:55 PM
// Design Name: 
// Module Name: nn_top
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

`timescale 1ns / 1ps

module nn_top (
    input wire clk,
    input wire rst,
    
    input wire pixel_we,
    input wire [9:0] pixel_write_addr,
    input wire [7:0] pixel_write_data,
    
    input wire start,
    output wire [3:0] prediction,
    output wire done,
    output wire busy
);
    
    wire [9:0] activation_addr;
    wire [12:0] weight_addr;
    wire [2:0] bias_addr;
    wire layer_select;
    
    wire [7:0] activation_data;
    wire [63:0] weight_data;
    wire [255:0] bias_data;
    wire hidden_we;
    wire [4:0] hidden_addr;
    wire [7:0] hidden_data;
    
    nn_memory memory_inst (
        .clk(clk),
        
        .pixel_we(pixel_we),
        .pixel_write_addr(pixel_write_addr),
        .pixel_write_data(pixel_write_data),
        
        .activation_addr(activation_addr),
        .layer_select(layer_select),
        .activation_data(activation_data),
        
        .weight_addr(weight_addr),
        .weight_data(weight_data),
        
        .bias_addr(bias_addr),
        .bias_data(bias_data),
        
        .hidden_we(hidden_we),
        .hidden_addr(hidden_addr),
        .hidden_data(hidden_data)
    );
    
    nn_controller controller_inst (
        .clk(clk),
        .rst(rst),
        .start(start),
        
        .activation_addr(activation_addr),
        .weight_addr(weight_addr),
        .bias_addr(bias_addr),
        .layer_select(layer_select),
        
        .activation_data(activation_data),
        .weight_data(weight_data),
        .bias_data(bias_data),
        
        .hidden_we(hidden_we),
        .hidden_addr(hidden_addr),
        .hidden_data(hidden_data),
        
        .prediction(prediction),
        .done(done),
        .busy(busy)
    );

endmodule

