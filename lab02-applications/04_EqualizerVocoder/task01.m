% GIVEN experiment: plot two EQ designs and report their centre gains.
clearvars;
dFs = 44100; dF0 = 1000; dB = 200;
vG = [12 -12]; vCheck = [800 1000 1200]; vf = logspace(2,4,1200).';
vTheta = linspace(0,2*pi,400); mGain = zeros(numel(vf),2);
figure('Name','EQ: poles, zeros and response');
for i = 1:2
    [vb,va] = asp.peakFilter(dF0,dB,vG(i),dFs);
    vH = freqz(vb,va,vf,dFs); mGain(:,i) = 20*log10(max(abs(vH(:)),1e-12));
    vZ = roots(vb); vP = roots(va);
    subplot(2,2,i); plot(cos(vTheta),sin(vTheta),'k:'); hold on;
    plot(real(vZ),imag(vZ),'bo','MarkerSize',8);
    plot(real(vP),imag(vP),'rx','MarkerSize',8); axis equal; grid on;
    xlim([0.85 1.02]); ylim([-0.2 0.2]); xlabel('Real'); ylabel('Imaginary');
    title(sprintf('%+d dB (zoom)',vG(i))); legend('Unit circle','Zeros','Poles');
    fprintf('Design %+d dB; coefficients b and a:\n',vG(i)); disp(vb); disp(va);
    fprintf('Gains at 800, 1000, 1200 Hz (dB): ');
    disp(20*log10(abs(freqz(vb,va,vCheck,dFs))));
end
subplot(2,2,[3 4]); semilogx(vf,mGain); grid on;
xlabel('Frequency / Hz'); ylabel('Gain / dB'); legend('+12 dB','-12 dB');
