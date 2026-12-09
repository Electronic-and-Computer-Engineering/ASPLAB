% GIVEN: clean and contaminated clarinet; do not modify.
[vx, dFs] = audioread('../../lab01-signals-and-systems/files/recordings/aclarinet.mp3');
vx = vx(:,1);
vTime = (0:numel(vx)-1).' / dFs;
vPhase = 2*pi*cumsum(5000 + 1000*sin(2*pi*0.3*vTime)) / dFs;
vd = vx + 0.1*sin(vPhase);
snr = @(vy) 10*log10(sum(vx.^2) / sum((vy-vx).^2));
