`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/17/2026 03:11:05 PM
// Design Name: 
// Module Name: nn_controller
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


module nn_controller(
        input wire clk,
        input wire rst,
        input wire start,
        output wire [9:0] activation_addr,
        output wire [12:0] weight_addr,
        output wire [2:0] bias_addr,
        output wire layer_select,
        
        input wire [7:0] activation_data,
        input wire [63:0] weight_data,
        input wire [255:0] bias_data,
        output wire hidden_we,
        output wire [4:0] hidden_addr,
        output wire [7:0] hidden_data,
        
        output reg [3:0] prediction,
        output reg done,
        output reg busy
    );
    
    localparam IDLE = 3'd0;
    localparam READ_MEM = 3'd1;
    localparam WAIT_MEM = 3'd2;
    localparam MAC_FEED = 3'd3;
    localparam MAC_CHECK = 3'd4;
    localparam STORE = 3'd5;
    localparam NEXT_GROUP = 3'd6;
    localparam FINISH = 3'd7;
    
    reg [2:0] state;
    reg layer;
    
    reg [1:0] group_idx;
    reg [9:0] input_idx;
    reg [2:0] lane_idx;
    
    assign layer_select = layer;
    
    assign activation_addr = input_idx;
    
    assign weight_addr = 
        (!layer)
        ? ({11'd0, group_idx} * 13'd784 + input_idx)
        : (13'd3136 + {11'd0, group_idx} * 13'd32 + input_idx);
        
    assign bias_addr =
        (!layer)
        ? {1'b0,group_idx}
        : (3'd4 + {1'b0, group_idx});
        
    wire mac_valid;
    wire mac_first;
    wire mac_last;
    
    wire [255:0] mac_sums;
    wire mac_done;
    assign mac_valid = (state == MAC_FEED);
    
    assign mac_first = mac_valid && (input_idx == 0);
    
    assign mac_last = mac_valid && ((!layer && input_idx == 10'd783) || (layer && input_idx == 10'd31)); 
    
    MAC mac_inst (
        .clk(clk),
        .rst(rst),
        .valid(mac_valid),
        .first(mac_first),
        .last(mac_last),
        .activation(activation_data),
        .weights(weight_data),
        .biases(bias_data),    
        .sums(mac_sums),
        .done(mac_done)    
    );
    
    wire signed [31:0] selected_sum;
    assign selected_sum = $signed(mac_sums[32*lane_idx +: 32]);
    
    parameter integer SHIFT = 10;
    
    wire signed[31:0] relu_sum;
    wire [31:0] scaled_sum;
    wire [7:0] quantized;
    assign relu_sum = (selected_sum < 0) ? 32'sd0 : selected_sum;
    
    assign scaled_sum = $unsigned(relu_sum) >> SHIFT;
    
    assign quantized = (scaled_sum > 32'd255) ? 8'd255 : scaled_sum[7:0];
    
    assign hidden_we = (state == STORE) && !layer;
    assign hidden_addr = {group_idx,lane_idx};
    assign hidden_data = quantized;
        
    
    reg signed[31:0] max_score;
    reg [3:0] max_digit;
    wire [4:0] output_neuron_idx;
    
    assign output_neuron_idx = {group_idx, lane_idx};
    
    always @(posedge clk) begin
        if(rst) begin
            state <= IDLE;
            layer <= 1'b0;
            group_idx <= 0;
            input_idx <= 0;
            lane_idx <= 0;
            prediction <= 0;
            done <= 0;
            busy <= 0;
            
            max_score <= 32'sh80000000;
        end
            else begin
                done <= 1'b0;
            case (state)
                IDLE: begin
                    busy <= 1'b0;
                    if(start) begin
                        busy <= 1'b1;
                        layer <= 1'b0;
                        group_idx <= 0;
                        input_idx <= 0;
                        lane_idx <= 0;
                        max_score <= 32'sh80000000;
                        max_digit <= 0;
                        state <= READ_MEM;
                    end
              end
              READ_MEM: begin
              state <= WAIT_MEM;
              end

              WAIT_MEM: begin
                  state <= MAC_FEED;
              end

              MAC_FEED: begin
                  state <= MAC_CHECK;
              end

              MAC_CHECK: begin
                  if (mac_done) begin
                      lane_idx <= 0;
                      state <= STORE;
                  end
                  else begin
                      input_idx <= input_idx + 1'b1;
                      state <= READ_MEM;
                  end
              end

              STORE: begin
                  if (layer) begin
                      if (output_neuron_idx < 5'd10) begin
                          if (selected_sum > max_score) begin
                              max_score <= selected_sum;
                              max_digit <= output_neuron_idx[3:0];
                          end
                      end
                  end

                  if (lane_idx == 3'd7) begin
                      state <= NEXT_GROUP;
                  end
                  else begin
                      lane_idx <= lane_idx + 1'b1;
                  end
              end

              NEXT_GROUP: begin
                  input_idx <= 0;
                  lane_idx <= 0;

                  if (!layer) begin
                      if (group_idx == 2'd3) begin
                          layer <= 1'b1;
                          group_idx <= 0;
                      end
                      else begin
                          group_idx <= group_idx + 1'b1;
                      end

                      state <= READ_MEM;
                  end
                  else begin
                      if (group_idx == 2'd1) begin
                        state <= FINISH;
                      end
                      else begin
                          group_idx <= group_idx + 1'b1;
                          state <= READ_MEM;
                      end
                  end
              end
              
              FINISH: begin
                  prediction <= max_digit;
                  busy <= 1'b0;
                  done <= 1'b1;
                  state <= IDLE;
              end

              default: begin
                  state <= IDLE;
              end

          endcase
      end
    end          
endmodule
