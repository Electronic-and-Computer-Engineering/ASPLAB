% GIVEN experiment: increase the vocabulary without changing the classifier.
clearvars;
cWords = {'yes','no','up','down','left','right','go','stop'};
sDir = 'files/words/s01'; iK = 1;
iTwo = testAll(cWords(1:2),iK); iEight = testAll(cWords,iK);
cRefs = loadReferences(cWords,iK,sDir);
[vx,dFs] = audioread(fullfile(sDir,'right_test.wav'));
mF = asp.fingerprint(asp.trimWord(vx,dFs),dFs,iK);
[sWord,vD] = asp.recognize(mF,cRefs,cWords);
figure('Name','Eight reference errors'); bar(vD); grid on;
set(gca,'XTick',1:numel(cWords),'XTickLabel',cWords); ylabel('Error');
title(['right test -> ' sWord]); disp(vD);
