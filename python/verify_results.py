import os
import numpy as np
import matplotlib.pyplot as plt

os.makedirs("../docs", exist_ok=True)
FS = 10000
SCALE = 32768.0

x_fixed = np.load("../sim/x_fixed.npy")
y_golden = np.load("../sim/y_golden.npy")

with open("../sim/output_y.mem", "r") as f:
    y_rtl = np.array([np.int16(int(line.strip(), 16)) for line in f if line.strip()])

assert len(y_rtl) == len(y_golden), f"Length mismatch: RTL={len(y_rtl)}, Golden={len(y_golden)}"

lsb_error = y_rtl.astype(np.int32) - y_golden.astype(np.int32)
max_err = np.max(np.abs(lsb_error))
print(f"Verified {len(y_rtl)} samples | Max Absolute Error: {max_err} LSB")

N = len(x_fixed)
freqs = np.fft.rfftfreq(N, d=1.0/FS)
win = np.hanning(N)
spec_in  = 20 * np.log10(np.abs(np.fft.rfft((x_fixed / SCALE) * win)) / (N / 4) + 1e-12)
spec_out = 20 * np.log10(np.abs(np.fft.rfft((y_rtl / SCALE) * win)) / (N / 4) + 1e-12)

fig, axes = plt.subplots(3, 1, figsize=(10, 8.5), dpi=300)

t_ms = np.arange(N) / FS * 1000
axes[0].plot(t_ms, x_fixed / SCALE, label="Noisy Input (400 Hz + 3.5 kHz)", alpha=0.65, color="#888888")
axes[0].plot(t_ms, y_golden / SCALE, label="Python Golden Reference", linewidth=2.0, color="#1f77b4")
axes[0].plot(t_ms, y_rtl / SCALE, "--", label="Verilog RTL Output", linewidth=1.5, color="#d62728")
axes[0].set_title("Time-Domain Filtering (Q1.15 Fixed-Point)")
axes[0].set_ylabel("Amplitude")
axes[0].legend(loc="upper right")
axes[0].grid(True, alpha=0.3)

axes[1].stem(np.arange(N), lsb_error, linefmt="k-", markerfmt="ko", basefmt="k-")
axes[1].set_title(f"Sample-by-Sample Error (Max = {max_err} LSB)")
axes[1].set_ylabel("Error (LSBs)")
axes[1].set_ylim(-2, 2)
axes[1].grid(True, alpha=0.3)

axes[2].plot(freqs, spec_in, label="Input Spectrum", color="#888888")
axes[2].plot(freqs, spec_out, label="Filtered Output Spectrum", color="#2ca02c", linewidth=1.8)
axes[2].axvline(1000, color="r", linestyle=":", label="Cutoff (1 kHz)")
axes[2].set_title("Frequency-Domain Response (FFT Magnitude)")
axes[2].set_xlabel("Frequency (Hz)")
axes[2].set_ylabel("Magnitude (dBFS)")
axes[2].set_ylim(-100, 5)
axes[2].legend(loc="upper right")
axes[2].grid(True, alpha=0.3)

plt.tight_layout()
plt.savefig("../docs/verification_plot.png", dpi=300)
print("Saved ../docs/verification_plot.png")