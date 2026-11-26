[y, Fs] = audioread('song.wav');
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