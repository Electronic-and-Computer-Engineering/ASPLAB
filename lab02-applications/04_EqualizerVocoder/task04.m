% GIVEN experiment: test the full vocoder and compare spectrograms.
clearvars; bPlay = false;
[vVoice,dFs] = audioread('files/voice.wav'); vVoice = vVoice(:,1);
vt = (0:numel(vVoice)-1)'/dFs; dCarrier = 100;
vCarrier = 2*mod(dCarrier*vt,1)-1; vFc = 200*2.^((0:10)/2);
vy = asp.vocoder(vVoice,vCarrier,dFs,vFc);
fprintf('Output: %d samples, peak magnitude %.4f\n',numel(vy),max(abs(vy)));
mSignals = [vVoice vCarrier vy]; cTitle = {'Voice','Carrier','Vocoder output'};
cSpec = cell(1,3); dMax = -Inf;
for i = 1:3
    [mS,vf,vts] = spectrogram(mSignals(:,i),512,384,512,dFs);
    cSpec{i} = 20*log10(max(abs(mS),1e-12));
    dMax = max(dMax,max(cSpec{i}(:)));
end
figure('Name','Vocoder spectrograms');
for i = 1:3
    subplot(3,1,i); imagesc(vts,vf/1000,cSpec{i}); axis xy;
    caxis([dMax-75 dMax]); colorbar; title(cTitle{i});
    xlabel('Time / s'); ylabel('Frequency / kHz');
end
if bPlay
    for i = 1:3, playblocking(audioplayer(mSignals(:,i),dFs)); end
end
