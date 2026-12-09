[Back to the overview](../README.md)

# Example 4 — Equalizer and Vocoder

Design filters with poles and zeros, combine them into an equalizer and
use a filter bank to transfer speech characteristics to a carrier signal.

## Start here

Open `lab02-applications/04_EqualizerVocoder` as the MATLAB **Current Folder**.
Use Signal Processing Toolbox (`freqz`, `spectrogram`). Keep the complete
`lab02-applications` folder: the equalizer uses its shared clarinet recording. The scripts are given;
implement the functions below and run the experiments in the Command Window.

| Task | Implement in `+asp/` | Run |
|---|---|---|
| [1 — One EQ band](#task-1--design-one-equalizer-band) | `peakFilter.m` | `task01` |
| [2 — Three bands](#task-2--combine-three-bands) | `equalizer.m` | `task02` |
| [3 — Band-pass](#task-3--design-a-band-pass) | `bandFilter.m` | `task03` |
| [4a — One channel](#4a--one-channel) | `vocoderChannel.m` | `task04_singleChannel` |
| [4b — All channels](#4b--the-complete-vocoder) | `vocoder.m` | `task04` |

## Task 1 — Design one equalizer band

**Implement** [`+asp/peakFilter.m`](+asp/peakFilter.m).

```matlab
function [vb, va] = peakFilter(dF0, dB, dGdB, dFs)
```

| Symbol | MATLAB | Meaning |
|---|---|---|
| $`f_0`$ | `dF0` | Centre frequency in Hz |
| $`B`$ | `dB` | Design width parameter in Hz |
| $`g_{\mathrm{dB}}`$ | `dGdB` | Design gain in dB (positive boost, negative cut) |
| $`f_s`$ | `dFs` | Sampling frequency in Hz |
| $`G`$ | — | Linear amplitude gain |
| $`d`$ | — | Dimensionless radial design parameter |
| $`r_p,r_z`$ | — | Pole and zero radii |
| $`\theta_0`$ | — | Centre angle in radians |
| $`H(z)`$ | — | Transfer function in the complex z-plane |

Output: numerator `vb` and denominator `va`, each a three-element
coefficient vector in ascending powers of $`z^{-1}`$ (unit delay),
with `va(1) = 1`. The width parameter `dB` is in Hz, not decibels.

An evaluation frequency f in Hz corresponds to a point
$`z=e^{j\theta}`$ on the unit circle, with angle
$`\theta=2\pi f/f_s`$ in radians and imaginary unit $`j=\sqrt{-1}`$. The response magnitude is the product of distances
to the zeros divided by the product of distances to the poles.

![Unit-circle evaluation and all pole-zero distances](media/distances.svg)

For the design at centre frequency $`f_0`$, use
$`\theta_0=2\pi f_0/f_s`$, $`G=10^{g_{\mathrm{dB}}/20}`$ and
$`d=\pi B/f_s`$. The radii are defined by these approximate design relations:

| Design | Pole radius | Zero radius |
|---|---|---|
| Boost or unity | $`r_p=1-d`$ | $`r_z=1-Gd`$ |
| Cut | $`r_p=1-d/G`$ | $`r_z=1-d`$ |

```math
H(z)=\frac{(1-r_z e^{j\theta_0}z^{-1})(1-r_z e^{-j\theta_0}z^{-1})}
{(1-r_p e^{j\theta_0}z^{-1})(1-r_p e^{-j\theta_0}z^{-1})}
```

Expand the two products to obtain real coefficients. Match the coefficients
of each power of the unit delay to the numerator and denominator vectors.
Check pole stability
for the specified designs. The gain and width are approximations, not exact
constraints. Restrict experiments to stable, meaningful radius values.

Run [`task01.m`](task01.m). It shows the pole-zero locations and response
for +12 and -12 dB at 1 kHz (B = 200 Hz, fs = 44100 Hz).

![Boost and cut response](media/peakResponse.svg)

Expected for boost: `vb = [1 -1.8674 0.8898]`, `va = [1 -1.9515 0.9717]`.
Gains at 800, 1000 and 1200 Hz: about 6.00, 11.98 and 5.94 dB. The cut is
reciprocal. Why does exchanging poles and zeros reverse the gain in dB?

## Task 2 — Combine three bands

**Implement** [`+asp/equalizer.m`](+asp/equalizer.m).

```matlab
function [vy, vH] = equalizer(vx, dFs, mBand, vG, vf)
```

Each row of `mBand` specifies centre frequency and width. `vG` contains one
gain in dB per row; `vf` is the frequency grid in Hz. Reuse `asp.peakFilter`.
Apply the sections in sequence (`filter`), return the filtered signal `vy`
and the complex total response `vH` on the supplied grid (`freqz`). Use a
grid with at least two frequency values. Return both outputs as columns.
The number of bands must not be hard-coded. In the following formula K
is the number of rows of `mBand`, k is the band index and $`H_k(z)`$
is the transfer function of that band. $`H_\mathrm{total}(z)`$ is the
cascade transfer function; `vH` contains its evaluations on `vf`.

```math
H_{\mathrm{total}}(z)=\prod_{k=1}^{K}H_k(z)
```

![Three EQ sections and their total response](media/cascade.svg)

Run [`task02.m`](task02.m). It uses the first channel of the clarinet recording
and the following parameters; set `bPlay = true` for audio.

| Centre (Hz) | Width (Hz) | Gain (dB) |
|---:|---:|---:|
| 200 | 100 | +6 |
| 1000 | 300 | -6 |
| 4000 | 1500 | +6 |

Expected total gains at the three centres: +5.73, -5.78 and +5.70 dB at
44.1 kHz. Why do the gains differ from the individual settings? Try another
set of gains and compare the sound and response.

## Task 3 — Design a band-pass

**Implement** [`+asp/bandFilter.m`](+asp/bandFilter.m).

```matlab
function [vb, va] = bandFilter(dFc, dB, dFs)
```

The vocoder needs filters that isolate frequency bands. Here $`f_c`$
(`dFc`) is the centre frequency in Hz, B (`dB`) the design width in Hz,
$`f_s`$ (`dFs`) the sampling frequency in Hz, $`\theta_c`$ the centre
angle in radians and $`r_p`$ the pole radius. The outputs `vb`, `va` have
the same coefficient convention as Task 1. Place zeros at +1
and -1 and conjugate poles at angle $`\theta_c=2\pi f_c/f_s`$ with radius
$`r_p=1-\pi B/f_s`$. Expand the transfer function as in Task 1:

```math
H(z)=\frac{(1-r_p)(1-z^{-1})(1+z^{-1})}
{(1-r_p e^{j\theta_c}z^{-1})(1-r_p e^{-j\theta_c}z^{-1})}
```

Run [`task03.m`](task03.m). For fc = 1000 Hz, B = 300 Hz and fs = 16000 Hz,
compare one section with two identical sections in cascade.

![One and two band-pass sections](media/bandpassResponse.svg)

Expected: about +0.24 dB at 1000 Hz and -13.8 dB at 500 and 2000 Hz. Two
sections double these dB values. The centre gain is not exactly unity.

## Task 4 — Build a channel vocoder

A vocoder transfers the changing spectral envelope of a voice to a carrier.
The voice controls the amplitude of each corresponding carrier band.

![Voice path, carrier path, modulation and channel sum](media/vocoderBlock.svg)

### 4a — One channel

**Implement** [`+asp/vocoderChannel.m`](+asp/vocoderChannel.m).

```matlab
function [vy, vV, vEnv, vC] = vocoderChannel(vVoice, vCarrier, dFs, dFc)
```

`vVoice` is the modulating speech signal, `vCarrier` the excitation signal
(both equal-length mono sample vectors), `dFs` the sampling frequency in Hz
and `dFc` the channel centre frequency $`f_c`$ in Hz. Use
`asp.bandFilter` twice in cascade on each path. The width B in Hz is

```math
B=f_c(2^{1/4}-2^{-1/4})
```

Extract the envelope of the filtered voice by rectifying and low-pass
filtering (zero initial state, nominal cutoff 20 Hz). Here $`a`$ is the
dimensionless recursive coefficient, $`v[n]`$ the filtered voice sample
(`vV`), $`e[n]`$ the envelope sample (`vEnv`), and $`e[n-1]`$ the
previous envelope sample (zero before the first sample). The index n
starts at zero and $`f_s`$ is `dFs` in Hz:

```math
a=e^{-2\pi\,20/f_s},\qquad e[n]=(1-a)|v[n]|+a e[n-1]
```

The outputs `vV`, `vEnv`, `vC` are filtered voice, its envelope and filtered
carrier. The channel output `vy` is the samplewise product of envelope and
filtered carrier. Do not normalise individual channels. Return columns.

![Voice band and extracted envelope](media/envelope.svg)

Run [`task04_singleChannel.m`](task04_singleChannel.m). First use its
synthetic 800 Hz example with a 3 Hz amplitude modulation. The envelope
must be nonnegative and smooth; either zero input must give zero output.
Then set `bSynthetic = false` and inspect the same signals for real speech.

### 4b — The complete vocoder

**Implement** [`+asp/vocoder.m`](+asp/vocoder.m).

```matlab
function vy = vocoder(vVoice, vCarrier, dFs, vFc)
```

Reuse your single-channel function for every centre frequency in `vFc`.
Use the 11 half-octave-spaced channels from 200 to 6400 Hz for the experiment.
Here $`f_{c,k}`$ is the centre frequency of channel k in Hz, k runs from
0 to 10 and `vFc` is the vector of all these frequencies:

```math
f_{c,k}=200\,2^{k/2}\;\mathrm{Hz},\qquad k=0,\ldots,10
```

![Eleven band-pass responses](media/filterBank.svg)

Sum the channel outputs, then normalise the final sum by its maximum absolute
value if nonzero. Return a real column vector with the same number of
samples as the input.

Run [`task04.m`](task04.m). The script supplies `voice.wav` and a 100 Hz
sawtooth carrier. It displays the three spectrograms on the same scale
using 512-sample frames, 384-sample overlap and 512 FFT points. Set
`bPlay = true` to listen. Recall the STFT from [Example 3](../03_STFT/README.md).

![Voice, carrier and vocoder output](media/spectrograms.svg)

Expected: finite output, peak magnitude one for a nonzero result and audible
robotic speech. Try another carrier frequency. Why does the pitch follow the
carrier? Why would normalising every channel change the speech spectrum?

## To document

Submit your functions, EQ and band-pass responses, single-channel plots,
three spectrograms and an explanation of your observations.
