`timescale 1ns / 1ps

module tb_fir;
    localparam N_TAPS     = 16;
    localparam DATA_WIDTH = 16;
    localparam COEF_WIDTH = 16;
    localparam N_SAMPLES  = 256;

    reg                         clk;
    reg                         rst_n;
    reg                         in_valid;
    reg  signed [DATA_WIDTH-1:0] data_in;
    wire                        out_valid;
    wire signed [DATA_WIDTH-1:0] data_out;

    reg signed [DATA_WIDTH-1:0] stim_mem [0:N_SAMPLES-1];
    integer out_file;
    integer idx;

    fir_transposed #(
        .N_TAPS(N_TAPS),
        .DATA_WIDTH(DATA_WIDTH),
        .COEF_WIDTH(COEF_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .data_in(data_in),
        .out_valid(out_valid),
        .data_out(data_out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $readmemh("input_x.mem", stim_mem);
        out_file = $fopen("output_y.mem", "w");

        rst_n    = 1'b0;
        in_valid = 1'b0;
        data_in  = 16'sd0;

        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        @(posedge clk);

        for (idx = 0; idx < N_SAMPLES; idx = idx + 1) begin
            @(negedge clk);
            in_valid = 1'b1;
            data_in  = stim_mem[idx];
        end

        @(negedge clk);
        in_valid = 1'b0;
        data_in  = 16'sd0;

        repeat (5) @(posedge clk);
        $fclose(out_file);
        $display("Simulation complete.");
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n && out_valid) begin
            $fwrite(out_file, "%04x\n", data_out);
        end
    end
endmodule