% PROVIDED EXPERIMENT: Measure a known frequency from its spectrum.
clear; clc;
dFs = 44100; dDur = 1; vRange = [60 1000];
for dF0 = [440 445]
    for dA = [1 0.2]
        [vx,~] = asp.generateTone(dF0,dA,dDur,dFs);
        [vX,vf] = asp.magSpectrum(vx,dFs,numel(vx));
        dEst = asp.estimateFrequency(vX,vf,vRange);
        fprintf('Input %.1f Hz, amplitude %.1f: %.1f Hz\n',dF0,dA,dEst);
    end
end
