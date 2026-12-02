module fir_direct #(
    parameter N_TAPS     = 16,
    parameter DATA_WIDTH = 16,
    parameter COEF_WIDTH = 16
)(
    input  wire                         clk,
    input  wire                         rst_n,
    input  wire                         in_valid,
    input  wire signed [DATA_WIDTH-1:0] data_in,
    output reg                          out_valid,
    output reg  signed [DATA_WIDTH-1:0] data_out
);
    localparam ACC_WIDTH = DATA_WIDTH + COEF_WIDTH + 4;

    reg signed [COEF_WIDTH-1:0] coeffs [0:N_TAPS-1];
    initial begin
        $readmemh("coeffs.mem", coeffs);
    end

    reg signed [DATA_WIDTH-1:0] x_shift [0:N_TAPS-1];
    reg signed [ACC_WIDTH-1:0]  sum_comb;
    integer i, k;

    always @(*) begin
        sum_comb = {ACC_WIDTH{1'b0}};
        for (k = 0; k < N_TAPS; k = k + 1) begin
            sum_comb = sum_comb + (x_shift[k] * coeffs[k]);
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < N_TAPS; i = i + 1)
                x_shift[i] <= {DATA_WIDTH{1'b0}};
            data_out  <= {DATA_WIDTH{1'b0}};
            out_valid <= 1'b0;
        end else begin
            data_out  <= sum_comb[30:15];
            out_valid <= in_valid;

            if (in_valid) begin
                x_shift[0] <= data_in;
                for (i = 1; i < N_TAPS; i = i + 1)
                    x_shift[i] <= x_shift[i-1];
            end
        end
    end
endmodule