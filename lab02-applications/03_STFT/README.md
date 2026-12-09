[Back to the overview](../README.md)

# Example 3 — STFT and Inverse STFT

Remove a moving whistle from a clarinet recording. One FFT of the entire
recording shows the frequencies but not when they occur. The given
[`prepareSignal.m`](prepareSignal.m) loads the clarinet recording and adds a
whistle whose frequency varies between 4000 and 6000 Hz. It creates the
clean signal `vx`, contaminated signal `vd`, sampling frequency `dFs`,
time axis `vTime` and SNR function handle `snr`.

![Whole-recording spectrum](media/oneFFT.svg)

## Start here

Open `lab02-applications/03_STFT` as the MATLAB **Current Folder**. Keep the
complete `lab02-applications` folder: the recording is in its shared `files/`
folder. Implement the functions below;
all `taskNN.m` scripts are given and initialise their own data.

| Task | Implement in `+asp/` | Run |
|---|---|---|
| [1 — STFT](#task-1--analyse-short-frames) | `stft.m` | `task01` |
| [2 — Inverse STFT](#task-2--reconstruct-the-signal) | `istft.m` | `task02` |
| [3 — Remove interference](#task-3--remove-the-whistle) | `removeWhistle.m` | `task03` |
| [4 — Window and overlap](#task-4--reduce-frame-boundary-effects) | None | `task04` |

## Task 1 — Analyse short frames

**Implement** [`+asp/stft.m`](+asp/stft.m).

```matlab
function [mX, vf, vt] = stft(vx, dFs, iN, iHop, vw)
```

The input is a real sample vector `vx`. Use the following notation:

| Symbol | MATLAB | Meaning |
|---|---|---|
| $`f_s`$ | `dFs` | Sampling frequency in Hz |
| $`N`$ | `iN` | Frame length and FFT length, in samples (even) |
| $`H`$ | `iHop` | Hop size in samples, 1 to N |
| $`w[n]`$ | `vw` | Analysis window, N-by-1 real vector |
| $`x_p`$ | — | Input padded with N zeros on each side |
| $`L`$ | — | Length of padded input in samples |
| $`n`$ | — | Sample index within a frame, 0 to N-1 |
| $`m`$ | — | Frame index, starting at zero |
| $`k`$ | — | FFT bin index, 0 to N-1 |
| $`X[k,m]`$ | `mX(k+1,m+1)` | Complex FFT coefficient of frame m at bin k |
| $`M`$ | — | Number of complete frames |

For every complete frame, multiply its samples by the window and compute
its N-point FFT. The imaginary unit is $`j=\sqrt{-1}`$:

```math
X[k,m]=\sum_{n=0}^{N-1}x_p[n+mH]w[n]e^{-j2\pi kn/N}
```

![Padded signal, overlapping frames and FFT columns](media/frames.svg)

Derive the number M of complete frames from the condition that the last
sample index of each frame is smaller than L. Remember MATLAB starts at 1.
Store all N complex bins of each FFT in a column of `mX` (N-by-M).
Return bin frequencies $`f_k`$ in Hz as `vf` (N-by-1), and frame times
$`t_m`$ in seconds as `vt` (1-by-M). Values above Nyquist in `vf` represent
negative frequencies modulo the sampling frequency. The frame-centre convention is N/2
samples after the frame start, referred to the original input:

```math
f_k=\frac{kf_s}{N},\quad k=0,\ldots,N-1
```

```math
t_m=\frac{mH-N/2}{f_s},\quad m=0,\ldots,M-1
```

**Run** [`task01.m`](task01.m). First inspect the tiny example (six samples,
N = 4, H = 2). The result is a 4-by-6 matrix; its second column is
`[3; -1+2j; -1; -1-2j]`. Then compare the spectrograms for N = H = 256,
1024 and 4096. The display uses the nonnegative bins only; the function must
return the full spectrum. Magnitudes are divided by the window sum for
comparable display levels; the complex coefficients are not normalised.

![Moving whistle in the spectrogram](media/spectrogram.svg)

![Effect of frame length](media/resolution.svg)

Expected at 44.1 kHz and N = H = 1024: about 334 frames, 43.1 Hz bin spacing
and 23.2 ms frame spacing. What changes when N is increased?

## Task 2 — Reconstruct the signal

**Implement** [`+asp/istft.m`](+asp/istft.m).

```matlab
function vy = istft(mX, iHop, vw, iLen)
```

Before removing any frequencies, check that the analysis/synthesis pair works.
The IFFT of each column returns the windowed frame. Place the frames at their
original padded indices and add overlapping contributions. Also add the
window values at the same indices. Let $`u_m[n]`$ be sample n of the IFFT
of column m of `mX`. Both $`u_m[n]`$ and $`w[n]`$ are zero outside
0 to N-1. Here n in the sums denotes a global padded sample index,
$`s[n]`$ is the accumulated signal and $`a[n]`$ is the accumulated
window weight at that index. The reconstructed padded signal is
$`\hat x_p[n]`$. The hop H is `iHop` and the analysis window is `vw`:

```math
s[n]=\sum_m u_m[n-mH],\qquad a[n]=\sum_m w[n-mH]
```

```math
\hat x_p[n]=\frac{s[n]}{a[n]},\qquad a[n]>0
```

![Sample-by-sample overlap-add and window-sum normalisation](media/overlapAdd.svg)

Use the analysis window `vw`, not a second synthesis window. Keep only the
`iLen` original samples (the unpadded input length) starting after the N
leading zeros; their mask must be positive. Divide only where the mask is
positive; uncovered padding can be discarded. Return a real column vector. The covered padded length is the
last frame's start plus N.

**Run** [`task02.m`](task02.m). First it uses known FFT columns, independent
of your STFT, to verify reconstruction of `[1 2 3 4 5 6]`. Then it runs the
complete analysis/synthesis on `vd` without modification.
Expected: six original samples; maximum error below 1e-12 for the recording.

## Task 3 — Remove the whistle

**Implement** [`+asp/removeWhistle.m`](+asp/removeWhistle.m).

```matlab
function mX = removeWhistle(mX, vf, dFlo, dFhi, iK)
```

In every column, find the strongest magnitude in the frequency interval
`[dFlo,dFhi]`, remove that bin and `iK` neighbours on each side. The specified
parameters (N = 1024, 3500–6500 Hz, iK = 3) keep these bins away from DC and
Nyquist. The corresponding negative-frequency bins must also be removed:

```math
k_{\mathrm{mirror}}=(-k)\bmod N
```

Here $`k`$ is the zero-based index of any bin being removed,
$`k_\mathrm{mirror}`$ its conjugate partner and N the FFT length (number
of rows in `mX`). The vector `vf` contains bin frequencies in Hz, `dFlo`
and `dFhi` are the search limits in Hz and `iK` is the number of adjacent
bins on either side of the peak. The modulo operation returns a remainder
in 0 to N-1. Translate these zero-based bin numbers to MATLAB indices.
Do not change other bins or the matrix size.

![Interference peak and neighbouring bins](media/removal.svg)

Run [`task03.m`](task03.m). It plots the original and processed spectrograms,
the residual around 3 s, and prints SNR. Set `bPlay = true` for audio.
The SNR compares the result with clean `vx`:

```math
\mathrm{SNR}=10\log_{10}\frac{\sum_n x[n]^2}{\sum_n(y[n]-x[n])^2}\;\mathrm{dB}
```

![Residual near rectangular frame boundaries](media/rectResult.svg)

In this formula $`x[n]`$ is the clean sample (`vx`), $`y[n]`$ the
contaminated or processed sample (`vd` or `vy`), and n runs over the
original signal length. The denominator is residual energy; larger SNR
means less residual energy.

Expected: approximately -2.1 dB before removal and 13.4 dB after removal.
Why do clicks remain at frame boundaries?

## Task 4 — Reduce frame boundary effects

Use the same functions with a periodic Hann window and 50% overlap (H = N/2).
Here N is the frame length (`iN`), H the hop (`iHop`), n the local
zero-based sample index and $`w[n]`$ the window coefficient (`vw`):

```math
w[n]=\frac12-\frac12\cos(2\pi n/N),\quad n=0,\ldots,N-1
```

![Overlapping periodic Hann windows](media/fades.svg)

Run [`task04.m`](task04.m). Inspect the overlapping windows and their sum,
verify the round trip, and compare the rectangular and Hann results with
identical display settings. Try another frame length if desired; the search
range and removed-bin count may need adjustment.

![Rectangular and Hann removal compared](media/comparison.svg)

Expected at N = 1024: about 667 frames, reconstruction error below 1e-12 and
SNR around 39.5 dB. The clicks are reduced, but the clean signal is not
perfectly recovered. Explain the window sum and why deleting bins can affect
both desired and undesired signals.

## To document

Submit your functions, spectrograms for the three frame lengths, round-trip
errors, residual plots, SNR values and interpretation of both windows.
