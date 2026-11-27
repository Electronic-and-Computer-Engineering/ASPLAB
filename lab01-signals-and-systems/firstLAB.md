# Computer Laboratory 1 & 2 — Discrete-Time Signals and Systems

FH JOANNEUM — Applied Signal Processing

**→ [Before you start](../NOTE.md)**

> **For every exercise in which audio examples are played, start with a low
> volume.**

> **About the thinking aids.** Each example ends with a *Thinking aid* block.
> It shows the MATLAB mechanism a task needs — indexing, vectorisation, a test
> pattern — and nothing more, written to the course MATLAB Coding Conventions. The derivations, the parameter choices and all
> questions asked in the text remain yours to answer.

---

## Contents

- [0. Writing a MATLAB function](#0-writing-a-matlab-function)
  - [A function lives in its own file](#a-function-lives-in-its-own-file)
  - [Several inputs and several outputs](#several-inputs-and-several-outputs)
  - [Where MATLAB looks for it](#where-matlab-looks-for-it)
  - [Package folders: +](#package-folders-)
  - [Naming convention used in this course](#naming-convention-used-in-this-course)
  - [Test it immediately](#test-it-immediately)
- [Example 1: Special Signals](#example-1-special-signals)
- [Example 2: Representation of DT Signals](#example-2-representation-of-dt-signals)
- [Example 3: Convolution](#example-3-convolution)
- [Example 4: Sounds](#example-4-sounds)
- [Example 5: Pre-Processing filter](#example-5-pre-processing-filter)
- [Example 6: Discrete-Time Fourier Transform — Implementation](#example-6-discrete-time-fourier-transform--implementation)
- [Example 7: Discrete-Time Fourier Transform — A Tuner](#example-7-discrete-time-fourier-transform--a-tuner)

## 0. Writing a MATLAB function

Almost every task below asks you to *write a function*. If you have only ever
written scripts, start here.

### A function lives in its own file

The file name and the function name must be identical. A function
`convASP` goes into a file called `convASP.m`:

```matlab
function [vconOut] = convASP(vInput1, vInput2)
%CONVASP  Convolution of two finite-length sequences.
%
%   vconOut = convASP(vInput1, vInput2) returns the linear convolution
%   of the two input vectors.

    % ... your code here ...
    vconOut = ...;
end
```

- Everything after `function` up to `end` is the body.
- The names in brackets on the left are what the function *returns*, the
  names in parentheses are what it *receives*.
- The comment block directly under the `function` line is what `help convASP`
  will print. Write it — you will thank yourself in three weeks.

### Several inputs and several outputs

```matlab
function [vxe, vxo] = analyzeSignal(vn, vx)
```

Called like this:

```matlab
[vEven, vOdd] = analyzeSignal(vn, vx);   % both outputs
vEven         = analyzeSignal(vn, vx);   % only the first one
```

### Package folders: `+`

A folder whose name begins with `+` is a **package**, a namespace of its own.
Collect your own functions in one:

```
lab01-signals-and-systems/
├── firstLAB.md
└── +asp/
    ├── delta.m
    ├── step.m
    ├── convASP.m
    └── analyzeSignal.m
```

You then call them with the package name in front:

```matlab
vd = asp.delta(vn);
vy = asp.convASP(vx, vh);
```

Three things to know:

1. **Put the *parent* of `+asp` on the path, never `+asp` itself.** In the
   layout above that is the lab folder. Adding the `+asp` folder directly does
   not work and MATLAB warns about it.
2. Inside the package, your functions call each other **without** the prefix —
   `convASP.m` can simply write `delta(vn)`.
3. `help asp.convASP` and `doc asp.convASP` work exactly as for any other
   function.
The prefix is also the point: `asp.median` and the built-in `median` can
coexist peacefully. Nothing of yours can ever shadow anything of MATLAB's.

### Naming convention used in this course

The function signatures in this assignment use a prefix for the data type.
Please keep to it — it makes your code readable in the delivery interview:

| Prefix | Meaning | Example |
|---|---|---|
| `v` | vector | `vx`, `vn`, `vw` |
| `m` | matrix | `mX` |
| `d` | scalar, double | `dFs`, `dAlpha` |
| `i` | scalar, integer | `iN`, `iLength` |
| `b` | boolean | `bLinear` |
| `s` | string | `sNote` |
| `c` | cell array | `cSystems` |

### Test it immediately

Write the function, then check it against something you already trust —
a hand-calculated example, or a MATLAB built-in:

```matlab
vx = [1 5 -1 6 3];
vh = [1 2 1];
norm(convASP(vx,vh) - conv(vx,vh), 2)     % should be 0, or very close
```

If that number is not essentially zero, fix the function before moving on.

### Thinking aid

Two small habits that pay off in every example below.

The header from the coding conventions, written once and copied from then on.
`nargout` is the number of outputs requested at the call site, so the second
part is only computed when somebody asks for it:

```matlab
function [vxe, vxo] = analyzeSignal(vn, vx)
%ANALYZESIGNAL Even and odd part of a discrete-time signal.
%
%   [vxe, vxo] = analyzeSignal(vn, vx) splits the signal vx, defined on
%   the index vector vn, into its even and its odd part.
%
% Authors:
%   Your Name <your.name@edu.fh-joanneum.at>
%
%--------------------------------------------------------------------------

  vxe = ...;
  if nargout > 1
    vxo = ...;
  end
end
```

Turn the test above into one line you can re-run after every change:

```matlab
addpath('..');
sErr = norm(asp.convASP(vx, vh) - conv(vx, vh), 2);
assert(sErr < 1e-12, 'convASP does not match conv: %.3e', sErr);
```

---

## Example 1: Special Signals

Investigate in the MATLAB functions `ones`, `zeros`, `find` using MATLAB help
— these functions could indeed be useful.

Special signals play a crucial role in DSP. They are used to determine the
impulse response and they support the representation of signals. In this very
first task, implement the delta function and the step function as standalone
functions:

```math
\delta[n] = \begin{cases} 1, & \text{if } n = 0 \\ 0, & \text{if } n \neq 0 \end{cases}
\qquad\qquad
u[n] = \begin{cases} 1, & \text{if } n \geq 0 \\ 0, & \text{if } n < 0 \end{cases}
```

$\qquad\qquad\qquad\qquad\qquad\qquad\qquad\qquad$ for $-20 \leq n \leq 20$.

> **HINT:** Try to use a generated $n$ vector, which consists of the indices,
> as the input for the two functions.

After your implementation, test your functions and `stem` the following
signals, all for $-20 \leq n \leq 20$:

**(a)** $\delta[n+1]$, $\quad \delta[n-3]$, $\quad \delta[n+6]$

**(b)** $u[n+5]$, $\quad u[n]$, $\quad u[n-3]$

**(c)** $3\delta[n+1] + n^2\left(u[n+5]-u[n+4]\right) + 10(0.5)^n$

> **HINT:** Every one of these signals can be built from `delta` and `step`
> alone, without a single `if` and without a loop. Two steps subtracted from
> each other give you a window — that is the trick behind most of them.

### Thinking aid

The idiom that replaces `if`: a comparison on a vector returns a logical
vector, and `double` turns it into the $0/1$ amplitudes you want. The index
vector is a column, as the conventions ask:

```matlab
vn = (-20:20).';
vMask = double(vn >= 0);
```

A shift lives in the **argument**, not in the result — $\delta[n+1]$ is your
function evaluated at `vn+1`:

```matlab
vd1 = asp.delta(vn + 1);
vu5 = asp.step(vn + 5);
```

Build (c) term by term, with element-wise operators (`.^`, `.*`) throughout:

```matlab
vx = 3*asp.delta(vn+1) ...
     + (vn.^2) .* (asp.step(vn+5) - asp.step(vn+4)) ...
     + 10*(0.5).^vn;

stem(vn, vx, 'filled')
grid on
xlabel('n')
ylabel('x[n]')
```

A good self-check on the shift direction: the window
$u[n+5]-u[n+4]$ is exactly **one** sample wide. If your middle term is wider
than one sample, or sits at the wrong index, the sign of a shift is flipped.

---

## Example 2: Representation of DT Signals

Investigate in the MATLAB functions `imag`, `real`, `fliplr`, `circshift`
using MATLAB help.

Use the signal

```math
x[n] = (-0.2 + j0.3)^n \sin\left(\tfrac{\pi}{4}n\right)\left(u[n+3]-u[n-5]\right)
```

for the following tasks.

**(a)** Write a function `[vxe,vxo] = analyzeSignal(vn,vx)` which calculates
the even part $x_e[n]$ and the odd part $x_o[n]$ of the signal $x[n]$.

**(b)** Plot the real part and the imaginary part of $x_e[n]$. Does the result
agree with your expectations?

**(c)** Plot the real part and the imaginary part of $x_o[n]$. Does the result
agree with your expectations?

**(d)** Apply the function `analyzeSignal(vn,vx)` to the signals
$x_r[n] = \Re(x[n])$ and $jx_i[n] = j\Im(x[n])$.

**(e)** Plot the signals $x_{r,e}[n]$ and $x_{r,o}[n]$. Do the results agree
with (b) and (c)? Why or why not?

**(f)** Plot the signals $x_{i,e}[n]$ and $x_{i,o}[n]$. Do the results agree
with (b) and (c)? Why or why not?

### Thinking aid

Generating the signal — element-wise everywhere, the window from Example 1:

```matlab
vn = (-8:8).';
vx = ((-0.2 + 1j*0.3).^vn) .* sin(pi*vn/4) ...
     .* (asp.step(vn+3) - asp.step(vn-5));
```

The even and odd parts are built from $x[n]$ and $x[-n]$,

```math
x_e[n] = \tfrac{1}{2}\left(x[n] + x[-n]\right)
\qquad\qquad
x_o[n] = \tfrac{1}{2}\left(x[n] - x[-n]\right)
```

and inside MATLAB $x[-n]$ is the reversed vector — `flipud` for the column
vectors used here, `fliplr` for rows — **but only if `vn` is symmetric about
zero**, because reversing the vector also reverses the index axis:

```matlab
vxRev = flipud(vx);             % equals x[-n] only for vn = (-M:M).'
```

The window $u[n+3]-u[n-5]$ supports the signal from $n=-3$ to $n=4$, which is
*not* symmetric — so choose the index range `vn` wide enough that both $x[n]$
and $x[-n]$ fit inside it.

One probe catches most indexing errors:

```matlab
max(abs(vx - (vxe + vxo)))      % must be ~0 by construction
```

Plotting real and imaginary part separately:

```matlab
subplot(2, 1, 1)
stem(vn, real(vxe), 'filled')
ylabel('Re\{x_e\}')
grid on

subplot(2, 1, 2)
stem(vn, imag(vxe), 'filled')
ylabel('Im\{x_e\}')
xlabel('n')
grid on
```

For (d) nothing new is needed — the same function, called with `real(vx)` and
with `1j*imag(vx)`. When you compare (e) and (f) against (b) and (c), the
question to ask is how the splitting behaves when a signal is added to another
one.

---

## Example 3: Convolution

Investigate in the MATLAB functions `audioread`, `sound` using MATLAB help.

For a given input signal $x[n] = [1,5,-1,6,3]$ and a system output signal
$y[n] = 3x[n]-4x[n-2]+6x[n-4]$, compute the convolution of two vectors.

**(a)** Determine the impulse response $h[n]$ of the given system,
analytically.

**(b)** Write a function `[vconOut] = convASP(vInput1, vInput2)` which
calculates the convolution of the input vectors. Compare your results with the
built-in MATLAB function `conv`.

**(c)** Generate the following impulse response

```math
h_{ech}[n] = \sum_{k=0}^{\infty}\alpha^k\,\delta(n-kN)
```

for $\alpha = 0.7$ and $N = 4$, for $-20 \leq n \leq 20$.

**(d)** Investigate the audio file [`files/aclarinet.mp3`](files/aclarinet.mp3)
and load it into your workspace using `audioread`. What is the sampling rate of
the loaded signal? How many samples are needed to represent $1\,\text{s}$, or
$100\,\text{ms}$? Investigate and try the function `sound` — what happens if
you replay the same (already loaded) file with a different sampling rate?

**(e)** Load [`files/aclarinet.mp3`](files/aclarinet.mp3) into your workspace
using `audioread` and compute the convolution with the generated impulse
response $h_{ech}$. At the beginning, just use the first $2$ seconds of the
sound file. Set $N$ to a number of samples for $100\,\text{ms}$, or
$200\,\text{ms}$. Play the result using `sound`. What do you notice? After
that, set the values $\alpha$ and $N$ to your own desire. How could we speed
up the convolution itself? This effect just appears to be offline.

### Thinking aid

For (a), writing the output as a sum of shifted inputs,

```math
y[n] = \sum_k h[k]\,x[n-k]
```

lets you read the coefficients of $h[n]$ off the given $y[n]$ directly — no
computation required.

For (b), the convolution sum as *superposition of shifted, scaled copies* needs
one loop over the shorter vector only; the inner operation stays vectorised.
Forcing both inputs to columns first makes the function independent of how the
caller orients them:

```matlab
vInput1 = vInput1(:);
vInput2 = vInput2(:);
sL1 = numel(vInput1);
vconOut = zeros(sL1 + numel(vInput2) - 1, 1);
for k = 1:numel(vInput2)
  vconOut(k:k+sL1-1) = vconOut(k:k+sL1-1) + vInput2(k)*vInput1;
end
```

For (c), note that only finitely many $k$ land inside $-20 \leq n \leq 20$.
Indexed assignment places all of them at once:

```matlab
vn = (-20:20).';
vK = (0:floor(20/sN)).';        % the k with k*sN <= 20
vhEch = zeros(size(vn));
vhEch(ismember(vn, vK*sN)) = sAlpha.^vK;
```

For (d), audio comes back as columns, one per channel — which is the
orientation you want anyway:

```matlab
[vx, dFs] = audioread('files/aclarinet.mp3');
vx = vx(:, 1);
sSamples1s = round(dFs);
sSamples100ms = round(0.100*dFs);
sound(vx, dFs)                  % then try other rates
```

For (e), normalise before playing — convolution increases the amplitude and
`sound` clips at $\pm 1$:

```matlab
vSeg = vx(1:round(2*dFs));
vy = conv(vSeg, vhEch);
vy = 0.9 * vy / max(abs(vy));
sound(vy, dFs)
```

On the speed-up question: count the multiplications `conv` needs for your
$2\,\text{s}$ segment and an $h_{ech}$ whose taps are $200\,\text{ms}$ apart,
and compare that to what Example 6 will give you.

---

## Example 4: Sounds

Investigate in the MATLAB functions `linspace`, `sum`, `sin` using MATLAB help.

The creation of signals or sounds is sometimes a great approach to test
computed systems — or just to have fun. In order to generate *oscillating*
sounds we need to consider the following:

- The sampling frequency of the signal; let us consider $f_s = 16384\,\text{Hz}$.
- A proper duration vector $t$ in order to create the time instances for each
  sample. Its length is the duration of the tone multiplied by the number of
  samples per second.
- In order to create an oscillating signal we need an oscillator $\omega$ as well.

**(a)** Create the following sounds at $440\,\text{Hz}$ for a sampling
frequency $f_s = 16384\,\text{Hz}$ with a duration of $T = 0.5\,\text{s}$:

```math
\text{Sine wave:}\quad y(t) = \sin(\omega t)
```

```math
\text{Square wave:}\quad y(t) = \begin{cases} 0.6, & \text{if } \sin(\omega t) > 0 \\ 0, & \text{if } \sin(\omega t) < 0 \end{cases}
```

```math
\text{3 sine waves:}\quad y(t) = 0.6\sin(\omega t) + 0.3\sin(2\omega t) + 0.1\sin(4\omega t)
```

`plot` each sound and listen to it, if you want to, using `sound`. How could a
triangular wave be implemented?

> **HINT:** Use the Fourier applet to see which cosines and sines, and which
> of their harmonics, are used to create the signal.

**(b)** Take [`templates/FlowSynth.m`](templates/FlowSynth.m) and spend some
time to see what happens in it. Place your generated sounds at the positions
marked with `TODO` so that they can be used in the synthesizer GUI. Is it
possible to add the triangular wave as well? What needs to be modified for
practical use?

**(c)** Play along, if you want to, and have fun.

### Thinking aid

The time vector and the oscillator, with $\omega = 2\pi f$, one statement per
line:

```matlab
dFs = 16384;
sF0 = 440;
sDur = 0.5;
vt = (0:1/dFs:sDur-1/dFs).';    % sDur*dFs samples, last instant excluded
sOmega = 2*pi*sF0;
```

The square wave is the Example 1 idiom again — a comparison, scaled:

```matlab
vySquare = 0.6*(sin(sOmega*vt) > 0);
```

The three-sine sound written out, and the same thing as a matrix product you
can extend by editing a single amplitude vector:

```matlab
vy3 = 0.6*sin(sOmega*vt) + 0.3*sin(2*sOmega*vt) + 0.1*sin(4*sOmega*vt);

vAmp = [0.6; 0.3; 0; 0.1];      % harmonics 1..4
mHarm = sin(vt * (sOmega*(1:numel(vAmp))));
vy3 = mHarm * vAmp;
```

Plot a few periods rather than all $8192$ samples, or the figure is a solid
block:

```matlab
plot(vt(1:200), vy3)
grid on
xlabel('t / s')
```

For the triangular wave, the applet answers two separate questions: *which*
harmonics appear, and *how fast* their amplitudes decay. Both differ from the
square wave.

---

## Example 5: Pre-Processing filter

Investigate in the MATLAB functions `filter`, `median`, `conv` using MATLAB
help.

Smoothing suppresses what is unimportant in a measurement (i.e. noise), so
that the trend becomes visible. The three classic smoothers are:

```math
\text{Moving Average Filter:}\quad y[n] = \frac{1}{L}\sum_{k=0}^{L-1}x[n-k]
```

```math
\text{Median Filter:}\quad y[n] = \begin{cases} \tilde{x}_{\frac{L+1}{2}} & \text{if } L \text{ is odd} \\[4pt] \frac{1}{2}\left(\tilde{x}_{\frac{L}{2}} + \tilde{x}_{\frac{L}{2}+1}\right) & \text{if } L \text{ is even} \end{cases}
```

where $\tilde{x}$ is the sorted window $\left(x[n-L+1],\ldots,x[n]\right)$.

```math
\text{Weighted Moving Average Filter:}\quad y[n] = \sum_{k=-K}^{K}w_k\,x[n-k] \quad\text{with}\quad w_k = \tfrac{1}{8},\tfrac{1}{4},\tfrac{1}{4},\tfrac{1}{4},\tfrac{1}{8}
```

```matlab
% MATLAB built-in test data
load bostemp
days = (1:31*24)/24;
plot(days, tempC), axis tight
xlabel('Time elapsed from Jan 1, 2011 (days)'), ylabel('Temp (\circC)')
title('Logan Airport Dry Bulb Temperature (source: NOAA)')
```

**(a)** The moving average is the simplest low pass FIR filter: it averages
$L$ input samples into one output sample. Create a function
`myMovingAverage(signal, sampleLength)` to smooth the measurement results, and
compare it with the following:

```matlab
% Moving average filter
hoursPerDay = 24;
coeff24hMA  = ones(1, hoursPerDay)/hoursPerDay;
avg24hTempC = filter(coeff24hMA, 1, tempC);
plot(days,[tempC avg24hTempC])
```

**(b)** The median filter slides a window over the signal and takes the median
of its values. It is useful against random noise with large outliers, which a
moving average would smear out instead of removing. Create a function
`myMedianFilt(signal, sampleLength)` to smooth the measurement results.

**(c)** In a weighted moving average the samples enter and leave the window
gradually instead of at full weight, which yields a smoother trend. Create a
function `myWeightedMA(signal, sampleLength, weights)` to smooth the
measurement results. The weights have to sum to one and be symmetric,
$w_{-k} = w_k$ — choose your own. Compare with the following:

```matlab
% Weighted moving average filter
h = [1/2 1/2];
binomialCoeff = conv(h,h);
for n = 1:4
    binomialCoeff = conv(binomialCoeff,h);
end
figure
fDelay     = (length(binomialCoeff)-1)/2;
binomialMA = filter(binomialCoeff, 1, tempC);
plot(days,tempC,days-fDelay/24,binomialMA)
```

**(d)** A filter is linear if superposition holds,

```math
\mathcal{H}\lbrace \alpha x_1[n] + \beta x_2[n]\rbrace = \alpha\,\mathcal{H}\lbrace x_1[n]\rbrace + \beta\,\mathcal{H}\lbrace x_2[n]\rbrace
```

Test your three functions with random signals $x_1[n]$, $x_2[n]$ and random
scalars $\alpha$, $\beta$, and report the largest deviation for each one. One
of the three is not linear — find a short pair of input signals that proves it
by hand. Does homogeneity,
$\mathcal{H}\lbrace \alpha x[n]\rbrace = \alpha\,\mathcal{H}\lbrace x[n]\rbrace$, still hold for
that filter?

**(e)** Compare your three filter results. Which filter could fit to which
application, and which of the three can be described by an impulse response
$h[n]$ at all?

### Thinking aid

`tempC` is a column vector, which is the default orientation anyway — keep
your functions consistent about it, or `plot` will complain about dimensions.

The moving average is a convolution with a rectangular kernel. `conv` with
`'same'` keeps the output length and centres the window, while the `filter`
reference above is causal — that difference is exactly what part (a) asks you
to look at:

```matlab
vy = conv(signal, ones(sampleLength, 1)/sampleLength, 'same');
```

For the median, a loop is legitimate: `median` has no sliding-window mode. The
window has to be clipped at both ends of the signal:

```matlab
sHalf = floor(sampleLength/2);
vy = zeros(numel(signal), 1);
for n = 1:numel(signal)
  vIdx = max(1, n-sHalf) : min(numel(signal), n+sHalf);
  vy(n) = median(signal(vIdx));
end
```

For (c), `fDelay` in the reference code is the group delay of a causal filter
of that length, $(L-1)/2$ samples; the plot shifts the time axis by it. If your
own implementation centres the window instead, you do not shift anything —
make sure you know which of the two you built.

For (d), superposition and homogeneity can be tested in one line, and $\alpha$,
$\beta$ random as the text asks:

```matlab
fFilt = @(v) myMedianFilt(v, 5);     % one candidate at a time
sAlpha = randn;
sBeta = randn;
vx1 = randn(200, 1);
vx2 = randn(200, 1);

sDev = max(abs( fFilt(sAlpha*vx1 + sBeta*vx2) ...
                - (sAlpha*fFilt(vx1) + sBeta*fFilt(vx2)) ));
fprintf('largest deviation: %.3e\n', sDev);
```

Random signals will expose the nonlinear filter, but they will not *explain*
it. For the short hand-made pair, think about what each operator does to the
**ordering** of the values inside one window, and what adding two signals does
to that ordering. Test homogeneity separately — `fFilt(sAlpha*vx)` against
`sAlpha*fFilt(vx)` — because the two properties can fail independently.

For (e), the question of which filter has an $h[n]$ at all is answered by your
own measurements in (d).

---

## Example 6: Discrete-Time Fourier Transform — Implementation

**(a)** Implement the discrete-time Fourier transform
`[vX] = computeDTFT(vn,vx,vw)` without using a loop. Consider the general form
of the DTFT:

```math
X(\omega) = \sum_{n=-\infty}^{\infty}x[n]\,e^{-j\omega n}
```

**(b)** Compute the DTFT for the given input signal $x[n] = [1,5,-1,6,3]$
using your function `computeDTFT`. Plot your result. Does the result agree
with your expectations? Why or why not?

**(c)** Compare your function with the MATLAB command `fft` for the signal
$x[n]$. Do the results agree? What are the restrictions on $n$ and
$\omega_k$? How can you modify the signals or the results so that both
calculations agree? You can use the command `norm(vX1-vX2,2)` to calculate the
Euclidean norm between the two results.

### Thinking aid

The sum runs over $n$ for every $\omega$, so all the products $\omega_k n$ form
a matrix — and an outer product builds it without a loop:

```math
\mathbf{E} = e^{-j\,\boldsymbol{\omega}\mathbf{n}^{T}}
\qquad\text{so that}\qquad
\mathbf{X} = \mathbf{E}\,\mathbf{x}
```

In MATLAB, with $K$ frequency points and $N$ samples:

```matlab
mE = exp(-1j * vw(:) * vn(:).');     % K x N, the exponential kernel
vX = mE * vx(:);                     % K x 1
```

`vw(:)` is a column, `vn(:).'` a row — that is what makes the product a matrix
rather than a scalar. The `(:)` forms also make the function work no matter how
the caller orients its vectors.

For (b), magnitude and phase separately; $X(\omega)$ is complex:

```matlab
vw = linspace(-pi, pi, 1000).';
vX = asp.computeDTFT((0:4).', vx, vw);

subplot(2, 1, 1)
plot(vw, abs(vX))
ylabel('|X(\omega)|')
grid on

subplot(2, 1, 2)
plot(vw, angle(vX))
ylabel('\angle X(\omega)')
xlabel('\omega')
grid on
```

For (c), the comparison only means something if both calculations are asked for
the same thing. Two questions get you there: at which $\omega_k$ does `fft`
evaluate the transform for a length-$N$ signal, and which $n$ does it assume
the samples sit at? Build `vw` accordingly, then:

```matlab
sErr = norm(vX1 - vX2, 2);
```

If the magnitudes match but the phases do not, the assumption about $n$ is the
one to revisit.

---

## Example 7: Discrete-Time Fourier Transform — A Tuner

Investigate in the MATLAB functions `audiowrite`, `audioread`, `sound`,
`linspace`, `max`, `audiorecorder` using MATLAB help.

Musical distance is measured in cents: one semitone is $100$ cents, one octave
$1200$. The deviation of a frequency $f$ from a reference $f_\mathrm{ref}$ is

```math
\Delta = 1200\,\log_2\left(\frac{f}{f_\mathrm{ref}}\right)\ \text{cents}
```

A tuner has to be accurate to a few cents — at $A_4 = 440\,\text{Hz}$ that is
$0.25\,\text{Hz}$.

### What this example is about

You are building a tuner: a tone goes in, and out comes *how far it is off, in
cents*, and *which note* it was. That splits into three problems which the
parts below attack one at a time.

**Finding the frequency.** A tone shows up as a peak in $\lvert X(\omega)\rvert$,
so $f_0$ is the position of that maximum. The catch is accuracy: $0.25\,\text{Hz}$
out of $440\,\text{Hz}$ is a relative precision of $6\cdot 10^{-4}$.

**Two different resolutions.** They are easy to confuse and parts (b), (c) and
(g) all turn on the difference. The *grid spacing* is how densely you evaluate
$X(\omega)$ — you choose it freely through `vw`, and this is precisely what
`fft` does not let you do. The *spectral resolution* $f_s/N$ is how narrow a
peak can possibly be, given that you only observed the signal for $N$ samples.
Making the grid finer sharpens your reading of a peak; it does not make the
peak itself narrower.

**From frequency to music.** Pitch perception is logarithmic, which is why the
distance $\Delta$ is a log of a *ratio* rather than a difference in Hz. Equal
temperament makes the notes a geometric grid anchored at the concert pitch
$f_\mathrm{ref}$, so the nearest note and the deviation from it follow from two
formulas — no lookup table of frequencies.

Parts (a) to (d) build the tuner on a signal whose answer you already know.
Parts (e) and (f) are where real tones break the naive version: a spectrum has
several peaks, a note decays, and an estimate can land an octave away. Part (g)
asks what your approach costs before (h) puts it on a live input.

| Symbol | Meaning | In the code |
|---|---|---|
| $f_0$ | estimated fundamental frequency of the tone | `dF0` |
| $f_\mathrm{ref}$ | concert pitch, the anchor of the note grid, $A_4$ | `dFref` |
| $m$ | semitone distance from $f_\mathrm{ref}$ to the nearest note | `sM` |
| $f_m$ | frequency of that nearest note | `dFm` |
| $\Delta$ | deviation in cents, $100$ per semitone, $1200$ per octave | `dCents` |
| $N$ | number of samples analysed | `numel(vx)` |
| $K$ | number of frequency points evaluated | `numel(vw)` |

**(a)** Generate a sine of $440\,\text{Hz}$ with $f_s = 44.1\,\text{kHz}$,
$1\,\text{s}$ long and with an amplitude of $0.8$. Save it as `a440.wav` using
`audiowrite`, listen to it with `sound` and read it back in with `audioread`.
Why is the signal from the file not identical to the one in your workspace?

**(b)** Analyse the file with your function `computeDTFT`, using
`vw = linspace(0,pi,2000)`. Plot $\lvert X(\omega)\rvert$ over
$f = \omega f_s/(2\pi)$ and give the deviation of the maximum from
$440\,\text{Hz}$ in cents. Compare the spacing of your $\omega$ grid with the
resolution $f_s/N$ — which of the two limits your result?

**(c)** Evaluate the DTFT a second time, now only within $\pm 20\,\text{Hz}$
around that maximum, again with $2000$ points. What is the deviation in cents
now, and what do you get with $\pm 1\,\text{Hz}$? Why can `fft` not do this, no
matter how much you zero-pad? Put the procedure into a function
`[dF0,dCents] = aspTuner(vx,dFs,dFref)`.

**(d)** Extend `aspTuner` so that it also recognises *which* note was played —
you do not have to tell it. Instead of storing a table of all notes, use that
equal temperament is geometric: the nearest note lies

```math
m = \mathrm{round}\left(12\log_2\left(\frac{f}{f_\mathrm{ref}}\right)\right)
```

semitones from the reference, its frequency is
$f_m = f_\mathrm{ref}\,2^{m/12}$, and the deviation from it is again measured
in cents. Note that $f_\mathrm{ref}$ is the concert pitch
($A_4 = 440\,\text{Hz}$), which anchors the whole grid — it is not the note
you are playing. Return `[dF0,dCents,sNote]` and check that `dCents` always
stays within $\pm 50$. Can your tuner decide by itself whether an orchestra
tunes to $440$ or to $443\,\text{Hz}$?

> **HINT:** The twelve note names repeat every octave, so the name follows
> from $m$ modulo $12$ and the octave number from the integer division.

**(e)** What does your tuner display for a tone that is $51$ cents sharp, and
is that answer wrong? What does it display if your frequency estimate is off by
exactly one octave — and why is that case far more dangerous than the first
one?

**(f)** Run your `aspTuner` on the instrument recordings in
[`files/recordings/`](files/recordings/). The spectrum now has several peaks
and the tone decays — which peak, and which part of the recording, do you use?
State for each recording how far the instrument is out of tune, in cents. One
of them fools a tuner that simply takes the largest peak. Which one, and by how
much?

**(g)** Before you go live, measure what your two options cost. Time your
`computeDTFT` against `fft` using `tic`/`toc` or `timeit`, once for a full scan
over $0\ldots\pi$ and once for the narrow zoom of task (c). Count the
operations as well: the direct DTFT needs $N\cdot K$ terms for $K$ frequency
points, the FFT about $N\log_2 N$. For which $K$ is which one faster, how much
memory does the matrix $e^{-j\omega n}$ occupy for $N = 44100$ and $K = 2000$,
and could you reach the resolution of task (c) with `fft` alone? Decide from
your own measurements which of the two you use in the next task.

**(h) Bonus — live.** Record blocks with `audiorecorder` and `recordblocking`
inside a loop, run `aspTuner` on every block and print note and cents
continuously. Play a tuning tone from your phone, or bring your instrument.
Find a suitable block length yourself: try several and justify your choice —
what fails if the block is too short, and what if it is too long? What does
your tuner report in the pauses when nobody plays, and how do you stop the
display from jumping around?

**(i)** *Hey Doc, I took the Fourier transform of my cat and now it won't come
back to the time domain.* Analyse an animal sound the same way — record your
own, or take one from [`files/recordings/`](files/recordings/). Does it have a
pitch at all? Compare two short windows from different points in time and
explain why a single DTFT over the whole file tells you so little.

### Thinking aid

**(a)** *Why this part exists:* a $440\,\text{Hz}$ sine is a signal whose
answer you know, so everything that follows can be checked against it. The
question about the file is about what happens to samples on the way to disk.

```matlab
dFs = 44100;
vt = (0:1/dFs:1-1/dFs).';
vx = 0.8*sin(2*pi*440*vt);

audiowrite('a440.wav', vx, dFs);
[vxFile, sFsFile] = audioread('a440.wav');
max(abs(vx - vxFile))                % small, but not zero
```

`doc audiowrite` lists the parameter that explains the size of that number, and
`whos vx vxFile` shows the other half of the story.

**(b)** *Why this part exists:* a first, coarse measurement — and the first
encounter with the two resolutions. The frequency axis is a rescaled $\omega$
axis; the peak index comes from the second output of `max`:

```matlab
vn = (0:numel(vx)-1).';
vw = linspace(0, pi, 2000).';
vX = asp.computeDTFT(vn, vx, vw);
vf = vw*dFs/(2*pi);

plot(vf, abs(vX))
xlim([0 1000])
grid on
xlabel('f / Hz')

[~, sPk] = max(abs(vX));
dF0 = vf(sPk);
dCents = 1200*log2(dF0/440);
```

The two quantities the task asks you to compare, side by side:

```matlab
sGridHz = vf(2) - vf(1);             % spacing of your own omega grid
sResHz = dFs/numel(vx);              % resolution from the signal length
```

With $2000$ points spread over $0\ldots\pi$, the grid is the coarser of the
two by a wide margin — which is why (c) helps at all.

**(c)** *Why this part exists:* this is the payoff for having written
`computeDTFT` yourself. Spending all $2000$ points on a $40\,\text{Hz}$ window
instead of on $22\,\text{kHz}$ costs nothing and buys three orders of magnitude
in grid spacing. The zoom is nothing but a different `vw`:

```matlab
vwZoom = 2*pi*linspace(dF0-20, dF0+20, 2000).'/dFs;
vXZoom = asp.computeDTFT(vn, vx, vwZoom);
```

Keep the two effects apart when you answer *why `fft` cannot do this*: zero-
padding changes the spacing of the grid, not the width of a peak. And `fft`
always hands you the whole range $0\ldots 2\pi$, never a window inside it.

**(d)** *Why this part exists:* turning a number in Hz into a musical
statement. Both formulas are in the task text; in code they read:

```matlab
sM = round(12*log2(dF0/dFref));
sFm = dFref * 2^(sM/12);
dCents = 1200*log2(dF0/sFm);         % now relative to the NEAREST note
assert(abs(dCents) <= 50);
```

Note the shift of reference between (b) and (d): there the cents were measured
against $440\,\text{Hz}$, here against $f_m$. That is what bounds the result to
$\pm 50$ — half a semitone in either direction, because `round` always picks
the closer note.

For the name, `mod(sM, 12)` indexes a cell array of the twelve names — but
which name belongs to index $0$ follows from $f_\mathrm{ref}$, and the octave
number from the integer division (`floor`, `idivide`) must be consistent with
that choice. Verify with frequencies whose names you already know, e.g.
$220$, $440$ and $880\,\text{Hz}$, and one note that crosses an octave
boundary.

For the $440$-versus-$443$ question, ask what your function would report for
one single tone under each assumption, and what the musician would have to tell
it.

**(e)** *Why this part exists:* both displays are produced by correct code, and
that is the point. Work out what `round` does to $m$ in each case, and then ask
which of the two errors a musician would notice while using the tuner.

**(f)** *Why this part exists:* a real instrument does not produce one sine.
Its spectrum carries the fundamental plus harmonics at $2f_0$, $3f_0$, …, and
for some instruments a harmonic is the *tallest* peak — a plain `max` then
reports a note one octave or a fifth above the right one. Restricting the
search to a plausible range for $f_0$ costs one line:

```matlab
vbBand = (vf > 50) & (vf < 1200);
[~, sPk] = max(abs(vX) .* vbBand);
```

Which part of the recording to analyse is the other half: a decaying tone has
its cleanest spectrum neither in the attack nor at the very end.

**(g)** *Why this part exists:* before (h) runs your code dozens of times per
second, you decide which transform to use on evidence rather than taste.
`timeit` is the more reliable of the two measurements, and the memory question
is pure arithmetic once you know that one complex double occupies $16$ bytes:

```matlab
sTdtft = timeit(@() asp.computeDTFT(vn, vx, vw));
sTfft = timeit(@() fft(vx));
sMemGB = numel(vx)*numel(vw)*16/2^30;
```

If that matrix does not fit in memory, the answer is not "use `fft`" but
"analyse fewer samples, or build the kernel in blocks" — both are legitimate,
and your timings say which.

**(h)** *Why this part exists:* everything so far ran on one fixed signal.
Live, the input never stops and is sometimes silence. The loop structure, with
the silence case the task asks about:

```matlab
oRec = audiorecorder(dFs, 16, 1);
for k = 1:40
  recordblocking(oRec, sBlockSec);
  vBlk = getaudiodata(oRec);
  if max(abs(vBlk)) < 0.01           % threshold of your choosing
    continue
  end
  [dF0, dCents, sNote] = asp.aspTuner(vBlk, dFs, 440);
  fprintf('%-3s %+6.1f cents\n', sNote, dCents);
end
```

Block length trades two things against each other: how many periods of the
lowest note you want to see, and how much the pitch is allowed to change within
one block. Note that the block length *is* $N$, so it sets $f_s/N$ — part (b)
already told you what that costs.

**(i)** *Why this part exists:* a counter-example. Pitch only exists if the
spectrum has a clear harmonic structure that stays put long enough to be
measured; much of the sound around you fails one condition or both, and a
single DTFT over a whole file averages that away. A short window, tapered to
keep the edges from dominating the spectrum:

```matlab
sWin = round(0.030*dFs);             % 30 ms
vSeg = vx(1:sWin) .* hann(sWin);
```

Run the same analysis on two such windows from different times, and compare the
two magnitude spectra against the one you get from the whole file.

![FourierCat](https://imgs.xkcd.com/comics/fourier.jpg)