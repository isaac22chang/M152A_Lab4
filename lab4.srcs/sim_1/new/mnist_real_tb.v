`timescale 1ns / 1ps

module mnist_real_tb;

reg clk = 0;
always #5 clk = ~clk;

reg rst = 1;
reg start = 0;
reg pixel_we = 0;
reg [9:0] pixel_write_addr = 0;
reg [7:0] pixel_write_data = 0;

wire [3:0] prediction;
wire done, busy;

nn_top dut (
    .clk(clk),
    .rst(rst),
    .start(start),
    .pixel_we(pixel_we),
    .pixel_write_addr(pixel_write_addr),
    .pixel_write_data(pixel_write_data),
    .prediction(prediction),
    .done(done),
    .busy(busy)
);

reg [7:0] pixels [0:39199];
reg [7:0] hidden [0:1599];
reg [7:0] digits [0:49];
reg [7:0] labels [0:49];
reg [31:0] scores [0:499];

integer t, i, cycles;
integer errors = 0;
integer seen = 0;
integer digit_idx;

always @(posedge clk) begin
    if (!rst &&
        dut.controller_inst.state == 3'd5 &&
        dut.controller_inst.layer &&
        dut.controller_inst.output_neuron_idx < 10) begin

        digit_idx = dut.controller_inst.output_neuron_idx;

        if ((^scores[t*10+digit_idx] === 1'bx) ||
            dut.controller_inst.selected_sum !==
            scores[t*10+digit_idx]) begin

            $display(
                "FAIL image %0d score %0d: got %0d expected %0d",
                t,
                digit_idx,
                $signed(dut.controller_inst.selected_sum),
                $signed(scores[t*10+digit_idx])
            );

            errors = errors + 1;
        end

        seen = seen + 1;
    end
end

initial begin
    $readmemh("test_pixels.mem", pixels);
    $readmemh("expected_hidden.mem", hidden);
    $readmemh("expected_scores.mem", scores);
    $readmemh("expected_digits.mem", digits);
    $readmemh("test_labels.mem", labels);
    repeat (4) @(negedge clk);
    rst = 0;
    
    for (t = 0; t < 50; t = t + 1) begin
        seen = 0;
        for (i = 0; i < 784; i = i + 1) begin
            @(negedge clk);

            pixel_we = 1;
            pixel_write_addr = i;
            pixel_write_data = pixels[t*784+i];
        end

        @(negedge clk);
        pixel_we = 0;
        start = 1;

        @(negedge clk);
        start = 0;
        cycles = 0;

        while (done !== 1'b1 && cycles < 20000) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        if (done !== 1'b1) begin
            $display("FAIL timeout image %0d", t);
            $finish;
        end

        for (i = 0; i < 32; i = i + 1) begin

            if (dut.memory_inst.hidden_ram[i] !==
                hidden[t*32+i]) begin

                $display(
                    "FAIL image %0d hidden %0d", t, i
                );

                errors = errors + 1;
            end
        end
        if (seen != 10 ||
            {4'b0, prediction} !== digits[t] ||
            (^digits[t] === 1'bx)) begin
            $display("FAIL prediction or score count image %0d", t);
            errors = errors + 1;
        end

        $display(
            "Image %0d label=%0d Python=%0d FPGA=%0d",
            t,
            labels[t],
            digits[t],
            prediction
        );

        @(negedge clk);
    end

    if (errors == 0)
            $display("ALL 50 IMAGES PASSED: hidden activations, scores and predictions match");
        else
            $display("FAIL: %0d mismatches", errors);
        $finish;
    end

endmodule