function runLiveTuner(hTuner, dFs, dDur, iNfft, vRange, dFref)
% Given microphone and display infrastructure. Close the figure to stop.
% hTuner is a function handle to your completed tuner.
% Uses sequential blocking recordings, not a hard real-time audio stream.
    rec = audiorecorder(dFs,16,1);
    hFig = figure('Name','Live instrument tuner','NumberTitle','off');
    hText = uicontrol(hFig,'Style','text','Units','normalized', ...
        'Position',[0.05 0.15 0.9 0.7],'FontSize',22, ...
        'String','Play a steady note. Close this window to stop.');
    cleanup = onCleanup(@() closeIfOpen(hFig));
    while isgraphics(hFig)
        recordblocking(rec,dDur);
        if ~isgraphics(hFig), break; end
        vx = getaudiodata(rec,'double');
        if isempty(vx)
            set(hText,'String','No audio samples');
        elseif sqrt(mean((vx-mean(vx)).^2)) < 1e-3
            % Simple empirical silence gate; not a calibrated sound level.
            set(hText,'String','Waiting for a tone ...');
        else
            [dF0,sNote,dCents,iMidi] = hTuner(vx,dFs,iNfft,vRange,dFref);
            set(hText,'String',sprintf('%s  (MIDI %d)\n%.2f Hz\n%+.2f cents', ...
                sNote,iMidi,dF0,dCents));
        end
        drawnow;
    end
end

function closeIfOpen(hFig)
    if isgraphics(hFig), close(hFig); end
end
