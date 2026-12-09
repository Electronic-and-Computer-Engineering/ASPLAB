[Back to the overview](../README.md)

# Example 2 — Speech Recognition

Recognise a spoken word by comparing its spectral features with reference
recordings. No neural network or training is needed.

<img src="media/blockDiagram.svg" alt="Word recogniser" width="100%">

**Data:** [`files/words`](files/words) contains 16 speakers (`s01`–`s16`),
each with eight words and a separate reference (`_ref.wav`) and test
(`_test.wav`) recording. All recordings use 16 kHz. Work in this example folder.

## Tasks

| Task | Goal |
|---|---|
| [1](#task-1--inspect-the-recordings) | Compare two spoken words |
| [2](#task-2--extract-a-fingerprint) | Describe the spectrum with 16 numbers |
| [3](#task-3--recognise-a-word) | Develop a classifier |
| [4](#task-4--extend-the-vocabulary) | Recognise eight words |
| [5](#task-5--preserve-temporal-information) | Improve recognition with time segments |

## Task 1 — Inspect the recordings

Speech contains silence and different sounds. The given `asp.trimWord`
extracts a word using energy in 10 ms frames and a threshold 20 dB below
the loudest frame. It joins nearby active regions.

<img src="media/trimming.svg" alt="Word extraction" width="100%">
<img src="media/wordSpectrum.svg" alt="Power spectra of yes and no" width="100%">

**Experiment:** Complete [`task01.m`](task01.m). Listen to the reference
recordings of `yes` and `no` from `s01`, plot their original and trimmed
signals and compare their one-sided squared FFT magnitudes in dB using
16384 FFT points. Use a small positive floor before the logarithm.

**Discuss:** Which sound in `yes` produces strong high-frequency energy?
Why is it useful to remove silence before comparison?

## Task 2 — Extract a fingerprint

Instead of comparing thousands of FFT bins, group squared magnitudes into
16 frequency bands. The band edges are 0 Hz followed by 16 logarithmically
spaced values between 100 and 8000 Hz, inclusive.

<img src="media/bands.svg" alt="Spectral band energies" width="100%">

For a segment with FFT length $`L=16384`$, use its nonnegative frequencies
$`f_k=kf_s/L`$, including Nyquist. For band $`b`$ with lower and upper edges
$`e_b,e_{b+1}`$, define

```math
E_b=\sum_{k:e_b\le f_k<e_{b+1}}|X[k]|^2
```

Convert the energy shares to dB and centre the result:

```math
q_b=10\log_{10}\left(\frac{E_b}{\sum_{i=1}^{16}E_i}+10^{-4}\right),
\qquad F_b=q_b-\frac{1}{16}\sum_{i=1}^{16}q_i
```

Assume nonzero energy in the retained bands. Normalising by total energy
removes constant amplitude scaling; centring describes relative spectral shape.

**Worked example:** Four illustrative bands have energies `[1 1 2 4]`.
Their sum is 8. After normalisation, dB conversion and centring, the values
are approximately `[-2.26 -2.26 0.75 3.76]` dB.

**Implement** [`+asp/fingerprint.m`](+asp/fingerprint.m):

```matlab
mF = asp.fingerprint(vw, dFs, iK)
```

Return a 16-by-`iK` matrix. Begin with `iK = 1` (whole word); extend the
function to multiple parts in Task 5. Use `fft`, `abs`, `sum` and `log10`.

**Experiment:** Complete [`task02.m`](task02.m). Plot the fingerprints of
`yes` and `no` with `bar`. Compare a recording with a scaled copy.

**Expected:** For `s01/yes_ref.wav`, first and last feature approximately
−7.11 and 9.34 dB; mean approximately zero. Scaling a nonzero recording
should not change its fingerprint except for rounding.

## Task 3 — Recognise a word

Compare the fingerprint of an unknown recording with a reference using
this error measure (both matrices must have the same size; K is the
number of time segments, initially one):

```math
e(F,R)=\sqrt{\sum_{b=1}^{16}\sum_{k=1}^{K}(F_{b,k}-R_{b,k})^2}
```

A smaller error means a more similar fingerprint.

<img src="media/compare.svg" alt="Comparing fingerprints of two words" width="100%">

**Experiment:** In [`task03.m`](task03.m), manually load the two reference
recordings and `yes_test.wav`, trim them, generate fingerprints and compute
both errors. How would you decide which word was spoken?

**Implement** [`+asp/recognize.m`](+asp/recognize.m):

```matlab
[sWord, vD] = asp.recognize(mF, cRefs, cWords)
```

Develop an algorithm for any number of references. `cRefs{i}` is one
reference matrix and `cWords{i}` its label; return the recognised label and
an error for every reference in the same order. Cell arrays use `{}` for
accessing their contents. Call your function for both test words.

**Expected:** For the `s01` test word `yes`, errors of about 16 and 37 to
`yes` and `no`, respectively. The recognised word is `yes`.

## Task 4 — Extend the vocabulary

Use the same recognition function for eight words: `yes`, `no`, `up`,
`down`, `left`, `right`, `go`, `stop`. The given `loadReferences` loads the
reference fingerprints for a speaker; `testAll(cWords,iK)` evaluates each
speaker's test recordings against that speaker's own references.

**Experiment:** Complete [`task04.m`](task04.m). Evaluate yes/no and all
eight words, then classify `s01/right_test.wav` and plot its eight errors.

<img src="media/problem.svg" alt="A confused word" width="100%">

**Expected:** 31/32 for yes/no, about 80/128 for all words. With one part,
`right` may be confused with `down` (errors approximately 22 and 19).
Why does a spectrum of the entire word lose information about sound order?

## Task 5 — Preserve temporal information

Divide the trimmed word into $`K`$ consecutive parts of equal length
$`\lfloor N/K\rfloor`$ (discard any remainder). Compute the fingerprint of
each part independently and store its 16 features in one column.

<img src="media/parts.svg" alt="Temporal fingerprint matrix" width="100%">

**Implement:** Extend `asp.fingerprint` to support arbitrary positive `iK`
with nonempty parts. The same error measure and classifier must work
without changes for matrices of size 16-by-`iK`.

**Experiment:** Complete [`task05.m`](task05.m). Plot the 16-by-4 fingerprint
of `yes` with `imagesc`. Evaluate $`K=1,2,4,8`$ for all three vocabularies and
repeat the `right` classification at $`K=4`$.

| K | Yes/no (32) | Down/right (32) | All words (128) |
|---:|---:|---:|---:|
| 1 | 31 | 24 | 80 |
| 2 | 28 | 28 | 84 |
| 4 | 29 | 28 | 93 |
| 8 | 27 | 25 | 90 |

These are reference counts for the specified data and feature definition.

**Discuss:** Why can additional parts make recognition worse? How would you
extend the same classifier to multiple reference recordings per word from
different speakers? Keep reference and test recordings separate.

## To document

Submit your functions and scripts, spectra and fingerprints, recognition
errors for the `right` example, recognition counts and interpretation.
