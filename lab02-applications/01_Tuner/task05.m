% PROVIDED EXPERIMENT: compare four tuner settings.
clear; clc;
dFs = 44100; dF0 = 82.41; dA = 1; dFref = 440;
vRange = [60 1000];
mCases = [0.1 4410;0.5 22050;1 44100;0.1 65536];
figure; hold on; grid on;
for iCase = 1:size(mCases,1)
    dDur = mCases(iCase,1); iNfft = mCases(iCase,2);
    [vx,~] = asp.generateTone(dF0,dA,dDur,dFs);
    [dEst,sNote,dCents,iMidi] = asp.tuner(vx,dFs,iNfft,vRange,dFref);
    fprintf('%.1f s, L=%d, df=%.3f Hz: %.3f Hz, %s (%d), %+.2f cents\n', ...
        dDur,iNfft,dFs/iNfft,dEst,sNote,iMidi,dCents);
    if iCase==1 || iCase==4
        [vX,vf] = asp.magSpectrum(vx,dFs,iNfft);
        if iCase==1
            stem(vf,vX,'DisplayName','0.1 s, no padding');
        else
            plot(vf,vX,'DisplayName','0.1 s, zero-padded');
        end
    end
end
xlabel('Frequency (Hz)'); ylabel('Magnitude');
xlim([60 110]); legend('show');
