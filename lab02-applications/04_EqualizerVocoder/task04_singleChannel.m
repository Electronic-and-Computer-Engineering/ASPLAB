% Given visualisation of one channel.
clearvars;
[vVoice,dFs] = audioread('files/voice.wav');
vt = (0:numel(vVoice)-1).' / dFs;
vCarrier = 2*mod(100*vt,1)-1;
[vy,vV,vEnv,vC] = asp.vocoderChannel(vVoice,vCarrier,dFs,800);
figure('Name','Single channel: 800 Hz');
subplot(4,1,1); plot(vt,vV); ylabel('Voice band'); grid on;
subplot(4,1,2); plot(vt,vEnv); ylabel('Envelope'); grid on;
subplot(4,1,3); plot(vt,vC); ylabel('Carrier band'); grid on;
subplot(4,1,4); plot(vt,vy); ylabel('Channel'); xlabel('Time / s'); grid on;
