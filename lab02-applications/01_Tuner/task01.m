% PROVIDED EXPERIMENT: generateTone and the time-domain waveform.
clear; clc;
dFs = 44100; dF0 = 440; dA = 1; dDur = 1;
[vx,vt] = asp.generateTone(dF0,dA,dDur,dFs);
iLast = min(numel(vt),floor(5*dFs/dF0)+1);
fprintf('Samples: %d\n',numel(vx));
figure; plot(vt(1:iLast)*1000,vx(1:iLast)); grid on;
xlabel('Time (ms)'); ylabel('Amplitude');
title(sprintf('Tone at %.0f Hz',dF0));
% Set speaker volume low before playback. Change dF0 to 880 and rerun.
soundsc(vx,dFs);
