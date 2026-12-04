`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2026 02:53:15 PM
// Design Name: 
// Module Name: nn_memory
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

module nn_memory (
    input wire clk,

    input wire pixel_we,
    input wire [9:0] pixel_write_addr,
    input wire [7:0] pixel_write_data,

    input wire [9:0] activation_addr,
    input wire layer_select,
    output wire [7:0] activation_data,

    input wire [12:0] weight_addr,
    output reg [63:0] weight_data,

    input wire [2:0] bias_addr,
    output reg [255:0] bias_data,

    input wire hidden_we,
    input wire [4:0] hidden_addr,
    input wire [7:0] hidden_data
);

    reg [7:0] pixel_ram [0:783];
    reg [7:0] hidden_ram [0:31];

    reg [63:0] weight_rom [0:3199];
    reg [255:0] bias_rom [0:5];


    initial begin
        $readmemh("weights.mem", weight_rom);
        $readmemh("biases.mem", bias_rom);
    end

    reg [7:0] pixel_read_data;

    always @(posedge clk) begin
        if (pixel_we && pixel_write_addr < 10'd784)
            pixel_ram[pixel_write_addr] <= pixel_write_data;

        pixel_read_data <= pixel_ram[activation_addr];
    end


    reg [7:0] hidden_read_data;

    always @(posedge clk) begin
        if (hidden_we)
            hidden_ram[hidden_addr] <= hidden_data;

        hidden_read_data <= hidden_ram[activation_addr[4:0]];
    end


    assign activation_data =
        layer_select ? hidden_read_data : pixel_read_data;


    always @(posedge clk) begin
        weight_data <= weight_rom[weight_addr];
    end


    always @(posedge clk) begin
        bias_data <= bias_rom[bias_addr];
    end

endmodule

