%% Q6: DTMF keypad tone detection using the Goertzel algorithm
% Keep tone1.wav ... tone5.wav in the same folder as this script.
clc; clear; close all;

%% Settings
files = {'F:\dsp\el\tone1.wav','F:\dsp\el\tone2.wav','F:\dsp\el\tone3.wav','F:\dsp\el\tone4.wav','F:\dsp\el\tone5.wav'};
truth = {'1','2','3','4','5'};            % keys actually pressed
rowF  = [697 770 852 941];
colF  = [1209 1336 1477 1633];
allF  = [rowF colF];
keys  = ['1' '2' '3' 'A'; '4' '5' '6' 'B'; '7' '8' '9' 'C'; '*' '0' '#' 'D'];
fsT   = 16000;                             % working sampling rate
N     = 205;                              % block length (about 25.6 ms)

%% (a) Load recordings
sig = cell(1,numel(files));
for i = 1:numel(files)
    [x,fs] = audioread(files{i});
    x = x(:,1);                           % use first channel
    fprintf('%s : fs = %d Hz, duration = %.2f s\n', files{i}, fs, numel(x)/fs);
    if fs ~= fsT, x = resample(x, fsT, fs); end
    sig{i} = x/max(abs(x));
end
fs = fsT;

%% (b),(c),(d) Goertzel, compare with FFT, decode key
fprintf('\nFile        Row(Hz) Col(Hz) Decoded  Pressed  MaxErr(Goertzel-FFT)\n');
blocks = cell(1,numel(files));
for i = 1:numel(sig)
    x = sig{i};
    e = movmean(x.^2, N);
    [~,m] = max(e);           % loudest part
    s0 = min(max(m-floor(N/2),1), numel(x)-N+1);
    blk = x(s0:s0+N-1);
    blocks{i} = blk;

    X = fft(blk, N);
    G = zeros(1,8);
    Fb = zeros(1,8);
    for j = 1:8
        k     = round(allF(j)*N/fs);                % nearest DFT bin
        G(j)  = sqrt(goertzel_pow(blk, k*fs/N, fs));% Goertzel at bin k
        Fb(j) = abs(X(k+1));                        % FFT bin (1-indexed)
    end
    [~,r] = max(G(1:4));
    [~,c] = max(G(5:8));
    fprintf('%-11s %5d   %5d     %s        %s       %.2e\n', files{i}, rowF(r), colF(c), keys(r,c), truth{i}, max(abs(G-Fb)));

    figure(i);
    subplot(2,1,1);
    stem(allF, G, 'filled');
    grid on;
    xlabel('Frequency (Hz)'); 
    ylabel('|X| Goertzel');
    title(sprintf('Key %s (tone%d.wav): Goertzel at 8 DTMF frequencies', truth{i}, i), 'Interpreter','none');
    subplot(2,1,2);
    f = (0:N-1)*fs/N;
    plot(f(1:floor(N/2)), abs(X(1:floor(N/2))));
    hold on;
    stem(allF, Fb, 'r');
    grid on;
    xlabel('Frequency (Hz)'); 
    ylabel('|X| FFT');
    legend('FFT spectrum','FFT bins at DTMF freqs');
    figure; bar([G; Fb]');
    grid on;
    set(gca,'XTickLabel',allF);
    xlabel('DTMF frequency (Hz)');
    ylabel('Magnitude');
    legend('Goertzel','FFT');
    title(sprintf('Key %s: Goertzel vs FFT', truth{i}), 'Interpreter','none');
end

%% (e1) Noise test (uses first recording)
x = sig{1}; blk = blocks{1};
[rt,ct] = find(keys == truth{1});
snrs = 20:-5:-10;
trials = 200; 
acc = zeros(size(snrs));
for a = 1:numel(snrs)
    ok = 0;
    for t = 1:trials
        nz = sqrt(mean(blk.^2)/10^(snrs(a)/10))*randn(N,1);
        y  = blk + nz;
        G  = arrayfun(@(f) goertzel_pow(y,f,fs), allF);
        [~,r] = max(G(1:4));
        [~,c] = max(G(5:8));
        ok = ok + (r==rt && c==ct);
    end
    acc(a) = 100*ok/trials;
end
figure; plot(snrs, acc, '-o'); grid on;
xlabel('SNR (dB)'); ylabel('Correct detection (%)');
title('Detection accuracy vs noise');

%% (e2) Tone duration test (uses first recording)
durs = [5 10 15 20 25.6 40 80];           % ms
ok2 = zeros(size(durs));
e = movmean(x.^2, N);
[~,m] = max(e);
for d = 1:numel(durs)
    Nd = round(durs(d)/1000*fs);
    s  = min(max(m-floor(Nd/2),1), numel(x)-Nd+1);
    y  = x(s:s+Nd-1);
    G  = arrayfun(@(f) goertzel_pow(y,f,fs), allF);
    [~,r] = max(G(1:4));
    [~,c] = max(G(5:8));
    ok2(d) = (r==rt && c==ct);
end
disp(table(durs', ok2', 'VariableNames', {'Duration_ms','Correct'}));

%% Goertzel function: returns |X(f)|^2
function P = goertzel_pow(x, f, fs)
    coeff = 2*cos(2*pi*f/fs);
    s1 = 0; s2 = 0;
    for n = 1:numel(x)
        s0 = x(n) + coeff*s1 - s2;
        s2 = s1; s1 = s0;
    end
    P = s1^2 + s2^2 - coeff*s1*s2;
end
