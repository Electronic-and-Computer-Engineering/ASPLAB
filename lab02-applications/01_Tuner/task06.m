% PROVIDED EXPERIMENT: Connect the completed tuner to the given microphone display.
clear; clc;
dFs = 44100; dDur = 0.25; iNfft = 65536;
vRange = [100 1500]; dFref = 440;
asp.runLiveTuner(@asp.tuner,dFs,dDur,iNfft,vRange,dFref);
