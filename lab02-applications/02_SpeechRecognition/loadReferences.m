function cRefs = loadReferences(cWords, iK, sDir)
%LOADREFERENCES Given helper: load and trim reference words for one speaker.
%   cWords: cell array of word names, iK: parts, sDir: speaker directory.
%   cRefs: cell array of fingerprints in exactly the same order as cWords.
    cRefs = cell(1, numel(cWords));
    for i = 1:numel(cWords)
        [vx, dFs] = audioread(fullfile(sDir, [cWords{i} '_ref.wav']));
        cRefs{i} = asp.fingerprint(asp.trimWord(vx, dFs), dFs, iK);
    end
end
