[⬅ Back to the overview](../README.md)

# Example 1 — FFT Instrument Tuner

Develop a tuner that estimates the frequency, musical note and tuning
deviation of a tone. Implement the individual functions and combine them to
analyse a live instrument.

## Setup

Open `lab02-applications/01_Tuner` as the MATLAB Current Folder. Complete the
functions in `+asp` (replace the intentional `error` statements) and the
corresponding `task*.m` scripts. Call package functions using
`asp.functionName(...)`. Each task script is an independent experiment.

## Tasks

| Task | Goal |
|---|---|
| [1](#task-1--generate-a-tone) | Generate a tone |
| [2](#task-2--calculate-the-magnitude-spectrum) | Calculate its spectrum |
| [3](#task-3--estimate-the-frequency) | Estimate its frequency |
| [4](#task-4--identify-the-musical-note) | Determine MIDI, note and cents |
| [5](#task-5--combine-and-investigate-the-tuner) | Build and investigate the tuner |
| [6](#task-6--test-a-live-instrument) | Apply it to microphone audio |

## Task 1 — Generate a tone

A synthetic tone provides a known reference for testing the tuner.

```math
N=\operatorname{round}(Tf_s),\qquad
n=0,\ldots,N-1,\qquad t[n]=\frac{n}{f_s}
```

```math
x[n]=A\sin(2\pi f_0t[n])
```

Use MATLAB's colon operator to create sample indices, `sin` to generate the
signal and `.'` to transpose vectors. The plot shows the first five periods
of the specified 440 Hz tone (samples connected by lines).

<img src="media/generatedTone.svg" alt="First five periods of a 440 Hz sinusoid" width="100%">

**Implement** [`+asp/generateTone.m`](+asp/generateTone.m):

```matlab
[vx, vt] = asp.generateTone(dF0, dA, dDur, dFs)
```

Return the samples and time axis (seconds) as column vectors.

**Experiment:** Complete and run [`task01.m`](task01.m). Generate a tone with
$`f_0=440`$ Hz, $`A=1`$, $`f_s=44100`$ Hz and $`T=1`$ s. Plot the first five periods,
label the axes and listen using `soundsc(vx,dFs)` at low volume. Change $`f_0`$
and observe the result.

**Expected:** 44100 samples; period approximately 2.273 ms; amplitude 1.

## Task 2 — Calculate the magnitude spectrum

The magnitude spectrum reveals the frequency components of the signal.
For an FFT length $`L\ge N`$, use `fft(vx,iNfft)` and `abs`. For a real signal,
retain the nonnegative-frequency bins without amplitude normalisation:

```math
M[k]=|X[k]|,\qquad f_k=\frac{kf_s}{L},\qquad
k=0,\ldots,\lfloor L/2\rfloor
```

Remember that MATLAB indices start at 1, but $`k`$ starts at 0.

<img src="media/sineSpectrum.svg" alt="Magnitude spectrum for a 0.1 s tone" width="100%">

**Implement** [`+asp/magSpectrum.m`](+asp/magSpectrum.m):

```matlab
[vX, vf] = asp.magSpectrum(vx, dFs, iNfft)
```

Accept real row or column vectors; return magnitude and frequency (Hz) as
column vectors of equal length.

**Experiment:** Complete and run [`task02.m`](task02.m). Generate the 440 Hz
signal from Task 1, use $`L=N`$ and plot magnitude versus frequency (0–1000 Hz).

**Expected:** 22051 bins, 1 Hz spacing, largest magnitude 22050 at 440 Hz.

## Task 3 — Estimate the frequency

A tuner must extract a numerical frequency from the spectrum automatically.

**Implement** [`+asp/estimateFrequency.m`](+asp/estimateFrequency.m):

```matlab
dF0 = asp.estimateFrequency(vX, vf, vRange)
```

Develop a method that returns the frequency of a largest magnitude within
`vRange = [fMin fMax]` (inclusive, at least one bin). It must work for any
FFT grid. In a tie, either maximum is acceptable.

**Experiment:** Complete and run [`task03.m`](task03.m). Estimate 440 Hz and
445 Hz tones with amplitudes 1 and 0.2, $`T=1`$ s, no padding and a search
range of 60–1000 Hz.

**Expected:** 440 Hz and 445 Hz, independent of amplitude.

**Discuss:** Is the strongest component of an instrument always its
fundamental frequency?

## Task 4 — Identify the musical note

MIDI numbers identify notes. In equal temperament, 12 semitones form an
octave; increasing the MIDI number by 12 doubles the frequency. Middle C
is MIDI 60, and A4 is MIDI 69 (normally $`f_\mathrm{ref}=440`$ Hz).

```math
f(m)=f_\mathrm{ref}2^{(m-69)/12}
```

```math
m=\operatorname{round}\left(69+12\log_2\frac{\hat f_0}{f_\mathrm{ref}}\right)
```

The pitch class is $`m\bmod 12`$ (0 = C, 1 = C#, etc.); the octave is
$`\lfloor m/12\rfloor-1`$. Use the given pitch-class cell array (MATLAB uses
curly braces to access a name). MIDI numbers range from 0 to 127.

<img src="media/noteGrid.svg" alt="Equal-tempered note grid" width="100%">

| Note | MIDI | Frequency (Hz) |
|---|---:|---:|
| C4 | 60 | 261.626 |
| A4 | 69 | 440.000 |
| C5 | 72 | 523.251 |
| A5 | 81 | 880.000 |

See the [complete MIDI note reference](MIDI_NOTES.md) for all 128 notes.
Use the formula, not rounded table values, for calculations.

The deviation from the nearest note is measured in cents (100 cents per
semitone; positive = sharp, negative = flat):

```math
c=1200\log_2\left(\frac{\hat f_0}{f(m)}\right)
```

**Implement** [`+asp/midiToFrequency.m`](+asp/midiToFrequency.m) and
[`+asp/nearestNote.m`](+asp/nearestNote.m):

```matlab
vF = asp.midiToFrequency(vMidi, dFref)
[sNote, dCents, iMidi] = asp.nearestNote(dF0, dFref)
```

Preserve the MIDI input shape in `vF`. Reuse `midiToFrequency` in
`nearestNote`. Assume a positive frequency and a valid nearest MIDI number.
Use international note names (B = B natural, A# = B-flat). MATLAB's `mod`,
`floor`, `round`, `log2`, `.^` and `sprintf` may be useful.

**Experiment:** Complete and run [`task04.m`](task04.m). Display frequencies
for MIDI 60–72. Test 440, 442 and 445 Hz at both reference tunings below.

| Measured (Hz) | A4 reference (Hz) | Note / MIDI | Cents |
|---:|---:|---|---:|
| 440 | 440 | A4 / 69 | 0.00 |
| 442 | 440 | A4 / 69 | +7.85 |
| 445 | 440 | A4 / 69 | +19.56 |
| 442 | 442 | A4 / 69 | 0.00 |

## Task 5 — Combine and investigate the tuner

Combine the existing functions into one reusable processing chain:

```text
Audio samples -> magSpectrum -> estimateFrequency -> nearestNote
                  |                                  |
              magnitude, Hz                     note, cents, MIDI
```

**Implement** [`+asp/tuner.m`](+asp/tuner.m):

```matlab
[dF0, sNote, dCents, iMidi] = asp.tuner(vx, dFs, iNfft, vRange, dFref)
```

Reuse your previous functions instead of duplicating their calculations.

The FFT grid spacing is $`\Delta f=f_s/L`$. Without zero-padding ($`L=N`$),
$`\Delta f=1/T`$. A longer observation can improve frequency resolution;
zero-padding only samples the same spectrum on a finer frequency grid.

<img src="media/coarseBins.svg" alt="Coarse frequency grid" width="100%">

<img src="media/blockLength.svg" alt="Longer observation block" width="100%">

<img src="media/zeroPadding.svg" alt="Zero-padding" width="100%">

**Experiment:** Complete and run [`task05.m`](task05.m). Generate an 82.41 Hz
tone ($`A=1`$, $`f_s=44100`$ Hz), use a search range of 60–1000 Hz and an A4
reference of 440 Hz. Predict the grid spacing, display frequency, note and
cents for each case and plot both 0.1 s spectra on the same axes.

| Duration | FFT length | Grid (Hz) | Expected (Hz) | Note |
|---:|---:|---:|---:|---|
| 0.1 s | 4410 | 10 | 80 | D#2 |
| 0.5 s | 22050 | 2 | 82 | E2 |
| 1 s | 44100 | 1 | 82 | E2 |
| 0.1 s | 65536 | 0.673 | 82.10 | E2 |

**Discuss:** Why can zero-padding improve a single-tone estimate without
improving intrinsic frequency resolution?

## Task 6 — Test a live instrument

Replace the synthetic signal with microphone samples. The acquisition and
live display are provided; your signal-processing functions remain unchanged.

**Experiment:** Complete and run [`task06.m`](task06.m). Connect your tuner to
[`asp.runLiveTuner`](+asp/runLiveTuner.m) using its interface:

```matlab
asp.runLiveTuner(hTuner, dFs, dDur, iNfft, vRange, dFref)
```

Pass `@asp.tuner` as the function handle and the parameters from `task06.m`.
Play a sustained note and observe the frequency, MIDI number, note and cents.
Close the display to stop. Acquisition is blockwise, not gap-free streaming.

**Discuss:** Is the note stable? Does the estimator select a harmonic instead
of the fundamental? Compare different block lengths and FFT lengths. The
tuner reports concert pitch: written C on a B-flat clarinet sounds as B-flat.
Compare against a known sounding note or reference tuner if available.

**If necessary:** Allow microphone access, check input level and device,
adjust the search range (default 100–1500 Hz) or try 48000 Hz with an FFT
length at least as large as the block. The display ignores very quiet blocks.
If no microphone is available, document that the live test was not performed.

## To document

Submit your functions and experiment scripts, Task 2 spectrum, Task 5 plot
and results, and a brief description of the live test. Explain the frequency
grid effect and any incorrect note detection.

[⬆ Back to the overview](../README.md)
