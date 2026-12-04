`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 02:32:31 PM
// Design Name: 
// Module Name: top_tb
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

module top_tb;

    reg clk = 0;
    always #5 clk = ~clk;

    reg reset = 1;
    reg i_rx = 1;

    wire o_tx;
    wire [6:0] seg;
    wire [3:0] an;
    wire dp;

    localparam BIT_PERIOD = 104167;

    reg [7:0] pixels [0:39199];
    reg [7:0] expected_digits [0:49];
    reg [7:0] received_digit;

    integer i;
    integer rx_count = 0;
    integer errors = 0;

    top dut (
        .clk(clk),
        .reset(reset),
        .i_rx(i_rx),
        .o_tx(o_tx),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

    task send_byte;
        input [7:0] data;
        integer j;
        begin
            i_rx = 0;
            #(BIT_PERIOD);

            for (j = 0; j < 8; j = j + 1) begin
                i_rx = data[j];
                #(BIT_PERIOD);
            end

            i_rx = 1;
            #(BIT_PERIOD);
        end
    endtask

    task receive_byte;
        output [7:0] data;
        integer j;
        begin
            @(negedge o_tx);

            #(BIT_PERIOD / 2);

            if (o_tx !== 1'b0) begin
                $display("FAIL: Invalid start bit");
                $finish;
            end

            #(BIT_PERIOD);

            for (j = 0; j < 8; j = j + 1) begin
                data[j] = o_tx;
                #(BIT_PERIOD);
            end

            if (o_tx !== 1'b1) begin
                $display("FAIL: Invalid stop bit");
                $finish;
            end
        end
    endtask

    always @(posedge clk) begin
        if (dut.sync_reset) begin
            rx_count = 0;
        end
        else if (dut.pixel_we) begin
            if (rx_count >= 784) begin
                $display("FAIL: Extra pixel received");
                errors = errors + 1;
            end
            else if (dut.pixel_write_data !== pixels[rx_count] ||
                     dut.pixel_write_addr !== rx_count) begin
                $display("FAIL: Pixel mismatch at %0d", rx_count);
                errors = errors + 1;
            end

            rx_count = rx_count + 1;
        end
    end

    initial begin
        $readmemh("test_pixels.mem", pixels);
        $readmemh("expected_digits.mem", expected_digits);

        #15000000;
        reset = 0;
        #15000000;

        $display("Sending MNIST image through UART");

        fork
            begin
                for (i = 0; i < 784; i = i + 1) begin
                    send_byte(pixels[i]);

                    if ((i + 1) % 100 == 0)
                        $display("Sent %0d pixels", i + 1);
                end

                $display("Finished sending 784 pixels");
            end

            begin
                receive_byte(received_digit);
            end
        join

        $display("Pixels received: %0d", rx_count);
        $display("Expected prediction: %0d", expected_digits[0]);
        $display("Received prediction: %0d", received_digit);

        if (received_digit === expected_digits[0] && rx_count == 784 && errors == 0 && (^expected_digits[0] !== 1'bx))
            $display("PASS: UART + Neural Network integration");
        else
            $display("FAIL: Integration test failed");

        $finish;
    end

    initial begin
        #1000000000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule


  