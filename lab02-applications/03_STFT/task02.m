% GIVEN experiment: independent inverse test, then full round trip.
clearvars;
mFrames = [0 0 1 3 5 0; 0 0 2 4 6 0; 0 1 3 5 0 0; 0 2 4 6 0 0];
mKnown = fft(mFrames,[],1);
vSmall = asp.istft(mKnown,2,ones(4,1),6);
disp('Reconstructed small signal:'); disp(vSmall.');
fprintf('Small maximum error: %.3g\n',max(abs(vSmall-(1:6).')));
prepareSignal;
iN = 1024; iHop = iN; vw = ones(iN,1);
[mX,vf,vt] = asp.stft(vd,dFs,iN,iHop,vw);
vy = asp.istft(mX,iHop,vw,numel(vd));
fprintf('Recording maximum error: %.3g\n',max(abs(vy-vd)));
figure('Name','Round-trip residual'); plot(vTime,vy-vd); grid on;
xlabel('Time / s'); ylabel('Reconstruction error');
