% GIVEN experiment: inspect a small STFT and compare frame lengths.
clearvars;
vSmall = (1:6).';
[mSmall,vfSmall,vtSmall] = asp.stft(vSmall,8,4,2,ones(4,1));
disp('Small STFT size:'); disp(size(mSmall));
disp('Small STFT, second column:'); disp(mSmall(:,2));
prepareSignal;
figure('Name','Effect of frame length'); vN = [256 1024 4096];
for i = 1:numel(vN)
    iN = vN(i); vw = ones(iN,1);
    [mX,vf,vt] = asp.stft(vd,dFs,iN,iN,vw);
    subplot(3,1,i); showSpectrum(mX,vf,vt,vw,numel(vd)/dFs);
    title(sprintf('N = H = %d, %d frames',iN,size(mX,2)));
    fprintf('N=%d: %d frames, df=%.2f Hz, dt=%.2f ms\n', ...
        iN,size(mX,2),vf(2),1000*(vt(2)-vt(1)));
end
function showSpectrum(mX,vf,vt,vw,dDur)
    iPos = 1:(size(mX,1)/2+1);
    imagesc(vt,vf(iPos)/1000,20*log10(max(abs(mX(iPos,:))/sum(vw),1e-12)));
    axis xy; xlim([0 dDur]); ylim([0 8]); caxis([-85 -20]); colorbar;
    xlabel('Time / s'); ylabel('Frequency / kHz');
end
