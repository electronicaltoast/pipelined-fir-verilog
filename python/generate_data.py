import os
import numpy as np
from scipy.signal import firwin

os.makedirs("../sim", exist_ok=True)
os.makedirs("../rtl", exist_ok=True)

NUM_TAPS = 16
FS = 10000          # 10 kHz sampling rate
CUTOFF = 1000       # 1 kHz low-pass cutoff
N_SAMPLES = 256
SCALE = 32768       # 2^15 for Q1.15 fixed-point

# Design 16-tap low-pass FIR filter and quantize to signed 16-bit Q1.15
h_float = firwin(NUM_TAPS, CUTOFF, fs=FS, window="hamming")
h_fixed = np.clip(np.round(h_float * SCALE), -32768, 32767).astype(np.int16)

# Generate noisy test input: 400 Hz signal + 3500 Hz noise
t = np.arange(N_SAMPLES) / FS
x_float = 0.50 * np.sin(2 * np.pi * 400 * t) + 0.30 * np.sin(2 * np.pi * 3500 * t)
x_fixed = np.clip(np.round(x_float * SCALE), -32768, 32767).astype(np.int16)

# Bit-exact golden output matching hardware right-shift truncation (>> 15)
y_acc = np.convolve(x_fixed.astype(np.int64), h_fixed.astype(np.int64))[:N_SAMPLES]
y_golden = (y_acc >> 15).astype(np.int16)

def save_hex(filepath, array_int16):
    with open(filepath, "w") as f:
        for val in array_int16:
            f.write(f"{int(val) & 0xFFFF:04x}\n")

save_hex("../sim/coeffs.mem", h_fixed)
save_hex("../rtl/coeffs.mem", h_fixed)
save_hex("../sim/input_x.mem", x_fixed)
np.save("../sim/x_fixed.npy", x_fixed)
np.save("../sim/y_golden.npy", y_golden)

print(f"Generated {NUM_TAPS} coefficients and {N_SAMPLES} input/golden samples.")