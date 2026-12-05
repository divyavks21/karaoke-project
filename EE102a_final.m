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
audiowrite('karaoke weezer.wav', karaoke/max(abs(karaoke)), Fs);


%% Pitch change: sampled signal convolved with (rect * rect), then resampled
[audio, Fs] = audioread('karaoke weezer.wav');
clear sound
x = mean(audio, 2);             % mono input
n = 6;                          % semitones: + = higher, - = lower
r = 2^(n/12);                   % pitch ratio
L = 4;                          % fine-grid points per original sample

% 1) Sampled version on a fine grid: original samples with zeros between
xu = zeros(length(x)*L, 1);
xu(1:L:end) = x;

% 2) Kernel = rect convolved with rect (triangle, peak = 1)
rect   = ones(L, 1);
kernel = conv(rect, rect) / L;

% 3) Linear interpolation = convolve the impulses with the kernel
xi = conv(xu, kernel);
xi = xi(L : L + length(xu) - 1);    % center each triangle on its sample

% 4) Read the interpolated signal at steps of r (in original samples)
idx = round(1 + (0 : floor((length(xu)-1)/(r*L))) * r*L);
y   = xi(idx);

% 5) Fix the tempo with a time stretch (pitch stays shifted)
y = stretchAudio(y, 1/r);

% Play and save
y = 0.99 * y / max(abs(y));
clear sound;  sound(y, Fs)
audiowrite('pitch_shifted_rectconv.wav', y, Fs);


