function vw = trimWord(vx, dFs)
%TRIMWORD  Cut the spoken word out of a recording (given).
%   Energy in 10 ms frames; frames above -20 dB of the loudest frame count
%   as speech. Starting at the loudest frame, the word grows to the left
%   and right as long as the next speech frame is at most 0.15 s away.
    vx = vx(:);
    iL = round(0.01 * dFs);                    % frame length: 10 ms
    iM = floor(numel(vx) / iL);                % number of frames
    vE = sum(reshape(vx(1:iM*iL), iL, iM).^2, 1);
    bOn  = vE > max(vE) * 10^(-20/10);         % speech frames
    iGap = 15;                                 % 0.15 s
    [~, iK] = max(vE);
    iA = iK;
    while true
        iPrev = find(bOn(max(1, iA-iGap) : iA-1), 1, 'first');
        if isempty(iPrev), break; end
        iA = max(1, iA-iGap) + iPrev - 1;
    end
    iB = iK;
    while true
        iNext = find(bOn(iB+1 : min(iM, iB+iGap)), 1, 'last');
        if isempty(iNext), break; end
        iB = iB + iNext;
    end
    vw = vx((iA-1)*iL + 1 : iB*iL);
end
