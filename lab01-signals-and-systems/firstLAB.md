# Computer Laboratory 1 & 2 — Discrete-Time Signals and Systems

FH JOANNEUM — Applied Signal Processing

[Before you start](../NOTE.md) · Work individually. Start audio playback at low volume.

## Contents

- [MATLAB functions](#0-writing-a-matlab-function)
- [Example 1: Special Signals](#example-1-special-signals)
- [Example 2: Representation of DT Signals](#example-2-representation-of-dt-signals)
- [Example 3: Convolution](#example-3-convolution)
- [Example 4: Sounds](#example-4-sounds)
- [Example 5: Pre-Processing Filter](#example-5-pre-processing-filter)
- [Example 6: Discrete-Time Fourier Transform](#example-6-discrete-time-fourier-transform)

## 0. Writing a MATLAB function

Set the MATLAB Current Folder to `lab01-signals-and-systems`. Create a folder
named `+asp` for your functions and a script for each example in the lab folder
(e.g. `example01.m`). The function name must match its file name.

For example, save this function in `+asp/doubleValue.m`:

```matlab
function dY = doubleValue(dX)
    dY = 2*dX;
end
```

Call it from your script using `asp.doubleValue(3)`. Use the `asp.` prefix
also when calling another package function from inside `+asp`. Keep the
parent folder on the MATLAB path, not `+asp` itself. Use `help`, `doc` and
`which` to investigate functions. Use column vectors for signals and indices;
`(:)` converts a vector to a column. Use `.*`, `./` and `.^` for element-wise
operations where required.

| Prefix | Type | Example |
|---|---|---|
| `v` | Vector | `vx`, `vn` |
| `m` | Matrix | `mX` |
| `d` | Double scalar | `dFs` |
| `i` | Integer scalar | `iN` |
| `b` | Boolean | `bLinear` |
| `s` | String | `sNote` |
| `c` | Cell array | `cSystems` |

## Example 1: Special Signals

The impulse and step are basic building blocks of discrete-time signals.
Implement the following functions in `+asp`:

```matlab
function vd = delta(vn)
function vu = step(vn)
```

```math
\delta[n]=\begin{cases}1&n=0\\0&n\ne0\end{cases},\qquad
u[n]=\begin{cases}1&n\ge0\\0&n<0\end{cases}
```

<img src="media/special_signals.svg" alt="Discrete-time unit impulse and unit step" width="100%">

**MATLAB:** `zeros`, `ones`, `find`, `stem`.

For $`-20\le n\le20`$, generate and plot the following using your functions:

- **(a)** $`\delta[n+1]`$, $`\delta[n-3]`$, $`\delta[n+6]`$.
- **(b)** $`u[n+5]`$, $`u[n]`$, $`u[n-3]`$.
- **(c)** $`3\delta[n+1]+n^2(u[n+5]-u[n+4])+10(0.5)^n`$.

**Verify:** Predict the impulse positions and step transitions before plotting.
The difference of the two steps in (c) is nonzero at exactly one index.

## Example 2: Representation of DT Signals

Use the signal below on the symmetric index range $`-8\le n\le8`$:

```math
x[n]=(-0.2+j0.3)^n\sin(\pi n/4)(u[n+3]-u[n-5])
```

```math
\begin{aligned}
x_e[n]&=\tfrac12(x[n]+x[-n]),\\
x_o[n]&=\tfrac12(x[n]-x[-n]).
\end{aligned}
```

<img src="media/even_odd.svg" alt="Illustrative even and odd decomposition on a symmetric index grid" width="100%">

**MATLAB:** `real`, `imag`, `flipud`, `stem`.

- **(a)** Implement `[vxe,vxo] = asp.analyzeSignal(vn,vx)` in
  `+asp/analyzeSignal.m`. Assume a symmetric, ascending index vector.
- **(b)** Plot the real and imaginary parts of $`x_e[n]`$.
- **(c)** Plot the real and imaginary parts of $`x_o[n]`$.
- **(d)** Apply the function separately to $`x_r[n]=\Re(x[n])`$ and
  $`j x_i[n]=j\Im(x[n])`$.
- **(e)** Compare the even and odd parts of $`x_r[n]`$ with (b) and (c).
- **(f)** Compare the even and odd parts of $`x_i[n]`$ with (b) and (c).
  Explain the results using the linearity of the decomposition.

**Verify:** Reflection corresponds to reversing a vector only on a symmetric
index grid. Check even/odd symmetry and that $`x_e[n]+x_o[n]=x[n]`$.

## Example 3: Convolution

A discrete-time LTI system can be described by its impulse response:

```math
y[n]=\sum_k h[k]x[n-k]
```

<img src="media/convolution_example.svg" alt="Illustrative convolution with input, impulse response and output" width="100%">

**MATLAB:** `conv`, `audioread`, `sound`, `soundsc`.

**(a)** For $`x[n]=[1,5,-1,6,3]`$ (starting at $`n=0`$) and the system
$`y[n]=3x[n]-4x[n-2]+6x[n-4]`$, derive $`h[n]`$ analytically.

**(b)** Implement `vconOut = asp.convASP(vInput1,vInput2)` in `+asp/convASP.m`
without calling `conv`. Return the full linear convolution as a column vector.
Compare the result with MATLAB `conv`. For input lengths $`L_x,L_h`$, the output
length is $`L_x+L_h-1`$.

**(c)** Generate and plot the echo impulse response for $`\alpha=0.7`$, $`N=4`$
on $`-20\le n\le20`$:

```math
h_{ech}[n]=\sum_{k=0}^{\infty}\alpha^k\delta[n-kN]
```

<img src="media/echo_impulse.svg" alt="Echo impulse response with alpha 0.7 and delay four samples" width="100%">

**(d)** Load [`aclarinet.mp3`](files/recordings/aclarinet.mp3) using `audioread`.
Select the first channel if necessary. Determine the sampling rate and number
of samples for 1 s and 100 ms. Play the recording at its original and at a
different playback sampling rate. Explain what changes.

**(e)** Use the first 2 s of the recording. Generate a finite causal echo
response (starting at $`n=0`$) with six taps, $`k=0,\ldots,5`$, and delays of
100 ms and 200 ms. Convert each delay to samples using $`N=\mathrm{round}(f_sT_d)`$.
Convolve the audio with each response and play the results at the original
sampling rate using `soundsc`. Vary $`\alpha`$ and $`N`$ and explain their effects.
How could you implement this effect more efficiently for real-time processing?

<img src="media/echo_delays.svg" alt="Comparison of six-tap echoes with delays of 100 and 200 ms" width="100%">

**Verify:** The numerical convolution in (b) has nine samples. The echo in (c)
has taps at multiples of four with exponentially decreasing amplitudes.

## Example 4: Sounds

Different waveforms with the same fundamental frequency can sound different.
Use $`f_s=16384`$ Hz, $`f_0=440`$ Hz and $`T=0.5`$ s. Define the sample times by
$`t[n]=n/f_s`$ for $`n=0,\ldots,\mathrm{round}(Tf_s)-1`$ and $`\omega_0=2\pi f_0`$.

**MATLAB:** `sin`, `sum`, `plot`, `sound`.

**(a)** Generate the following waveforms, plot a few periods and listen:

```math
y_1(t)=\sin(\omega_0t)
```

```math
y_2(t)=\begin{cases}0.6&\sin(\omega_0t)>0\\0&\text{otherwise}\end{cases}
```

```math
y_3(t)=0.6\sin(\omega_0t)+0.3\sin(2\omega_0t)+0.1\sin(4\omega_0t)
```

<img src="media/waveforms.svg" alt="Three sampled waveforms with the same fundamental frequency" width="100%">

How could a triangular wave be generated using harmonics?

**(b)** Open [`templates/FlowSynth.m`](templates/FlowSynth.m). Complete the
TODOs in `CreateSamples` using your waveforms. The GUI already supplies the
frequency of each key and the amplitude envelope. Use row vectors inside
this template. From the `templates` folder, run `FlowSynth`. Extend the fourth
waveform to a triangle; consider which harmonics are below $`f_s/2`$.

**(c)** Play different notes and switch waveforms and amplitude profiles.
Explain why the pitch and timbre are different concepts.

**Verify:** The standalone signals contain 8192 samples each. In the GUI,
all four shapes should produce a nonzero signal at each key.

## Example 5: Pre-Processing Filter

Compare three smoothing methods on temperature measurements. Use a causal
window of exactly $`L`$ samples ending at $`n`$ and zero-pad before the first
sample ($`x[n]=0`$ for $`n<0`$). All outputs have the input length.

```math
y_{MA}[n]=\frac1L\sum_{k=0}^{L-1}x[n-k]
```

For the median, sort the same $`L`$ samples into $`\tilde{x}_1,\ldots,\tilde{x}_L`$:

```math
y_{med}[n]=\begin{cases}
\tilde{x}_{(L+1)/2}&L\text{ odd}\\
(\tilde{x}_{L/2}+\tilde{x}_{L/2+1})/2&L\text{ even}
\end{cases}
```

```math
\begin{aligned}
y_{WMA}[n]&=\sum_{k=0}^{L-1}w_kx[n-k],\\
\sum_{k=0}^{L-1}w_k&=1,\qquad w_k=w_{L-1-k}.
\end{aligned}
```

<img src="media/causal_filters.svg" alt="Causal moving average, weighted moving average and median filter on illustrative data" width="100%">

The illustration uses the same causal indexing with a five-sample window.

Load the provided data from the lab folder:

```matlab
load('files/bostemp.mat','tempC')
vdays = (1:numel(tempC)).'/24;
plot(vdays,tempC)
xlabel('Days'); ylabel('Temperature (deg C)')
```

<img src="media/temperature_input.svg" alt="Original Boston temperature measurements" width="100%">

**MATLAB:** `filter`, `median`, `conv`, `randn`.

- **(a)** Implement `vy = asp.myMovingAverage(signal,sampleLength)`. Use
  $`L=24`$ and compare with `filter(ones(1,24)/24,1,tempC)`.
- **(b)** Implement `vy = asp.myMedianFilt(signal,sampleLength)` using the
  same window convention. Try both even and odd window lengths.
- **(c)** Implement `vy = asp.myWeightedMA(signal,sampleLength,weights)`.
  Use symmetric weights summing to one, e.g. $`[1,2,2,2,1]/8`$, and compare
  with `filter(weights,1,tempC)` using your chosen weights. Investigate
  other weight profiles. The symmetric FIR filters introduce a delay of
  $`(L-1)/2`$ samples.
- **(d)** Test linearity for each method with random signals and scalars.
  Report the maximum absolute difference between the two sides of the
  superposition identity. Find a short counterexample for the nonlinear
  method and test homogeneity separately.
- **(e)** Compare smoothing, delay and outlier rejection. Which methods are
  LTI and can be represented by convolution with a fixed impulse response?

```math
\mathcal H\{\alpha x_1+\beta x_2\}=\alpha\mathcal H\{x_1\}+\beta\mathcal H\{x_2\}
```

**Verify:** With the stated boundary convention the two FIR implementations
must match their `filter` references up to numerical precision. Discuss the
startup transient separately from the steady-state behavior.

## Example 6: Discrete-Time Fourier Transform

The DTFT evaluates a finite sequence at arbitrary angular frequencies.
For $`N`$ samples indexed by $`n_i`$ and $`K`$ frequency points $`\omega_k`$:

```math
X(\omega_k)=\sum_{i=1}^{N}x[n_i]e^{-j\omega_k n_i}
```

This can be expressed as a matrix-vector product:

```math
\mathbf X=\mathbf E\mathbf x,\qquad E_{ki}=e^{-j\omega_k n_i},\quad
\mathbf E\in\mathbb C^{K\times N}
```

<img src="media/dtft_magnitude_phase.svg" alt="DTFT magnitude and phase of the sequence in Example 6" width="100%">

**MATLAB:** `exp`, `linspace`, `abs`, `angle`, `fft`, `norm`.

- **(a)** Implement `vX = asp.computeDTFT(vn,vx,vw)` in
  `+asp/computeDTFT.m` without loops or `fft`. Return a column vector.
- **(b)** Evaluate the DTFT of $`x[n]=[1,5,-1,6,3]`$ for $`n=0,\ldots,4`$
  on a dense grid over $`[-\pi,\pi]`$. Plot magnitude and phase.
- **(c)** Compare your DTFT with `fft(vx)` at the corresponding frequency
  points. Determine the correct grid yourself. Use `norm` to measure the
  difference. Investigate what changes if the same samples start at $`n=-2`$.

**Verify:** $`X(0)`$ is the sum of the input samples. For identical indices
and frequency grids, the DTFT and FFT values must agree to numerical
precision. Explain why a shifted time origin changes the phase.

This function prepares the frequency-domain analysis in LAB 3 & 4.
