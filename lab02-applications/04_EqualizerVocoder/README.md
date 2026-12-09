[Back to the overview](../README.md)

# Example 4 — Equalizer and Vocoder

Design filters using poles and zeros, then combine filters into an equalizer
and a channel vocoder. Use the same `+asp` package throughout this example.

## Tasks

| Task | Goal |
|---|---|
| [1](#task-1--design-one-equalizer-band) | Design and verify a boost/cut filter |
| [2](#task-2--combine-three-bands) | Build an equalizer |
| [3](#task-3--design-a-band-pass) | Design the vocoder analysis filter |
| [4](#task-4--build-a-channel-vocoder) | Transfer speech envelopes to a carrier |

## Task 1 — Design one equalizer band

On the unit circle, frequency corresponds to the angle
$`\theta=2\pi f/f_s`$. The magnitude of a pole-zero filter is the ratio of
distances to its zeros and poles. A nearby pole increases the response;
a nearby zero decreases it.

<img src="media/unitCircle.svg" alt="Frequency on the unit circle" width="100%">
<img src="media/distances.svg" alt="Distances to pole and zero" width="100%">

Use conjugate pairs of poles and zeros at angle $`\theta_0=2\pi f_0/f_s`$.
For design gain $`G=10^{g_{\mathrm{dB}}/20}`$ and width parameter $`B`$, set
$`d=\pi B/f_s`$. These are approximate design relations, not exact bandwidth
or gain constraints.

| Design | Pole radius | Zero radius |
|---|---|---|
| Boost or unity | $`r_p=1-d`$ | $`r_z=1-Gd`$ |
| Cut | $`r_p=1-d/G`$ | $`r_z=1-d`$ |

<img src="media/boostCut.svg" alt="Pole and zero positions for boost and cut" width="100%">

```math
H(z)=\frac{(1-r_z e^{j\theta_0}z^{-1})(1-r_z e^{-j\theta_0}z^{-1})}
{(1-r_p e^{j\theta_0}z^{-1})(1-r_p e^{-j\theta_0}z^{-1})}
```

Expand numerator and denominator to find the real filter coefficients.
Check that the poles are inside the unit circle for the requested designs.

**Implement** [`+asp/peakFilter.m`](+asp/peakFilter.m):

```matlab
[vb, va] = asp.peakFilter(dF0, dB, dGdB, dFs)
```

Return coefficient vectors in ascending powers of $`z^{-1}`$, with leading
denominator coefficient one. Use the specified test parameters.

**Experiment:** Complete [`task01.m`](task01.m). Plot pole-zero locations
(`roots`) and the frequency response (`freqz`) of +12 and −12 dB designs
at 1 kHz, B = 200 Hz, fs = 44100 Hz. Use a logarithmic frequency axis.

<img src="media/peakResponse.svg" alt="Boost and cut response" width="100%">

**Expected:** For the boost, `vb = [1 -1.8674 0.8898]`,
`va = [1 -1.9515 0.9717]`. At 800, 1000 and 1200 Hz: approximately
6.00, 11.98 and 5.94 dB. The cut has the reciprocal response.

## Task 2 — Combine three bands

In a cascade, the total response is the product of individual responses;
in dB the gains add. Use each filter's output as the next filter's input.

<img src="media/blockEQ.svg" alt="Three-band equalizer" width="100%">
<img src="media/cascade.svg" alt="Individual and total responses" width="100%">

**Experiment:** Complete [`task02.m`](task02.m). Apply your `peakFilter`
function to the first channel of the clarinet recording using these bands:

| Centre (Hz) | Width parameter (Hz) | Gain (dB) |
|---:|---:|---:|
| 200 | 100 | +6 |
| 1000 | 300 | −6 |
| 4000 | 1500 | +6 |

Develop the cascade with `filter`, calculate and plot the total response
on a common frequency grid, listen to the result and try other settings.

**Expected:** Total gains approximately +5.73, −5.78 and +5.70 dB at the
three centre frequencies for fs = 44100 Hz. The gains need not be exactly
the requested values because the bands overlap.

## Task 3 — Design a band-pass

A vocoder transfers the changing spectral envelope of speech to a carrier.
It needs a filter bank to isolate frequency bands. For a band with centre
frequency $`f_c`$, define $`\theta_c=2\pi f_c/f_s`$ and $`r_p=1-\pi B/f_s`$.
Place zeros at +1 and −1; scale the numerator by $`(1-r_p)`$.

```math
H(z)=\frac{(1-r_p)(1-z^{-1})(1+z^{-1})}
{(1-r_p e^{j\theta_c}z^{-1})(1-r_p e^{-j\theta_c}z^{-1})}
```

**Implement** [`+asp/bandFilter.m`](+asp/bandFilter.m):

```matlab
[vb, va] = asp.bandFilter(dFc, dB, dFs)
```

**Experiment:** Complete [`task03.m`](task03.m). For 1000 Hz, B = 300 Hz,
fs = 16000 Hz, compare the response of one filter with two identical
filters in cascade. Explain why the cascade provides sharper isolation.

**Expected:** About +0.24 dB at 1000 Hz and −13.8 dB at 500 and 2000 Hz;
twice the dB values for two identical filters. Centre gain is approximate.

## Task 4 — Build a channel vocoder

Speech has time-varying spectral envelopes. Analyse voice and carrier with
identical bands; use the envelope of each speech band to modulate the
corresponding carrier band.

<img src="media/vocoderBlock.svg" alt="Vocoder analysis and synthesis" width="100%">

For each centre frequency use two identical band-pass filters in cascade
on both paths. The half-octave-spaced band width parameter is

```math
B=f_c(2^{1/4}-2^{-1/4})
```

Rectify the filtered voice and extract its envelope using a first-order
low-pass with zero initial state and nominal cutoff 20 Hz:

```math
a=e^{-2\pi\,20/f_s},\qquad
 e[n]=(1-a)|v[n]|+a e[n-1]
```

<img src="media/envelope.svg" alt="Filtered voice and its envelope" width="100%">

### 4a — One channel

**Implement** [`+asp/vocoderChannel.m`](+asp/vocoderChannel.m):

```matlab
[vy, vV, vEnv, vC] = asp.vocoderChannel(vVoice, vCarrier, dFs, dFc)
```

`vV`, `vEnv`, `vC` are filtered voice, its envelope and filtered carrier.
`vy` is the channel output. Reuse `bandFilter`. Do not normalise individual
channels; preserve their relative levels.

**Experiment:** Run [`task04_singleChannel.m`](task04_singleChannel.m) at
800 Hz. Inspect the four plotted intermediate/output signals. The envelope
must be nonnegative and smoother than the filtered voice. Either zero
input must give zero channel output.

### 4b — The complete vocoder

Use 11 channels with half-octave spacing:

```math
f_{c,k}=200\,2^{k/2}\;\mathrm{Hz},\qquad k=0,\ldots,10
```

<img src="media/filterBank.svg" alt="Eleven band-pass responses" width="100%">

**Implement** [`+asp/vocoder.m`](+asp/vocoder.m):

```matlab
vy = asp.vocoder(vVoice, vCarrier, dFs, vFc)
```

Combine all unnormalised channel outputs and peak-normalise the sum once
(if nonzero). The carrier is a 100 Hz sawtooth, provided in the task script.

**Experiment:** Complete [`task04.m`](task04.m). Listen to voice, carrier
and result at low volume. Compare their spectrograms with identical
parameters: `spectrogram(x,512,384,512,dFs,'yaxis')`. Use a common colour
scale. Recall the STFT from [Example 3](../03_STFT/README.md).

<img src="media/spectrograms.svg" alt="Voice, carrier and vocoder spectrograms" width="100%">

**Expected:** Finite output with the same length as the voice, peak
magnitude one for nonzero output, and intelligible robotic speech. Why is
the pitch fixed? Why would per-channel normalisation distort the result?

## To document

Submit your functions and scripts, EQ responses, band-pass responses,
single-channel plots, three spectrograms and interpretation.
