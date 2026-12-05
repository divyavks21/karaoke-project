[y, Fs] = audioread('weezer.flac');
clear sound

L = y(:,1);  R = y(:,2);


side = (L - R)/2;                     % centered vocals (and bass) cancel
mid  = (L + R)/2;                     % everything centered

N = length(mid);
M = fftshift(fft(mid));
f = ((0:N-1).' - floor(N/2)) * Fs/N;  % shifted frequency axis, any N
H = double(abs(f) <= 120);            % symmetric low-pass at 120 Hz
bass = real(ifft(ifftshift(M .* H)));

karaoke = side + bass;
soundsc(karaoke, Fs);
audiowrite('karaoke.wav', karaoke/max(abs(karaoke)), Fs);



%% Frequency plot: all spectra on one axis (linear frequency)
S = fftshift(fft(side));
K = fftshift(fft(karaoke));

pos = f > 0;
fp  = f(pos);

win = 501;
dB  = @(X) 20*log10(movmean(abs(X(pos)), win)/N + eps);
mid_dB  = dB(M);
bass_dB = dB(M .* H);
side_dB = dB(S);
kar_dB  = dB(K);

fmax = 1000;      % upper frequency limit (Hz); use Fs/2 for the full range
k = find(fp <= fmax);
k = k(round(linspace(1, numel(k), min(4000, numel(k)))));   % evenly spaced points

figure('Name', 'Karaoke spectra');
plot(fp(k), mid_dB(k),  'Color', [0.7 0.7 0.7], 'LineWidth', 1); hold on
plot(fp(k), side_dB(k), 'LineWidth', 1);
plot(fp(k), bass_dB(k), '--', 'LineWidth', 1.5);
plot(fp(k), kar_dB(k),  'LineWidth', 1.5);
xline(120, ':k', '120 Hz cutoff', 'LabelVerticalAlignment', 'bottom');

xlim([0 fmax]); ylim([max(mid_dB)-90, max(mid_dB)+5]); grid on
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Karaoke processing: spectra');
legend('mid (center: vocal, bass, drums)', ...
       'side (vocal removed)', ...
       'bass = mid after low-pass', ...
       'karaoke = side + bass', ...
       'Location', 'northeast');