% GIVEN experiment: test your variable-length equalizer.
clearvars; bPlay = false;
[vx,dFs] = audioread('../files/aclarinet.mp3');
vx = vx(:,1); mBand = [200 100;1000 300;4000 1500]; vG = [6 -6 6];
vf = unique([logspace(2,4,1200).';mBand(:,1)]);
[vy,vH] = asp.equalizer(vx,dFs,mBand,vG,vf);
figure('Name','Total equalizer response'); semilogx(vf,20*log10(max(abs(vH),1e-12)));
grid on; xlabel('Frequency / Hz'); ylabel('Gain / dB');
[~,vIdx] = ismember(mBand(:,1),vf);
disp('Centre frequency (Hz), total gain (dB):');
disp([mBand(:,1),20*log10(abs(vH(vIdx)))]);
if bPlay
    dPeak = max([1;abs(vx);abs(vy)]);
    playblocking(audioplayer(vx/dPeak,dFs)); playblocking(audioplayer(vy/dPeak,dFs));
end
