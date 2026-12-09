[Back to the overview](../README.md)

# Example 3 — STFT and Inverse STFT

Remove a whistle whose frequency changes between 4 and 6 kHz from a clarinet
recording. One FFT of the entire signal cannot tell us when the whistle
appears at each frequency. The given [`prepareSignal.m`](prepareSignal.m)
creates the clean signal `vx`, contaminated signal `vd`, sampling frequency
`dFs`, and the function handle `snr` for comparison with the clean signal.

<img src="media/oneFFT.svg" alt="FFT of the entire recording" width="100%">

## Tasks

| Task | Goal |
|---|---|
| [1](#task-1--analyse-short-frames) | Implement the STFT |
| [2](#task-2--reconstruct-the-signal) | Implement the inverse STFT |
| [3](#task-3--remove-the-whistle) | Modify individual spectra |
| [4](#task-4--reduce-frame-boundary-effects) | Use windowing and overlap |

## Task 1 — Analyse short frames

Divide the signal into frames of length $`N`$ and hop size $`H`$. Multiply each
frame by a window and calculate its FFT. Pad the input with $`N`$ zeros on
both sides; let $`x_p`$ denote this padded signal of length $`L`$.

```math
X[k,m]=\sum_{n=0}^{N-1}x_p[n+mH]w[n]e^{-j2\pi kn/N}
```

Use complete frames only. The first frame starts at index 0, the last frame
must end before index $`L`$. Store each FFT as a column. The frequency and
frame-centre time axes, referred to the unpadded input, are

```math
f_k=\frac{kf_s}{N},\quad k=0,\ldots,N-1
```

```math
t_m=\frac{mH-N/2}{f_s},\quad m=0,\ldots,M-1
```

<img src="media/frames.svg" alt="One FFT per frame" width="100%">

**Worked example:** Input `[1 2 3 4 5 6]`, with N = 4, H = 2 and a
rectangular window. The padded length is 14.

| MATLAB column | Padded indices | Samples |
|---:|---|---|
| 1 | 1–4 | 0, 0, 0, 0 |
| 2 | 3–6 | 0, 0, 1, 2 |
| 3 | 5–8 | 1, 2, 3, 4 |
| 4 | 7–10 | 3, 4, 5, 6 |
| 5 | 9–12 | 5, 6, 0, 0 |
| 6 | 11–14 | 0, 0, 0, 0 |

The second FFT column is `[3; -1+2j; -1; -1-2j]`. Derive the number of
complete frames for arbitrary padded length.

**Implement** [`+asp/stft.m`](+asp/stft.m):

```matlab
[mX, vf, vt] = asp.stft(vx, dFs, iN, iHop, vw)
```

`vf` contains N frequencies (column), `vt` contains M frame times (row),
`mX` is N-by-M and `vw` is the N-by-1 analysis window. Assume 1 <= H <= N.

**Experiment:** Complete [`task01.m`](task01.m). First use a rectangular
window, N = H = 1024. Display only nonnegative frequencies in a spectrogram
using `imagesc`, `axis xy` and magnitude in dB (add a small positive floor).
Repeat for N = H = 256 and 4096; recalculate all axes and the window.

<img src="media/spectrogram.svg" alt="Clarinet and moving whistle" width="100%">
<img src="media/resolution.svg" alt="Effect of frame length" width="100%">

**Expected:** With N = 1024, approximately 334 frames, 43.1 Hz frequency
spacing and 23.2 ms between frame centres. Discuss the trade-off between
frequency and time resolution.

## Task 2 — Reconstruct the signal

Before modifying a spectrum, verify that the analysis and synthesis
operations reconstruct the original input. The inverse FFT gives the
windowed frame. Overlapping contributions and their window weights must
be added at the original indices.

<img src="media/stftChain.svg" alt="Analysis and synthesis chain" width="100%">

Let $`u_m[n]`$ be the IFFT of column $`m`$ (zero outside the frame). Then

```math
s[n]=\sum_m u_m[n-mH],\qquad a[n]=\sum_m w[n-mH]
```

```math
\hat x_p[n]=\frac{s[n]}{a[n]},\qquad a[n]>0
```

Assume real input and conjugate-symmetric spectra. No second window is used
in synthesis. Remove the N leading padding samples and keep `iLen` samples.
The retained samples must have nonzero window sum.

**Worked example:** With the rectangular frames in Task 1, the sums on
padded indices 5–10 are `[2 4 6 8 10 12]`; the window sum is `[2 2 2 2 2 2]`.
Division recovers `[1 2 3 4 5 6]`. The mask counts window contributions,
not nonzero signal samples.

**Implement** [`+asp/istft.m`](+asp/istft.m):

```matlab
vy = asp.istft(mX, iHop, vw, iLen)
```

**Experiment:** Run and complete [`task02.m`](task02.m), first with the
small example, then with the contaminated recording and the rectangular
window. Compute the maximum absolute reconstruction error against `vd`.

**Expected:** The small example reconstructs all six samples. For the
recording, maximum error below 1e-12 (typically around 1e-16).

## Task 3 — Remove the whistle

Use the spectrogram to identify the moving interference. In each frame,
search between 3500 and 6500 Hz and remove the strongest component and
three bins on either side. Preserve conjugate symmetry: for a real
signal, DFT bin $`k`$ has its counterpart at $`(-k)\bmod N`$ (zero-based).
Convert this relation to MATLAB's one-based indices.

<img src="media/removal.svg" alt="Spectral coefficients around the whistle" width="100%">

**Implement** [`+asp/removeWhistle.m`](+asp/removeWhistle.m):

```matlab
mX = asp.removeWhistle(mX, vf, dFlo, dFhi, iK)
```

`iK` is the number of neighbours on each side. The specified search range
is away from DC and Nyquist; preserve both frequency halves.

**Experiment:** Complete [`task03.m`](task03.m). Reconstruct the result using
the rectangular window, plot its spectrogram and the error `vy-vx` over
70 ms around 3 s, and listen. Measure the SNR relative to `vx`:

```math
\mathrm{SNR}=10\log_{10}\frac{\sum_n x[n]^2}{\sum_n(y[n]-x[n])^2}\;\mathrm{dB}
```

<img src="media/rectResult.svg" alt="Residual at frame boundaries" width="100%">

**Expected:** Approximately −2.1 dB before removal and 13.4 dB after.
Why do clicks remain at frame boundaries?

## Task 4 — Reduce frame boundary effects

Use a periodic Hann window and 50% overlap (H = N/2).

```math
w[n]=\frac12-\frac12\cos(2\pi n/N),\quad n=0,\ldots,N-1
```

<img src="media/fades.svg" alt="Overlapping Hann windows" width="100%">

**Experiment:** Complete [`task04.m`](task04.m). For N = 1024, generate the
window, plot two overlapping copies and their sum. Verify the unmodified
round trip, repeat the removal and compare spectrograms, residual and SNR
with Task 3. Use your existing functions unchanged.

<img src="media/comparison.svg" alt="Comparison of rectangular and Hann windows" width="100%">

**Expected:** Approximately 667 frames, reconstruction error below 1e-12,
SNR after removal around 39.5 dB. The clicks are strongly reduced. A
nonzero error remains; the clean clarinet is not perfectly recovered.

**Discuss:** Why does the Hann overlap sum equal one in the retained
region? Why does zeroing bins also affect the desired signal?

## To document

Submit your functions and scripts, the three frame-length spectrograms,
reconstruction error, residual and SNR for both windows, and interpretation.
