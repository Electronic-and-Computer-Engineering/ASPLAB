% GIVEN experiment: inspect one vocoder channel in isolation.
clearvars; bSynthetic = true;
if bSynthetic
    dFs = 16000; vt = (0:dFs-1)'/dFs;
    vVoice = (0.5+0.4*sin(2*pi*3*vt)).*cos(2*pi*800*vt);
    vCarrier = cos(2*pi*800*vt);
else
    [vVoice,dFs] = audioread('files/voice.wav'); vVoice = vVoice(:,1);
    vt = (0:numel(vVoice)-1)'/dFs; vCarrier = 2*mod(100*vt,1)-1;
end
[vy,vV,vEnv,vC] = asp.vocoderChannel(vVoice,vCarrier,dFs,800);
figure('Name','One channel: 800 Hz');
subplot(4,1,1); plot(vt,vV); ylabel('Voice band'); grid on;
subplot(4,1,2); plot(vt,vEnv); ylabel('Envelope'); grid on;
subplot(4,1,3); plot(vt,vC); ylabel('Carrier band'); grid on;
subplot(4,1,4); plot(vt,vy); ylabel('Output'); xlabel('Time / s'); grid on;
fprintf('Minimum envelope: %.3g\n',min(vEnv));
fprintf('Peak output with zero voice: %.3g\n', ...
    max(abs(asp.vocoderChannel(zeros(size(vVoice)),vCarrier,dFs,800))));
fprintf('Peak output with zero carrier: %.3g\n', ...
    max(abs(asp.vocoderChannel(vVoice,zeros(size(vCarrier)),dFs,800))));
