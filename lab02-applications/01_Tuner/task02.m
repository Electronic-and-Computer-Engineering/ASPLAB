% PROVIDED EXPERIMENT: spectrum of the tone from Task 1.
clear; clc;
dFs = 44100; dF0 = 440; dA = 1; dDur = 1;
[vx,~] = asp.generateTone(dF0,dA,dDur,dFs);
[vX,vf] = asp.magSpectrum(vx,dFs,numel(vx));
fprintf('Number of bins: %d\n',numel(vf));
figure; plot(vf,vX); grid on; xlim([0 1000]);
xlabel('Frequency (Hz)'); ylabel('Magnitude');
title('One-sided magnitude spectrum');
