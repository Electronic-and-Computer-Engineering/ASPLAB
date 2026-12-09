% PROVIDED EXPERIMENT: Investigate the relationship between musical notes and frequencies.
clear; clc;
dFref = 440;
vMidi = (60:72)';
vF = asp.midiToFrequency(vMidi,dFref);
disp(table(vMidi,vF,'VariableNames',{'MIDI','Frequency_Hz'}));
for dFref = [440 442]
    for dF0 = [440 442 445]
        [sNote,dCents,iMidi] = asp.nearestNote(dF0,dFref);
        fprintf('A4 ref %.0f Hz: %.0f Hz -> %s (%d), %+.2f cents\n',dFref,dF0,sNote,iMidi,dCents);
    end
end
