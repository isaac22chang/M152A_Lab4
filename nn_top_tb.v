`timescale 1ns / 1ps

module nn_top_tb;
    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg rst = 1'b1;
    reg pixel_we = 1'b0;
    reg [9:0] pixel_write_addr = 10'd0;
    reg [7:0] pixel_write_data = 8'd0;
    reg start = 1'b0;

    wire [3:0] prediction;
    wire done;
    wire busy;

    nn_top dut (
        .clk(clk), .rst(rst),
        .pixel_we(pixel_we),
        .pixel_write_addr(pixel_write_addr),
        .pixel_write_data(pixel_write_data),
        .start(start),
        .prediction(prediction), .done(done), .busy(busy)
    );

    integer i;
    integer errors = 0;
    integer cycles = 0;
    reg finished = 1'b0;

    initial begin
        #2000000;
        $display("FAIL: Timeout waiting for inference to finish");
        $finish;
    end

    initial begin
        $display("Starting NN integration test...");
        repeat (4) @(negedge clk);
        rst = 1'b0;

        for (i = 0; i < 784; i = i + 1) begin
            @(negedge clk);
            pixel_we = 1'b1;
            pixel_write_addr = i;
            pixel_write_data = 8'd1;
        end
        @(negedge clk);
        pixel_we = 1'b0;
        $display("Wrote 784 input pixels.");

        start = 1'b1;
        @(negedge clk);
        start = 1'b0;
        if (busy !== 1'b1) begin
            $display("FAIL: busy did not assert after start");
            errors = errors + 1;
        end

        cycles = 0;
        while (done !== 1'b1 && cycles < 20000) begin
            @(negedge clk);
            cycles = cycles + 1;
        end
        if (done !== 1'b1) begin
            $display("FAIL: Controller did not finish within 20000 cycles");
            errors = errors + 1;
            $finish;
        end
        finished = 1'b1;
        $display("Inference finished after %0d wait cycles.", cycles);

        for (i = 0; i < 32; i = i + 1) begin
            if (dut.memory_inst.hidden_ram[i] !== 8'd3) begin
                $display("FAIL: hidden_ram[%0d] = %0d, expected 3",
                         i, dut.memory_inst.hidden_ram[i]);
                errors = errors + 1;
            end
        end
        if (errors == 0)
            $display("PASS: All 32 hidden activations equal 3.");

        if ($signed(dut.controller_inst.mac_sums[31:0]) !== 32'sd0 ||
            $signed(dut.controller_inst.mac_sums[63:32]) !== 32'sd0) begin
            $display("FAIL: Expected output digits 8 and 9 to score 0");
            errors = errors + 1;
        end

        if (dut.controller_inst.max_score !== 32'sd96) begin
            $display("FAIL: max_score = %0d, expected 96",
                     $signed(dut.controller_inst.max_score));
            errors = errors + 1;
        end else begin
            $display("PASS: Maximum output score is 96.");
        end
        if (prediction !== 4'd5) begin
            $display("FAIL: prediction = %0d, expected 5", prediction);
            errors = errors + 1;
        end else begin
            $display("PASS: Predicted digit is 5.");
        end
        if (busy !== 1'b0) begin
            $display("FAIL: busy should be low when done is high");
            errors = errors + 1;
        end

        @(negedge clk);
        if (done !== 1'b0) begin
            $display("FAIL: done should pulse for only one clock");
            errors = errors + 1;
        end else begin
            $display("PASS: done is a one-cycle pulse.");
        end

        if (errors == 0)
            $display("\n ALL TESTS PASSED \n");
        else
            $display("\n TEST FAILED: %0d errors \n", errors);
        $finish;
    end
endmodule
