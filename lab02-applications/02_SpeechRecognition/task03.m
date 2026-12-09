% GIVEN experiment: first compare manually, then use your classifier.
clearvars;
bClassify = false; % Set true AFTER implementing asp.recognize.
sDir = 'files/words/s01'; iK = 1;
[vYes,dFs] = audioread(fullfile(sDir,'yes_ref.wav'));
[vNo,~] = audioread(fullfile(sDir,'no_ref.wav'));
[vUnknown,~] = audioread(fullfile(sDir,'yes_test.wav'));
mYes = asp.fingerprint(asp.trimWord(vYes,dFs),dFs,iK);
mNo = asp.fingerprint(asp.trimWord(vNo,dFs),dFs,iK);
mUnknown = asp.fingerprint(asp.trimWord(vUnknown,dFs),dFs,iK);
cRefs = {mYes,mNo}; cWords = {'yes','no'};
figure('Name','Manual comparison'); plot(1:16,[mUnknown mYes mNo],'-o');
grid on; xlabel('Band index'); ylabel('Centred feature / dB');
legend('Unknown','yes reference','no reference');
if bClassify
    [vOther,~] = audioread(fullfile(sDir,'no_test.wav'));
    mOther = asp.fingerprint(asp.trimWord(vOther,dFs),dFs,iK);
    [sYes,vDyes] = asp.recognize(mUnknown,cRefs,cWords);
    [sNo,vDno] = asp.recognize(mOther,cRefs,cWords);
    fprintf('yes test -> %s; errors: ',sYes); disp(vDyes);
    fprintf('no test  -> %s; errors: ',sNo); disp(vDno);
else
    disp('Use mUnknown, mYes and mNo to calculate the two errors yourself.');
end
