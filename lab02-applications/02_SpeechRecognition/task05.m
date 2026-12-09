% GIVEN experiment: analyse the effect of temporal segmentation.
clearvars;
cVocab = {{'yes','no'},{'down','right'}, ...
    {'yes','no','up','down','left','right','go','stop'}};
vK = [1 2 4 8]; mCorrect = zeros(numel(vK),numel(cVocab));
for i = 1:numel(vK)
    for j = 1:numel(cVocab)
        mCorrect(i,j) = testAll(cVocab{j},vK(i));
    end
end
disp(array2table([vK(:) mCorrect], ...
    'VariableNames',{'Parts','YesNo','DownRight','AllWords'}));
sDir = 'files/words/s01';
[vYes,dFs] = audioread(fullfile(sDir,'yes_ref.wav'));
mYes = asp.fingerprint(asp.trimWord(vYes,dFs),dFs,4);
figure('Name','Temporal fingerprint'); imagesc(1:4,1:16,mYes); axis xy;
colorbar; xlabel('Part'); ylabel('Band index'); title('yes: 16 x 4 features (dB)');
[vRight,dFs] = audioread(fullfile(sDir,'right_test.wav'));
cWords = cVocab{3}; figure('Name','right: errors for two segment counts');
for i = 1:2
    iK = [1 4]; iParts = iK(i);
    cRefs = loadReferences(cWords,iParts,sDir);
    mF = asp.fingerprint(asp.trimWord(vRight,dFs),dFs,iParts);
    [sWord,vD] = asp.recognize(mF,cRefs,cWords);
    subplot(2,1,i); bar(vD); grid on;
    set(gca,'XTick',1:numel(cWords),'XTickLabel',cWords); ylabel('Error');
    title(sprintf('K = %d: right -> %s',iParts,sWord));
end
