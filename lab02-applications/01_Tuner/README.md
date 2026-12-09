[Back to the overview](../README.md)

# Example 1 — FFT Instrument Tuner

Build a tuner that displays the measured frequency, musical note, MIDI number
and deviation in cents. Start with a synthetic tone; finish with a live
instrument.

## Start here

Open `lab02-applications/01_Tuner` as your MATLAB **Current Folder**.

1. Open the function named under **Implement** in each task.
2. Replace its `TODO` and `error` statements with your implementation. Save it.
3. Run the provided experiment by typing its name in the **Command Window**.
4. Compare the output with **Expected** before continuing.

Do not change function signatures. Functions in `+asp` are called with the
`asp.` prefix. The `task01.m` to `task06.m` scripts are already complete.
Only change their parameters when requested.

| Task | Implement in `+asp/` | Run |
|---|---|---|
| [1 — Generate a tone](#task-1--generate-a-tone) | `generateTone.m` | `task01` |
| [2 — Spectrum](#task-2--calculate-the-magnitude-spectrum) | `magSpectrum.m` | `task02` |
| [3 — Frequency](#task-3--estimate-the-frequency) | `estimateFrequency.m` | `task03` |
| [4 — Musical note](#task-4--identify-the-musical-note) | `midiToFrequency.m`, `nearestNote.m` | `task04` |
| [5 — Tuner](#task-5--combine-and-investigate-the-tuner) | `tuner.m` | `task05` |
| [6 — Live instrument](#task-6--test-a-live-instrument) | None | `task06` |

## Task 1 — Generate a tone

**Implement** [`+asp/generateTone.m`](+asp/generateTone.m).

```matlab
function [vx, vt] = generateTone(dF0, dA, dDur, dFs)
```

A known input allows us to check our later frequency estimate. Generate a
sinusoid with the following parameters:

| Symbol | MATLAB | Meaning |
|---|---|---|
| $`f_0`$ | `dF0` | Tone frequency in Hz |
| $`A`$ | `dA` | Signal amplitude |
| $`T`$ | `dDur` | Duration in seconds |
| $`f_s`$ | `dFs` | Sampling frequency in Hz |
| $`N`$ | — | Number of samples |
| $`n`$ | — | Integer sample index, starting at zero |
| $`t[n]`$ | `vt` | Sample times in seconds |
| $`x[n]`$ | `vx` | Signal samples |

```math
N=\mathrm{round}(Tf_s),\qquad n=0,\ldots,N-1
```

```math
t[n]=\frac{n}{f_s},\qquad x[n]=A\sin(2\pi f_0t[n])
```

- Create the sample indices using `:`.
- Calculate the time axis `vt` (seconds) and signal `vx` using the formulas.
- Return both as column vectors. Use `.'` to transpose if necessary.

**Experiment:** Run [`task01.m`](task01.m) by typing `task01`. It generates a
440 Hz tone (amplitude 1, duration 1 s, sampling frequency 44100 Hz), plots
the first five periods and plays it. Set the speaker volume low first.
Change `dF0` to 880 Hz in the script and rerun it.

**Expected:** 44100 samples; period 2.273 ms at 440 Hz, 1.136 ms at 880 Hz.
The second tone sounds one octave higher.

![First five periods of a 440 Hz sinusoid](media/generatedTone.svg)

## Task 2 — Calculate the magnitude spectrum

**Implement** [`+asp/magSpectrum.m`](+asp/magSpectrum.m).

```matlab
function [vX, vf] = magSpectrum(vx, dFs, iNfft)
```

We want to see the frequency components of `vx`. Use the FFT with length
`iNfft` (denoted by $`L`$, at least the number of input samples). For real
signals, retain only the nonnegative frequencies. The mathematical bin
index $`k`$ starts at zero; $`X[k]`$ is the complex FFT coefficient,
$`M[k]`$ its magnitude (`vX`), and $`f_k`$ its frequency in Hz (`vf`).
The input `vx` contains $`N`$ samples; `dFs` is $`f_s`$ in Hz.
The FFT length $`L`$ (`iNfft`) is independent of the number of input samples:

```math
M[k]=|X[k]|,\qquad f_k=\frac{kf_s}{L}
```

```math
k=0,\ldots,\left\lfloor\frac{L}{2}\right\rfloor
```

- Calculate the magnitude using `fft` and `abs`, without normalisation.
- Retain the specified bins. Bin 0 is MATLAB element 1.
- Return their magnitudes `vX` and frequencies `vf` (Hz) as column vectors of
  equal length. Accept a row or column vector as input.

**Experiment:** Type `task02`. The [provided script](task02.m) generates the
original 440 Hz tone, calls your function without zero-padding and plots its
spectrum. Locate the peak.

**Expected:** 22051 bins, 1 Hz bin spacing, peak magnitude 22050 at 440 Hz.
The plot below shows a frequency-axis excerpt, not the entire returned spectrum.

![Spectrum of the one-second 440 Hz tone](media/spectrum440.svg)

## Task 3 — Estimate the frequency

**Implement** [`+asp/estimateFrequency.m`](+asp/estimateFrequency.m).

```matlab
function dF0 = estimateFrequency(vX, vf, vRange)
```

The tuner must read the frequency automatically. Given `vX` and `vf` from
Task 2, return the frequency of the largest magnitude within the inclusive
interval `vRange = [fMin fMax]` (Hz). At least one bin lies in the interval.
The lower and upper search limits are `vRange(1)` and `vRange(2)` in Hz.
The output `dF0` is the estimated frequency $`\hat f_0`$ in Hz.
Return the frequency, not the magnitude or the index. In a tie, either
maximum is acceptable. Accept row or column vectors.

For example, the following spectrum has its largest value within 100–300 Hz
at **200 Hz**, although the overall maximum is at 0 Hz.

| Frequency (Hz) | 0 | 100 | 200 | 300 | 400 |
|---|---:|---:|---:|---:|---:|
| Magnitude | 20 | 2 | 9 | 3 | 15 |

Develop your own MATLAB implementation.

**Experiment:** Type `task03`. The [provided script](task03.m) generates
440 and 445 Hz tones at amplitudes 1 and 0.2 and estimates their frequencies.

**Expected:** 440 and 445 Hz, independent of amplitude.

**Discuss:** Will the strongest spectral peak always be the fundamental?

## Task 4 — Identify the musical note

MIDI numbers identify notes (0–127). Twelve semitones form an octave; the
frequency doubles every octave. A4 is MIDI 69 and our reference note.

![Equal-tempered note grid around A4](media/noteGrid.svg)

| Note | MIDI | Frequency (Hz) |
|---|---:|---:|
| C4 | 60 | 261.626 |
| A4 | 69 | 440.000 |
| C5 | 72 | 523.251 |
| A5 | 81 | 880.000 |

[Complete MIDI note table](MIDI_NOTES.md)

### 4a — Convert MIDI to frequency

**Implement** [`+asp/midiToFrequency.m`](+asp/midiToFrequency.m).

```matlab
function vF = midiToFrequency(vMidi, dFref)
```

Given MIDI numbers `vMidi` and the A4 reference frequency `dFref`, calculate
one frequency per MIDI number using the formula. Here $`m`$ is the MIDI
number, $`f(m)`$ is the corresponding frequency (`vF`) in Hz, and
$`f_\mathrm{ref}`$ is `dFref` in Hz. Preserve the input shape.
Use element-wise power (`.^`) in MATLAB.

```math
f(m)=f_\mathrm{ref}2^{(m-69)/12}
```

**Try:** Enter `asp.midiToFrequency([60 69 81],440)` in the Command Window.
The result should be approximately `[261.626 440 880]`.

### 4b — Find the note and its tuning deviation

**Implement** [`+asp/nearestNote.m`](+asp/nearestNote.m).

```matlab
function [sNote, dCents, iMidi] = nearestNote(dF0, dFref)
```

1. Calculate the nearest MIDI number `iMidi` from `dF0` (measured Hz) and
   `dFref` (A4 reference in Hz). In the formula $`\hat f_0`$ is `dF0`,
   $`f_\mathrm{ref}`$ is `dFref`, and $`m`$ is the integer output `iMidi`:

   ```math
   m=\mathrm{round}\left(69+12\log_2\frac{\hat f_0}{f_\mathrm{ref}}\right)
   ```

2. Construct the note name `sNote`. The pitch class is the remainder when
   dividing MIDI by 12, and the octave is the integer quotient minus one.
   Use the given `cNames` cell array: MIDI 69 has pitch class 9 (A), hence
   MATLAB cell index 10, and octave 4. The resulting name is `'A4'`.
3. Reuse `asp.midiToFrequency` to obtain the exact note frequency and
   calculate the deviation `dCents` (positive = sharp, negative = flat):

   ```math
   c=1200\log_2\left(\frac{\hat f_0}{f(m)}\right)
   ```

Here $`c`$ is `dCents` in cents (100 cents per semitone), and $`f(m)`$
is the reference frequency of the identified note, not the A4 frequency.

Assume positive frequencies mapping to MIDI 0–127. Use sharp note names and
international notation (B = B natural, A# = B-flat).

**Experiment:** Type `task04` after implementing both functions. The
[provided script](task04.m) prints MIDI frequencies and tuning deviations.

**Expected:**

| Measured (Hz) | A4 reference (Hz) | Note / MIDI | Cents |
|---:|---:|---|---:|
| 440 | 440 | A4 / 69 | 0.00 |
| 442 | 440 | A4 / 69 | +7.85 |
| 445 | 440 | A4 / 69 | +19.56 |
| 442 | 442 | A4 / 69 | 0.00 |

## Task 5 — Combine and investigate the tuner

**Implement** [`+asp/tuner.m`](+asp/tuner.m).

```matlab
function [dF0, sNote, dCents, iMidi] = tuner(vx, dFs, iNfft, vRange, dFref)
```

Connect the three functions as shown below. Pass their outputs to the next
function and supply the matching parameters. Return the estimated frequency
and all three note results. Do not duplicate existing calculations.
`vx` is the sample vector, `dFs` the sampling rate in Hz, `iNfft` the FFT
length, `vRange` the frequency search interval in Hz and `dFref` the
reference A4 frequency in Hz. The four outputs have the meanings from
Tasks 3 and 4.

![Processing chain using the functions from Tasks 2 to 4](media/tunerChain.svg)

**Experiment:** Predict the frequency grid spacing for the four cases below.
Then type `task05`. The [provided script](task05.m) runs your tuner on an
82.41 Hz tone, displays each result and compares the two 0.1 s spectra.

```math
\Delta f=\frac{f_s}{L}
```

Here $`\Delta f`$ is the frequency grid spacing in Hz; $`L`$ is the FFT
length, $`N`$ the number of observed samples, $`f_s`$ the sampling frequency
and $`T=N/f_s`$ the observation duration. Without zero-padding, $`L=N`$
and $`\Delta f=1/T`$.

**Expected** (sampling frequency 44100 Hz, A4 reference 440 Hz):

| Duration (s) | FFT length | Grid (Hz) | Estimate (Hz) | Note |
|---:|---:|---:|---:|---|
| 0.1 | 4410 | 10 | 80 | D#2 |
| 0.5 | 22050 | 2 | 82 | E2 |
| 1 | 44100 | 1 | 82 | E2 |
| 0.1 | 65536 | 0.673 | 82.10 | E2 |

![Effect of a longer observation](media/blockLength.svg)

![Effect of zero-padding on the frequency grid](media/zeroPadding.svg)

**Discuss:** Why does a longer observation improve frequency resolution,
whereas zero-padding only provides a denser frequency grid? Why is the
80 Hz estimate identified as the wrong note?

## Task 6 — Test a live instrument

**No new function is required.** [`task06.m`](task06.m) uses the provided
[`asp.runLiveTuner`](+asp/runLiveTuner.m) to pass recorded microphone blocks
to your own `asp.tuner` function.

1. Type `task06` and allow microphone access if requested.
2. Play or listen to a sustained clarinet note. Read frequency, MIDI number,
   note name and cents. Compare with a known sounding note.
3. Close the display to stop. Change `dDur` in `task06.m` from 0.25 to 0.5 s,
   rerun and compare the display's response and stability.

The tuner reports concert pitch: written C on a B-flat clarinet sounds as
B-flat (A#). The acquisition is blockwise, not gap-free streaming.

If needed, check microphone permissions and input level. The initial search
range is 100–1500 Hz. If 44100 Hz is unsupported, try 48000 Hz; keep `iNfft`
at least as large as the sample count. If no microphone is available,
document that the live test was not performed.

**Discuss:** Does the tuner always detect the fundamental? What happens
when the played note changes?

## To document

Submit your six implemented functions, the Task 2 spectrum, Task 5 plot and
results, and a short description of the live test. Explain the effects of
block length and zero-padding and any incorrect note detection.
