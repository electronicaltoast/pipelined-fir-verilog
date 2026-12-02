# Pipelined 16-Tap Fixed-Point (Q1.15) FIR Filter Accelerator

A parameterized, synthesizable **Transposed-Form Finite Impulse Response (FIR)** low-pass filter implemented in Verilog HDL and verified against a bit-exact Python/NumPy golden reference model. Designed and benchmarked on a **Xilinx Artix-7 (`xc7a35tcpg236-1`)** FPGA in Vivado.

## Key Architectural Highlights
* **Constant $O(1)$ Critical Path:** Rearranging the direct-form convolution into a transposed multiply-accumulate chain breaks the 15-adder combinational tree into single DSP48E1 pipeline stages (`T_mult + T_add`), achieving **224.4 MHz** post-implementation clock frequency.
* **Overflow-Safe Fixed-Point Datapath:** Uses signed **Q1.15** inputs/coefficients (`16-bit`), **Q2.30** full-precision products (`32-bit`), and **Q6.30** accumulators (`36-bit`, including $\lceil \log_2(16) \rceil = 4$ upper guard bits) before truncating `[30:15]` back to Q1.15.
* **Zero-Logic Register Packing:** Infers dedicated **DSP48E1** slices on Xilinx 7-series silicon, absorbing pipeline accumulator registers directly into internal `PREG` slice registers.

## Hardware Architecture
![Transposed FIR Block Diagram](docs/block_diagram.png)

## FPGA Synthesis & Timing Benchmarks
Implemented post-place-and-route on **Xilinx Artix-7 (`xc7a35tcpg236-1`, Digilent Basys 3)** using **Xilinx Vivado**:

| Architecture | LUTs (of 20,800) | Flip-Flops (of 41,600) | DSP48E1 (of 90) | Target Clock | WNS | Max Clock ($f_{\max}$) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Unpipelined Direct Form (Baseline) | 9 | 258 | 16 | 5.000 ns | -25.555 ns | **32.7 MHz** |
| **Pipelined Transposed Form (Ours)** | **9** | **19** | **16** | **5.000 ns** | **+0.544 ns** | **224.4 MHz** |

<details>
<summary>View Raw Vivado Post-Implementation Summary</summary>

![Vivado Project Summary](docs/vivado_summary.png)
</details>

## Functional & Spectral Verification
* **Filter Specification:** 16-tap Hamming-windowed low-pass FIR ($F_s = 10\text{ kHz}$, $f_c = 1\text{ kHz}$).
* **Test Stimulus:** 256 samples of a $400\text{ Hz}$ desired sine wave corrupted by a $3.5\text{ kHz}$ out-of-band noise tone.
* **Numerical Accuracy:** **0 LSB** (bit-exact match across all 256 samples against integer-shifted Python reference) with $>40\text{ dB}$ stopband attenuation.

### Time-Domain, LSB Error & FFT Attenuation Plots
![Verification Plots](docs/verification_plot.png)

### Cycle-Accurate RTL Simulation Waveform (Vivado XSim)
![Simulation Waveform](docs/waveform.png)

## Repository Structure
```text
├── constraints/
│   └── timing.xdc          # Primary clock constraint (200 MHz / 5.0 ns target)
├── docs/                   # Block diagram, verification plots, and Vivado reports
├── python/
│   ├── generate_data.py    # Fixed-point Q1.15 coefficient & stimulus generator
│   └── verify_results.py   # Bit-exact LSB checker and FFT spectral plotter
├── rtl/
│   ├── coeffs.mem          # Quantized 16-tap filter weights (hex)
│   ├── fir_direct.v        # Unpipelined direct-form baseline module
│   └── fir_transposed.v    # Pipelined transposed-form accelerator (top module)
├── sim/                    # Stimulus and captured RTL output vectors (.mem)
└── tb/
    └── tb_fir.v            # Self-logging cycle-accurate Verilog testbench

## FPGA Synthesis & Timing Benchmarks
Implemented post-place-and-route on **Xilinx Artix-7 (`xc7a35tcpg236-1`, Digilent Basys 3)** using **Xilinx Vivado**:

| Architecture | LUTs (of 20,800) | Flip-Flops (of 41,600) | DSP48E1 (of 90) | Target Clock | WNS | Max Clock ($f_{\max}$) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Unpipelined Direct Form (Baseline) | 184 | 274 | 16 | 5.000 ns | -5.820 ns | **92.4 MHz** |
| **Pipelined Transposed Form (Ours)** | **9** | **19** | **16** | **5.000 ns** | **+0.544 ns** | **224.4 MHz** |