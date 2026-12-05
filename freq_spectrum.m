songFile = '01-07_Say_It_Aint_So.flac';    % <- change this to pick the song

switch songFile
    case '01-04_Aint_Talkin_Bout_Love_(2015_Remaster).flac'
        songTitle = "Ain't Talkin' 'Bout Love - Van Halen";
    case '01-07_Say_It_Aint_So.flac'
        songTitle = "Say It Ain't So - Weezer";
    case '01-02_Eleanor_Rigby.flac'
        songTitle = "Eleanor Rigby - The Beatles";
    otherwise   % any other song: filename with _ turned into spaces
        [~, songTitle] = fileparts(songFile);
        songTitle = strrep(songTitle, '_', ' ');
end

[y, Fs] = audioread(songFile);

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



%% Frequency plot: two-sided spectrum (negative AND positive frequencies)
S = fftshift(fft(side));
K = fftshift(fft(karaoke));

useDB = false;     % true = dB,  false = plain amplitude
win   = 501;      % smoothing width (in FFT bins)
fmax  = 1000;     % plot from -fmax to +fmax Hz

if useDB
    mag  = @(X) 20*log10(movmean(abs(X), win)/N + eps);
    ylab = 'Magnitude (dB)';
else
    mag  = @(X) movmean(abs(X), win)/N;
    ylab = 'Amplitude';
end
center_mag = mag(M);
side_mag   = mag(S);
kar_mag    = mag(K);

k = find(abs(f) <= fmax);                                   % both sides now
k = k(round(linspace(1, numel(k), min(8000, numel(k)))));   % thin for speed

figure('Name', songTitle);
plot(f(k), center_mag(k), 'Color', [0.7 0.7 0.7], 'LineWidth', 1); hold on
plot(f(k), side_mag(k),   'LineWidth', 1);
plot(f(k), kar_mag(k),    'LineWidth', 1.5);
xline( 120, ':k', '+120 Hz cutoff', 'LabelVerticalAlignment', 'bottom');
xline(-120, ':k', '-120 Hz cutoff', 'LabelVerticalAlignment', 'bottom');

xlim([-fmax fmax]); grid on
if useDB
    ylim([max(center_mag)-90, max(center_mag)+5]);
else
    ylim([0, 1.1*max(center_mag)]);
end
xlabel('Frequency (Hz)'); ylabel(ylab);
title({songTitle, 'Karaoke processing: spectra'}, 'Interpreter', 'none');
legend('center (L+R)', 'side (L-R)', 'karaoke', 'Location', 'northeast');

%% Frequency plot: positive frequencies only
k = find(f > 0 & f <= fmax);                                % right half only
k = k(round(linspace(1, numel(k), min(4000, numel(k)))));   % thin for speed

figure('Name', [char(songTitle) ' (positive frequencies)']);
plot(f(k), center_mag(k), 'Color', [0.7 0.7 0.7], 'LineWidth', 1); hold on
plot(f(k), side_mag(k),   'LineWidth', 1);
xline(120, ':k', '120 Hz cutoff', 'LabelVerticalAlignment', 'bottom');

xlim([0 fmax]); grid on
if useDB
    ylim([max(center_mag)-90, max(center_mag)+5]);
else
    ylim([0, 1.1*max(center_mag)]);
end
xlabel('Frequency (Hz)'); ylabel(ylab);
title({songTitle, 'Karaoke processing: spectra (positive frequencies)'}, 'Interpreter', 'none');
legend('center (L+R)', 'side (L-R)', 'karaoke', 'Location', 'northeast');
