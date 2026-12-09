% Complete channel vocoder.
clearvars;
[vVoice,dFs] = audioread('files/voice.wav');
vt = (0:numel(vVoice)-1).' / dFs;
vCarrier = 2*mod(100*vt,1)-1;
vFc = 200*2.^((0:10)/2);
% TODO: Run the vocoder; listen and compare spectrograms.
error('Complete the experiment.');
