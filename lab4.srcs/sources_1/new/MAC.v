`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/12/2026 02:51:24 PM
// Design Name: 
// Module Name: MAC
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


module MAC(
    input wire clk,
    input wire rst,
    input wire valid,
    input wire first,
    input wire last,
    input wire [7:0] activation,
    input wire [63:0] weights,
    input wire [255:0] biases,
    output wire [255:0] sums,
    output reg done
    );
    
    wire signed[8:0] x;
    assign x = $signed({1'b0, activation});
    
    genvar lane;
    generate
        for(lane = 0; lane < 8; lane = lane + 1) begin : mac_lane
            reg signed [31:0] acc;
            wire signed [7:0] weight;
            wire signed [31:0] bias;
            wire signed [16:0] product;
            wire signed [31:0] base;
            
            assign weight = $signed(weights[8*lane +: 8]);
            assign bias = $signed(biases[32*lane +: 32]);
            assign product = x * weight;
            assign base = first ? bias : acc;
            
            always @(posedge clk) begin
                if(rst)
                    acc <= 32'sd0;
                else if (valid)
                    acc <= base + product;                    
            end
            assign sums[32*lane +: 32] = acc;
        end
    endgenerate
    
    always @(posedge clk) begin
        if(rst)
            done <= 1'b0;
        else
            done <= valid && last;
    end
endmodule 
