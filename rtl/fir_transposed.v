module fir_transposed #(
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

    wire signed [DATA_WIDTH+COEF_WIDTH-1:0] prod [0:N_TAPS-1];
    genvar g;
    generate
        for (g = 0; g < N_TAPS; g = g + 1) begin : gen_mult
            assign prod[g] = data_in * coeffs[g];
        end
    endgenerate

    reg signed [ACC_WIDTH-1:0] acc [0:N_TAPS-1];
    reg                        acc_valid;
    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < N_TAPS; i = i + 1)
                acc[i] <= {ACC_WIDTH{1'b0}};
            acc_valid <= 1'b0;
            data_out  <= {DATA_WIDTH{1'b0}};
            out_valid <= 1'b0;
        end else begin
            if (in_valid) begin
                acc[N_TAPS-1] <= prod[N_TAPS-1];
                for (i = N_TAPS-2; i >= 0; i = i - 1) begin
                    acc[i] <= prod[i] + acc[i+1];
                end
            end
            acc_valid <= in_valid;

            data_out  <= acc[0][30:15];
            out_valid <= acc_valid;
        end
    end
endmodule