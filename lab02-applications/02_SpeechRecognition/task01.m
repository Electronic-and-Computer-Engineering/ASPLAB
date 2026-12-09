% GIVEN experiment: compare two reference recordings.
clearvars;
sDir = 'files/words/s01'; bPlay = false; iNfft = 16384;
cWords = {'yes','no'};
hTime = figure('Name','Original and trimmed speech');
figure('Name','Power spectra'); hSpec = gca; hold(hSpec,'on');
for i = 1:numel(cWords)
    [vx,dFs] = audioread(fullfile(sDir,[cWords{i} '_ref.wav']));
    vw = asp.trimWord(vx,dFs);
    figure(hTime);
    subplot(2,2,2*i-1); plot((0:numel(vx)-1)/dFs,vx); grid on;
    title([cWords{i} ': original']); xlabel('Time / s'); ylabel('Amplitude');
    subplot(2,2,2*i); plot((0:numel(vw)-1)/dFs,vw); grid on;
    title([cWords{i} ': trimmed']); xlabel('Time / s'); ylabel('Amplitude');
    vP = abs(fft(vw,iNfft)).^2;
    vP = vP(1:iNfft/2+1); vf = (0:iNfft/2)'*dFs/iNfft;
    plot(hSpec,vf,10*log10(max(vP,1e-12)),'DisplayName',cWords{i});
    if bPlay, playblocking(audioplayer(vw,dFs)); end
end
xlabel(hSpec,'Frequency / Hz'); ylabel(hSpec,'Squared FFT magnitude / dB');
grid(hSpec,'on'); legend(hSpec,'show');
