`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2026 02:18:45 PM
// Design Name: 
// Module Name: seven_segment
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


module seven_segment(
    input [7:0] digit,
    output reg [6:0] seg,
    output [3:0] an,
    output dp // decimal point
    );
    
    assign dp = 1'b1; // turn off decimal point
    assign an = 4'b1110; // only turn on rightmost digit
    
    always @(*) begin
        case (digit)
            8'd0: seg = 7'b1000000;
            8'd1: seg = 7'b1111001;
            8'd2: seg = 7'b0100100;
            8'd3: seg = 7'b0110000;
            8'd4: seg = 7'b0011001;
            8'd5: seg = 7'b0010010;
            8'd6: seg = 7'b0000010;
            8'd7: seg = 7'b1111000;
            8'd8: seg = 7'b0000000;
            8'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
     end
    
endmodule
