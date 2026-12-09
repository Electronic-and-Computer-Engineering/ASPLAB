function iOk = testAll(cWords, iK, sDir)
%TESTALL  Recognise every test word of all 16 speakers; return the number correct.
    if nargin < 3, sDir = 'files/words'; end
    iOk = 0; iN = 0;
    for s = 1:16
        sSpk = sprintf('%s/s%02d', sDir, s);
        cRefs = cell(1, numel(cWords));
        for i = 1:numel(cWords)
            [vx, dFs] = audioread(sprintf('%s/%s_ref.wav', sSpk, cWords{i}));
            cRefs{i} = asp.fingerprint(asp.trimWord(vx, dFs), dFs, iK);
        end
        for i = 1:numel(cWords)
            [vx, dFs] = audioread(sprintf('%s/%s_test.wav', sSpk, cWords{i}));
            sGuess = asp.recognize(asp.fingerprint(asp.trimWord(vx, dFs), dFs, iK), cRefs, cWords);
            iOk = iOk + strcmp(sGuess, cWords{i}); iN = iN + 1;
        end
    end
    fprintf('%d words, %d part(s): %d of %d correct (%.0f %%)\n', numel(cWords), iK, iOk, iN, 100*iOk/iN);
end
