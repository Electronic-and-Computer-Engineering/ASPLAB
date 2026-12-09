% GIVEN experiment: compare rectangular and periodic Hann analysis.
clearvars; bPlay = false;
prepareSignal;
iN = 1024; iHop = iN/2; dFlo = 3500; dFhi = 6500; iK = 3;
vw = 0.5-0.5*cos(2*pi*(0:iN-1)'/iN);
vA = [vw;zeros(iHop,1)]; vB = [zeros(iHop,1);vw];
figure('Name','Window overlap'); plot(0:numel(vA)-1,[vA vB vA+vB]); grid on;
legend('Window 1','Window 2','Sum'); xlabel('Sample index'); ylabel('Weight');
[mH,vfH,vtH] = asp.stft(vd,dFs,iN,iHop,vw);
vRound = asp.istft(mH,iHop,vw,numel(vd));
fprintf('Hann: %d frames, maximum round-trip error %.3g\n', ...
    size(mH,2),max(abs(vRound-vd)));
mHC = asp.removeWhistle(mH,vfH,dFlo,dFhi,iK);
vH = asp.istft(mHC,iHop,vw,numel(vd));
vRect = ones(iN,1);
[mR,vfR,vtR] = asp.stft(vd,dFs,iN,iN,vRect);
mRC = asp.removeWhistle(mR,vfR,dFlo,dFhi,iK);
vR = asp.istft(mRC,iN,vRect,numel(vd));
fprintf('SNR: rectangular %.2f dB; Hann %.2f dB\n',snr(vR),snr(vH));
figure('Name','Comparison');
subplot(3,1,1); showSpectrum(mRC,vfR,vtR,vRect,numel(vd)/dFs); title('Rectangular');
subplot(3,1,2); showSpectrum(mHC,vfH,vtH,vw,numel(vd)/dFs); title('Hann, 50% overlap');
subplot(3,1,3); plot(vTime,[vR-vx vH-vx]); xlim([2.965 3.035]); grid on;
xlabel('Time / s'); ylabel('Residual'); legend('Rectangular','Hann');
if bPlay
    playblocking(audioplayer(vR/max(1,max(abs(vR))),dFs));
    playblocking(audioplayer(vH/max(1,max(abs(vH))),dFs));
end
function showSpectrum(mX,vf,vt,vw,dDur)
    iPos = 1:(size(mX,1)/2+1);
    imagesc(vt,vf(iPos)/1000,20*log10(max(abs(mX(iPos,:))/sum(vw),1e-12)));
    axis xy; xlim([0 dDur]); ylim([0 8]); caxis([-85 -20]); colorbar;
    xlabel('Time / s'); ylabel('Frequency / kHz');
end
