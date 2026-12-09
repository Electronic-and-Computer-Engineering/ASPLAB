[Back to the main page](../README.md)

# LAB 3 & 4 — Applications in Signal Processing

Build four applications using the signal-processing concepts from LAB 1 & 2.
Work independently. Open the current example folder in MATLAB; each has its
own `+asp` package. Do not add all example folders to the MATLAB path.
Follow the task table in each example README. Implement the listed functions
in `+asp`; the provided experiment scripts load the data, call your functions
and display the results. Run each script from its example folder. Change
parameters and develop your own experiments as needed. Start audio playback
at low volume.

| Example | Application |
|---|---|
| [1 — FFT Instrument Tuner](01_Tuner/README.md) | Estimate frequency and musical notes |
| [2 — Speech Recognition](02_SpeechRecognition/README.md) | Compare spectral fingerprints |
| [3 — STFT and Inverse STFT](03_STFT/README.md) | Remove a changing interference tone |
| [4 — Equalizer and Vocoder](04_EqualizerVocoder/README.md) | Shape sound with filters |

The STFT and equalizer use the shared [clarinet recording](files/aclarinet.mp3),
an unchanged copy of the LAB 1 & 2 audio. Keep the whole `lab02-applications`
folder together. Example 4 uses spectrograms to interpret the vocoder output;
the vocoder itself is a time-domain filter bank.

## Submitting

Submit your MATLAB functions, scripts and the results specified under
**To document** in each example. See [Submitting](../README.md#submitting).
