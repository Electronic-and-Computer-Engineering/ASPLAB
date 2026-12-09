% GIVEN experiment: compare a band-pass and a cascade of two sections.
clearvars;
dFs = 16000; dFc = 1000; dB = 300; vCheck = [500 1000 2000];
[vb,va] = asp.bandFilter(dFc,dB,dFs);
vf = logspace(2,log10(dFs/2),1200).'; vH = freqz(vb,va,vf,dFs);
vG = 20*log10(max(abs(vH),1e-12));
figure('Name','Band-pass response'); semilogx(vf,[vG(:) 2*vG(:)]); grid on;
xlabel('Frequency / Hz'); ylabel('Gain / dB'); legend('One section','Two sections');
ylim([-65 5]);
vCheckGain = 20*log10(abs(freqz(vb,va,vCheck,dFs)));
disp('Frequency (Hz), one section (dB), two sections (dB):');
disp([vCheck(:),vCheckGain(:),2*vCheckGain(:)]);
