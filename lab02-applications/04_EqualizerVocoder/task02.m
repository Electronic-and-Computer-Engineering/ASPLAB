% Three-band equalizer.
clearvars;
[vx,dFs] = audioread('../../lab01-signals-and-systems/files/recordings/aclarinet.mp3');
vx = vx(:,1);
mBand = [200 100; 1000 300; 4000 1500]; vG = [6 -6 6];
vf = logspace(2,4,1000).';
% TODO: Cascade the filters, compare responses and listen.
error('Complete the experiment.');
