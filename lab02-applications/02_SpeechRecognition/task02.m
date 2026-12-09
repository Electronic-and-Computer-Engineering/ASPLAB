% GIVEN experiment: use your fingerprint function.
clearvars;
sDir = 'files/words/s01'; iK = 1;
[vYes,dFs] = audioread(fullfile(sDir,'yes_ref.wav'));
[vNo,~] = audioread(fullfile(sDir,'no_ref.wav'));
vYes = asp.trimWord(vYes,dFs); vNo = asp.trimWord(vNo,dFs);
mYes = asp.fingerprint(vYes,dFs,iK); mNo = asp.fingerprint(vNo,dFs,iK);
mScaled = asp.fingerprint(0.2*vYes,dFs,iK);
figure('Name','Fingerprints'); bar(1:16,[mYes mNo]); grid on;
xlabel('Band index'); ylabel('Centred feature / dB'); legend('yes','no');
fprintf('yes: %d features; first %.2f, last %.2f dB; mean %.3g dB\n', ...
    numel(mYes),mYes(1),mYes(end),mean(mYes));
fprintf('Maximum difference after scaling: %.3g dB\n',max(abs(mYes-mScaled)));
