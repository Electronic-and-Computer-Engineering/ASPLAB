[Back to the overview](../README.md)

# Example 2 — Speech Recognition

Build a word recogniser. Instead of comparing audio samples directly, describe
words by their spectral energy distribution and compare these descriptions.

![Word recognition processing chain](media/blockDiagram.svg)

## Start here

Open `lab02-applications/02_SpeechRecognition` as the MATLAB **Current Folder**.
The recordings in [`files/words`](files/words) contain eight words from 16
speakers, sampled at 16 kHz. Each word has separate reference and test files.

Implement only the functions listed below. The experiment scripts are complete.
Run them in the Command Window, inspect the results and change parameters as
needed. Remove the intentional `error` in each function you implement.

| Task | Implement in `+asp/` | Run |
|---|---|---|
| [1 — Inspect speech](#task-1--inspect-speech) | None | `task01` |
| [2 — Fingerprint](#task-2--extract-a-fingerprint) | `fingerprint.m` (one part) | `task02` |
| [3 — Classifier](#task-3--recognise-a-word) | `recognize.m` | `task03` |
| [4 — Vocabulary](#task-4--extend-the-vocabulary) | None | `task04` |
| [5 — Time segments](#task-5--preserve-temporal-information) | Extend `fingerprint.m` | `task05` |

## Task 1 — Inspect speech

Run [`task01.m`](task01.m). It loads `yes_ref.wav` and `no_ref.wav` from
speaker `s01`, removes surrounding silence using the given `asp.trimWord`,
and displays the original signals, trimmed signals and spectra. Set
`bPlay = true` to listen at low volume.

![Speech activity and trimmed word](media/trimming.svg)

![Spectral comparison of two words](media/wordSpectrum.svg)

The trim function uses 10 ms frames and a threshold 20 dB below the strongest
frame; it joins nearby active frames and retains the intervening samples.
It returns a mono sample vector, not a feature vector. Spectra use 16384 FFT points. Which frequency ranges distinguish the
words? Why is comparing samples directly problematic?

## Task 2 — Extract a fingerprint

**Implement** [`+asp/fingerprint.m`](+asp/fingerprint.m).

```matlab
function mF = fingerprint(vw, dFs, iK)
```

Start with `iK = 1`. The input `vw` is a trimmed mono recording; `dFs = 16000`.
Return a column of 16 features (`mF`). For the supplied recordings, each
segment is shorter than the FFT length. Reduce the squared FFT magnitudes
to 16 band energies instead of comparing every bin.

Use the following notation:

| Symbol | Meaning |
|---|---|
| $`f_s`$ | Sampling frequency (`dFs`), 16000 Hz |
| $`L`$ | FFT length, 16384 |
| $`k`$ | Zero-based FFT bin index |
| $`f_k`$ | Bin frequency in Hz |
| $`X[k]`$ | Complex FFT coefficient of the trimmed signal or segment |
| $`b`$ | Band index, 1 to 16 |
| $`e_b`$ | Upper frequency edge of band b in Hz; $`e_0=0`$ |
| $`E_b`$ | Sum of squared FFT magnitudes in band b |
| $`q_b`$ | Relative band energy in dB |
| $`F_b`$ | Mean-centred feature in dB, row b of `mF` |

Use these 17 edges:

```math
e_0=0,\qquad e_b=100\cdot80^{(b-1)/15}\ \mathrm{Hz},\quad b=1,\ldots,16
```

![Logarithmically spaced band edges and 16 features](media/bands.svg)

For each band, sum the squared magnitudes of the nonnegative-frequency bins
inside it. Band 1 spans 0 to 100 Hz; the last edge is 8000 Hz.
Use the lower edge inclusively and the upper edge exclusively. The final
Nyquist bin is therefore excluded. The mathematical bin k corresponds to
MATLAB index k+1.

```math
E_b=\sum_{k:e_{b-1}\le f_k<e_b}|X[k]|^2,\quad f_k=kf_s/L,\quad L=16384
```

Normalise the energies by their sum, convert to dB and subtract the mean:

```math
q_b=10\log_{10}\left(\frac{E_b}{\sum_{i=1}^{16}E_i}+10^{-4}\right)
```

```math
F_b=q_b-\frac{1}{16}\sum_{i=1}^{16}q_i
```

The summation index $`i`$ runs over all 16 bands. The constant $`10^{-4}`$
is a dimensionless floor added after normalisation, preventing a logarithm
of zero. The same constant must be used for every band. Normalisation
removes the effect of a constant nonzero amplitude scaling; mean subtraction
centres the dB features around zero. For a zero-energy segment, return 16 zeros. MATLAB tools: `fft`, `abs`,
`sum`, `log10`, `mean`; use the frequency-axis construction from the tuner.

**Example:** For four illustrative energies `[1 1 2 4]`, the centred values
are approximately `[-2.26 -2.26 0.75 3.76]` dB.

**Run** [`task02.m`](task02.m). It plots both fingerprints and compares `yes`
with a scaled copy. Expected: 16 values, mean near zero; `yes` first and last
features approximately -7.11 and 9.34 dB. Scaling must not change the result.

## Task 3 — Recognise a word

Run [`task03.m`](task03.m) with `bClassify = false`. It creates three variables
in the workspace: `mUnknown` (`yes_test.wav`), `mYes` and `mNo` (references).
The script does not use your classifier in this mode.

Calculate the two errors yourself in the Command Window or a script of your
choice. Let $`F`$ be the unknown fingerprint (`mUnknown`) and $`R`$ one
reference (`mYes` or `mNo`). Both have 16 rows (frequency bands) and
$`K`$ columns (time segments; currently K = 1). $`F_{b,k}`$ and $`R_{b,k}`$
are the features at band b and segment k, in dB. The scalar $`e(F,R)`$
is their Euclidean distance; zero means identical features. Use:

```math
e(F,R)=\sqrt{\sum_{b=1}^{16}\sum_{k=1}^{K}(F_{b,k}-R_{b,k})^2}
```

![Unknown fingerprint compared with two references](media/compare.svg)

Expected: approximately 16 and 37 for the `yes` and `no` references.
Which word is more similar? How can the decision be automated for any number
of references?

**Implement** [`+asp/recognize.m`](+asp/recognize.m).

```matlab
function [sWord, vD] = recognize(mF, cRefs, cWords)
```

`mF` is the unknown fingerprint. `cRefs{i}` is the i-th reference matrix;
`cWords{i}` is its label. For example, `cWords = {'yes','no'}` and
`cRefs = {mYes,mNo}`. All matrices have the same size. Return the recognised
word (character vector) and a row vector `vD` with one error per reference,
in the original order. Develop your own decision algorithm; do not assume two
references or a particular number of columns.

Set `bClassify = true` in `task03.m` and rerun. Both test words should be
classified correctly. The script displays the errors and predicted labels.

## Task 4 — Extend the vocabulary

Run [`task04.m`](task04.m). It uses the given `loadReferences` and `testAll`
to evaluate two and eight words. Each test recording is compared only with
that speaker's own reference recordings. The script also plots the eight
errors for `s01/right_test.wav`.

![Ambiguity when comparing whole-word fingerprints](media/problem.svg)

Expected: about 31/32 and 80/128 correct, respectively. `right` may be mistaken
for `down`. Why does a single whole-word fingerprint lose sound-order information?

## Task 5 — Preserve temporal information

**Extend** [`+asp/fingerprint.m`](+asp/fingerprint.m). The parameter `iK` now
specifies the number of consecutive equal-length parts $`K`$. Let $`N`$
be the number of samples in the trimmed input `vw`, and $`L_p`$ the
number of samples per part (not the FFT length L):

```math
L_p=\left\lfloor N/K\right\rfloor
```

Use a positive integer K with nonempty parts. Part 1 starts at the first
sample; each subsequent part starts exactly $`L_p`$ samples later.
Discard the remaining samples.
Calculate one fingerprint per part and return
one column per part in a 16-by-K matrix. Reuse your Task 2 calculation.
`asp.recognize` must work unchanged.

![Temporal segments and fingerprint matrix](media/parts.svg)

Run [`task05.m`](task05.m). Compare the recognition counts and errors and
inspect the 16-by-4 fingerprint. Reference counts for the supplied recordings:

| K | Yes/no (32) | Down/right (32) | All words (128) |
|---:|---:|---:|---:|
| 1 | 31 | 24 | 80 |
| 2 | 28 | 28 | 84 |
| 4 | 29 | 28 | 93 |
| 8 | 27 | 25 | 90 |

Why does increasing K not always improve recognition? Try other words or
segment counts. As an extension, test multiple references per word from
other speakers; keep test recordings out of the reference set.

## To document

Submit your functions, representative spectra and fingerprints, the two
manual errors, recognition counts and an explanation of the `right` example.
