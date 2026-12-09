% GIVEN experiment: remove the moving whistle, rectangular frames.
clearvars; bPlay = false;
prepareSignal;
iN = 1024; iHop = iN; vw = ones(iN,1);
dFlo = 3500; dFhi = 6500; iK = 3;
[mX,vf,vt] = asp.stft(vd,dFs,iN,iHop,vw);
mClean = asp.removeWhistle(mX,vf,dFlo,dFhi,iK);
vy = asp.istft(mClean,iHop,vw,numel(vd));
fprintf('SNR before %.2f dB; after %.2f dB\n',snr(vd),snr(vy));
figure('Name','Rectangular-window removal');
subplot(3,1,1); showSpectrum(mX,vf,vt,vw,numel(vd)/dFs); title('Contaminated');
subplot(3,1,2); showSpectrum(mClean,vf,vt,vw,numel(vd)/dFs); title('Processed');
subplot(3,1,3); plot(vTime,vy-vx); xlim([2.965 3.035]); grid on;
xlabel('Time / s'); ylabel('Residual');
if bPlay
    playblocking(audioplayer(vd/max(1,max(abs(vd))),dFs));
    playblocking(audioplayer(vy/max(1,max(abs(vy))),dFs));
end
function showSpectrum(mX,vf,vt,vw,dDur)
    iPos = 1:(size(mX,1)/2+1);
    imagesc(vt,vf(iPos)/1000,20*log10(max(abs(mX(iPos,:))/sum(vw),1e-12)));
    axis xy; xlim([0 dDur]); ylim([0 8]); caxis([-85 -20]); colorbar;
    xlabel('Time / s'); ylabel('Frequency / kHz');
end
