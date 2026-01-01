clear; clc; close all;

%  SECTION 3.1: AWGN CHANNEL
fprintf('SECTION 3.1: AWGN Channel Performance\n');

% Simulation parameters
Nsym_awgn = 100000;  % Number of symbols for AWGN (more for accurate BER)
EbN0_dB_awgn = 0:1:12;  % Eb/N0 range for AWGN

% Initialize results
BER_bpsk_uncoded = zeros(size(EbN0_dB_awgn));
BER_qpsk_uncoded = zeros(size(EbN0_dB_awgn));
BER_bpsk_coded = zeros(size(EbN0_dB_awgn));
BER_qpsk_coded = zeros(size(EbN0_dB_awgn));
BER_theo_bpsk = zeros(size(EbN0_dB_awgn));
BER_theo_qpsk = zeros(size(EbN0_dB_awgn));

% BPSK constellation
S_bpsk = [-1, 1];

% QPSK constellation
S_qpsk = (1/sqrt(2))*[1+1j, -1+1j, -1-1j, 1-1j];

fprintf('Simulating AWGN channel performance...\n');

for snr_idx = 1:length(EbN0_dB_awgn)
    EbN0_lin = 10^(EbN0_dB_awgn(snr_idx)/10);
    
    %% BPSK (uncoded and coded)
    % Uncoded BPSK
    Eb_bpsk = 1;  % Energy per bit for BPSK
    N0_bpsk = Eb_bpsk / EbN0_lin;
    sigma_bpsk = sqrt(N0_bpsk/2);
    
    % Generate random bits and modulate
    b_tx = randi([0 1], 1, Nsym_awgn);
    x_bpsk = 2*b_tx - 1;  % BPSK: 0->-1, 1->+1
    
    % Add noise
    n_bpsk = sigma_bpsk * randn(size(x_bpsk));
    y_bpsk = x_bpsk + n_bpsk;
    
    % Detect
    b_rx = y_bpsk > 0;
    BER_bpsk_uncoded(snr_idx) = sum(b_tx ~= b_rx) / Nsym_awgn;
    
    % BPSK CODED (rate 1/3)
    % Encode bits
    c_tx = repetition_encode(b_tx, 1/3);  % rate = 1/3
    
    % Modulate encoded bits
    x_bpsk_coded = 2*c_tx - 1;
    
    % Pass through SAME noise (uncoded sigma)
    n_bpsk_coded = sigma_bpsk * randn(size(x_bpsk_coded));
    y_bpsk_coded = x_bpsk_coded + n_bpsk_coded;
    
    % Make hard decisions
    c_rx = y_bpsk_coded > 0;
    
    % Decode
    b_rx_hat = repetition_decode(c_rx, 3);
    
    % Compute BER
    BER_bpsk_coded(snr_idx) = sum(b_tx ~= b_rx_hat) / length(b_tx);

   
    % Theoretical BPSK
    BER_theo_bpsk(snr_idx) = 0.5*erfc(sqrt(EbN0_lin));
    
    %% QPSK (uncoded and coded) - FIXED
    % Uncoded QPSK
    Eb_qpsk = 0.5;  % Energy per bit for QPSK (Es=1, 2 bits per symbol)
    N0_qpsk = Eb_qpsk / EbN0_lin;
    sigma_qpsk = sqrt(N0_qpsk/2);
    
    % Generate random bits and modulate using qpsk_mod
    b_qpsk = randi([0 1], 1, 2*Nsym_awgn);  % 2 bits per symbol
    x_qpsk = qpsk_mod(b_qpsk, 1);  % Use qpsk_mod function
    
    % Add noise
    n_qpsk = sigma_qpsk * (randn(size(x_qpsk)) + 1j*randn(size(x_qpsk)));
    y_qpsk = x_qpsk + n_qpsk;
    
    % Demodulate directly
    b_qpsk_rx = qpsk_demod(y_qpsk);
    BER_qpsk_uncoded(snr_idx) = sum(b_qpsk ~= b_qpsk_rx) / length(b_qpsk);
    
    % QPSK CODED (rate 1/3)
    
    % Encode bits
    c_qpsk_tx = repetition_encode(b_qpsk, 1/3);
    
    % Modulate encoded bits (must be multiple of 2)
    if mod(length(c_qpsk_tx), 2) ~= 0
        c_qpsk_tx = [c_qpsk_tx 0];  % pad if needed
    end
    
    x_qpsk_coded = qpsk_mod(c_qpsk_tx, 1);
    
    % Add SAME noise as uncoded QPSK
    n_qpsk_coded = sigma_qpsk * (randn(size(x_qpsk_coded)) + 1j*randn(size(x_qpsk_coded)));
    y_qpsk_coded = x_qpsk_coded + n_qpsk_coded;
    
    % Demodulate
    c_qpsk_rx = qpsk_demod(y_qpsk_coded);
    
    % Decode
    b_qpsk_rx_hat = repetition_decode(c_qpsk_rx, 3);
    
    % Compute BER
    BER_qpsk_coded(snr_idx) = sum(b_qpsk ~= b_qpsk_rx_hat(1:length(b_qpsk))) / length(b_qpsk);

  
    % Theoretical QPSK (same as BPSK in terms of Eb/N0)
    BER_theo_qpsk(snr_idx) = 0.5*erfc(sqrt(EbN0_lin));
    
    if mod(snr_idx, 3) == 0
        fprintf('  Eb/N0 = %2d dB: BPSK=%.5f, QPSK=%.5f\n', ...
                EbN0_dB_awgn(snr_idx), BER_bpsk_uncoded(snr_idx), BER_qpsk_uncoded(snr_idx));
    end
end

fprintf('AWGN simulation complete!\n\n');

%% Constellation Diagrams at SNR = 6 dB
fprintf('Generating constellation diagrams...\n');

SNR_const = 6;  % dB
EbN0_const = 10^(SNR_const/10);

% BPSK constellation
Nsym_const = 2000;
b_bpsk_const = randi([0 1], 1, Nsym_const);
x_bpsk_const = 2*b_bpsk_const - 1;
N0_bpsk_const = 1 / EbN0_const;
sigma_bpsk_const = sqrt(N0_bpsk_const/2);
n_bpsk_const = sigma_bpsk_const * (randn(size(x_bpsk_const)) + 1j*randn(size(x_bpsk_const)));
y_bpsk_const = x_bpsk_const + n_bpsk_const;

% QPSK constellation
b_qpsk_const = randi([0 1], 1, 2*Nsym_const);
x_qpsk_const = qpsk_mod(b_qpsk_const, 1);
N0_qpsk_const = 0.5 / EbN0_const;  % Eb = 0.5 for QPSK
sigma_qpsk_const = sqrt(N0_qpsk_const/2);
n_qpsk_const = sigma_qpsk_const * (randn(size(x_qpsk_const)) + 1j*randn(size(x_qpsk_const)));
y_qpsk_const = x_qpsk_const + n_qpsk_const;

% Plot constellations
figure('Position', [25 25 1200 500]);

subplot(1,2,1);
plot(real(y_bpsk_const), imag(y_bpsk_const), 'r.', 'MarkerSize', 4); hold on;
plot([-1 1], [0 0], 'bo', 'LineWidth', 2, 'MarkerSize', 10);
grid on; axis equal;
xlabel('In-Phase', 'FontSize', 11);
ylabel('Quadrature', 'FontSize', 11);
title(sprintf('BPSK Constellation (SNR = %d dB)', SNR_const), 'FontSize', 13);
legend('Received Samples','Ideal Symbols','Location','southoutside', 'FontSize', 10);
xlim([-3 3]); ylim([-2 2]);

subplot(1,2,2);
plot(real(y_qpsk_const), imag(y_qpsk_const), 'r.', 'MarkerSize', 4); hold on;
plot(real(S_qpsk), imag(S_qpsk), 'bo', 'LineWidth', 2, 'MarkerSize', 10);
grid on; axis equal;
xlabel('In-Phase', 'FontSize', 11);
ylabel('Quadrature', 'FontSize', 11);
title(sprintf('QPSK Constellation (SNR = %d dB)', SNR_const), 'FontSize', 13);
legend('Received Samples','Ideal Symbols','Location','southoutside', 'FontSize', 10);
xlim([-2 2]); ylim([-2 2]);

fprintf('Constellation diagrams complete!\n\n');

%% AWGN Graphs
% Figure: BPSK Performance
figure('Position', [50 50 800 600]);
semilogy(EbN0_dB_awgn, BER_theo_bpsk, 'k--', 'LineWidth', 2, 'DisplayName', 'Theory');
hold on; grid on;
semilogy(EbN0_dB_awgn, BER_bpsk_uncoded, 'bo-', 'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'Uncoded');
semilogy(EbN0_dB_awgn, BER_bpsk_coded, 'rs-', 'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'Coded (Rate 1/3)');
xlabel('E_b/N_0 (dB)', 'FontSize', 12);
ylabel('Bit Error Rate (BER)', 'FontSize', 12);
title('BPSK Performance over AWGN Channel', 'FontSize', 14);
legend('Location', 'southwest', 'FontSize', 11);
ylim([1e-6 1]);
grid on;

% Figure: QPSK Performance
figure('Position', [100 100 800 600]);
semilogy(EbN0_dB_awgn, BER_theo_qpsk, 'k--', 'LineWidth', 2, 'DisplayName', 'Theory');
hold on; grid on;
semilogy(EbN0_dB_awgn, BER_qpsk_uncoded, 'bo-', 'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'Uncoded');
semilogy(EbN0_dB_awgn, BER_qpsk_coded, 'rs-', 'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'Coded (Rate 1/3)');
xlabel('E_b/N_0 (dB)', 'FontSize', 12);
ylabel('Bit Error Rate (BER)', 'FontSize', 12);
title('QPSK Performance over AWGN Channel', 'FontSize', 14);
legend('Location', 'southwest', 'FontSize', 11);
ylim([1e-6 1]);
grid on;

% Figure: Complete Comparison (Coded vs Uncoded)
figure('Position', [200 200 900 600]);
semilogy(EbN0_dB_awgn, BER_theo_bpsk, 'k--', 'LineWidth', 2.5, 'DisplayName', 'Theory');
hold on; grid on;
semilogy(EbN0_dB_awgn, BER_bpsk_uncoded, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 7, 'DisplayName', 'BPSK Uncoded');
semilogy(EbN0_dB_awgn, BER_bpsk_coded, 'b-s', 'LineWidth', 1.5, 'MarkerSize', 7, 'DisplayName', 'BPSK Coded');
semilogy(EbN0_dB_awgn, BER_qpsk_uncoded, 'r-o', 'LineWidth', 1.5, 'MarkerSize', 7, 'DisplayName', 'QPSK Uncoded');
semilogy(EbN0_dB_awgn, BER_qpsk_coded, 'r-s', 'LineWidth', 1.5, 'MarkerSize', 7, 'DisplayName', 'QPSK Coded');
xlabel('E_b/N_0 (dB)', 'FontSize', 12);
ylabel('Bit Error Rate (BER)', 'FontSize', 12);
title('Complete AWGN Performance Comparison', 'FontSize', 14);
legend('Location', 'southwest', 'FontSize', 10);
ylim([1e-6 1]);
grid on;

%  SECTION 3.2: LINEAR ISI CHANNEL (MLSE & ZF)
fprintf('\nSECTION 3.2: Linear ISI Channel (MLSE Viterbi & ZF)\n');
fprintf('----------------------------------------------------\n');

% Channel configurations
channels = {
    [2; 1],           % Moderate ISI
    [1; 0.5],         % Light ISI  
    [1; 0.8; 0.3]     % Severe ISI (3-tap)
};
channel_names = {'h=[2,1]', 'h=[1,0.5]', 'h=[1,0.8,0.3]'};

% Normalize each channel to unit energy
for k = 1:length(channels)
    h = channels{k};
    channels{k} = h / norm(h);   % ||h||2 = 1
end

% Simulation parameters
Nsym_isi = 10000;
EbN0_dB_isi = 0:2:16;
num_channels = length(channels);
Lg = 7;  % ZF equalizer length

% Initialize results
BER_awgn_ref = zeros(1, length(EbN0_dB_isi));
BER_mlse = zeros(num_channels, length(EbN0_dB_isi));
BER_zf = zeros(num_channels, length(EbN0_dB_isi));
BER_theo_isi = zeros(1, length(EbN0_dB_isi));

fprintf('Simulating MLSE and ZF performance...\n');

for ch_idx = 1:num_channels
    h = channels{ch_idx};
    fprintf('  Channel %d: %s\n', ch_idx, channel_names{ch_idx});
    
    for snr_idx = 1:length(EbN0_dB_isi)
        EbN0_lin = 10^(EbN0_dB_isi(snr_idx)/10);
        Eb = 0.5;
        N0 = Eb / EbN0_lin;
        sigma = sqrt(N0/2);
        
        % Generate QPSK symbols
        rng(100 + ch_idx*100 + snr_idx);
        x = S_qpsk(randi([1 4], 1, Nsym_isi));
        
        % ISI channel + noise
        y = filter(h, 1, x);
        n = sigma * (randn(size(y)) + 1j*randn(size(y)));
        y_noisy = y + n;
        
        % MLSE detection
        x_hat_mlse = mlse_qpsk_viterbi(y_noisy, h, S_qpsk);
        
        % Calculate MLSE BER
        b_tx = qpsk_demod(x);
        b_rx_mlse = qpsk_demod(x_hat_mlse);
        Lb_mlse = min(length(b_tx), length(b_rx_mlse));
        BER_mlse(ch_idx, snr_idx) = sum(b_tx(1:Lb_mlse) ~= b_rx_mlse(1:Lb_mlse)) / Lb_mlse;
        
        % ZF equalizer detection
        x_hat_zf = zf_equalizer(y_noisy, h, Lg);
        
        % Calculate ZF BER
        b_rx_zf = qpsk_demod(x_hat_zf);
        Lb_zf = min(length(b_tx), length(b_rx_zf));
        BER_zf(ch_idx, snr_idx) = sum(b_tx(1:Lb_zf) ~= b_rx_zf(1:Lb_zf)) / Lb_zf;
        
        % AWGN reference (only for first channel to avoid redundancy)
        if ch_idx == 1
            y_awgn = x + n;
            b_rx_awgn = qpsk_demod(y_awgn);
            Lb_awgn = min(length(b_tx), length(b_rx_awgn));
            BER_awgn_ref(snr_idx) = sum(b_tx(1:Lb_awgn) ~= b_rx_awgn(1:Lb_awgn)) / Lb_awgn;
        end
    end
end

% Theoretical QPSK (AWGN baseline)
for snr_idx = 1:length(EbN0_dB_isi)
    BER_theo_isi(snr_idx) = 0.5*erfc(sqrt(10^(EbN0_dB_isi(snr_idx)/10)));
end

fprintf('MLSE and ZF simulation complete!\n\n');

%% ISI Constellation Diagrams
fprintf('Generating ISI constellation diagrams...\n');

% Parameters for constellation visualization
SNR_isi_const = 10;  % dB for constellation
EbN0_const_isi = 10^(SNR_isi_const/10);
Eb_const = 0.5;
N0_const = Eb_const / EbN0_const_isi;
sigma_const = sqrt(N0_const/2);
Nsym_const_isi = 2000;

% Use h=[2,1] channel for visualization
h_vis = channels{1};

% Generate QPSK symbols
rng(999);
x_const = S_qpsk(randi([1 4], 1, Nsym_const_isi));

% ISI channel
y_isi_const = filter(h_vis, 1, x_const);
n_const = sigma_const * (randn(size(y_isi_const)) + 1j*randn(size(y_isi_const)));
y_isi_noisy = y_isi_const + n_const;

% MLSE equalized
x_hat_mlse_const = mlse_qpsk_viterbi(y_isi_noisy, h_vis, S_qpsk);

% ZF equalized
x_hat_zf_const = zf_equalizer(y_isi_noisy, h_vis, Lg);

% Plot ISI constellations
figure('Position', [400 400 1400 450]);

% Original transmitted constellation
subplot(1,4,1);
plot(real(x_const), imag(x_const), 'b.', 'MarkerSize', 4); hold on;
plot(real(S_qpsk), imag(S_qpsk), 'ro', 'LineWidth', 2, 'MarkerSize', 10);
grid on; axis equal;
xlabel('In-Phase', 'FontSize', 11);
ylabel('Quadrature', 'FontSize', 11);
title('Transmitted (No ISI)', 'FontSize', 12);
legend('Symbols','Ideal','Location','southoutside', 'FontSize', 9);
xlim([-1.5 1.5]); ylim([-1.5 1.5]);

% Received with ISI (before equalization)
subplot(1,4,2);
plot(real(y_isi_noisy), imag(y_isi_noisy), 'r.', 'MarkerSize', 4); hold on;
plot(real(S_qpsk), imag(S_qpsk), 'bo', 'LineWidth', 2, 'MarkerSize', 10);
grid on; axis equal;
xlabel('In-Phase', 'FontSize', 11);
ylabel('Quadrature', 'FontSize', 11);
title(sprintf('Received with ISI (SNR=%d dB)', SNR_isi_const), 'FontSize', 12);
legend('Received','Ideal','Location','southoutside', 'FontSize', 9);
xlim([-3 3]); ylim([-3 3]);

% After MLSE equalization
subplot(1,4,3);
plot(real(x_hat_mlse_const), imag(x_hat_mlse_const), 'g.', 'MarkerSize', 4); hold on;
plot(real(S_qpsk), imag(S_qpsk), 'ro', 'LineWidth', 2, 'MarkerSize', 10);
grid on; axis equal;
xlabel('In-Phase', 'FontSize', 11);
ylabel('Quadrature', 'FontSize', 11);
title('After MLSE Equalization', 'FontSize', 12);
legend('MLSE Output','Ideal','Location','southoutside', 'FontSize', 9);
xlim([-1.5 1.5]); ylim([-1.5 1.5]);

% After ZF equalization
subplot(1,4,4);
plot(real(x_hat_zf_const), imag(x_hat_zf_const), 'm.', 'MarkerSize', 4); hold on;
plot(real(S_qpsk), imag(S_qpsk), 'ro', 'LineWidth', 2, 'MarkerSize', 10);
grid on; axis equal;
xlabel('In-Phase', 'FontSize', 11);
ylabel('Quadrature', 'FontSize', 11);
title('After ZF Equalization', 'FontSize', 12);
legend('ZF Output','Ideal','Location','southoutside', 'FontSize', 9);
xlim([-2 2]); ylim([-2 2]);

sgtitle('ISI Channel: Constellation Evolution (h=[2,1])', 'FontSize', 14, 'FontWeight', 'bold');

fprintf('ISI constellation diagrams complete!\n\n');

%% ISI Channel Graphs
% Figure: MLSE Performance (All Channels)
figure('Position', [250 250 900 600]);
semilogy(EbN0_dB_isi, BER_theo_isi, 'k--', 'LineWidth', 2.5, 'DisplayName', 'AWGN (No ISI)');
hold on; grid on;

colors = {'b-o', 'r-s', 'm-^'};
for ch_idx = 1:num_channels
    semilogy(EbN0_dB_isi, BER_mlse(ch_idx, :), colors{ch_idx}, ...
             'LineWidth', 1.5, 'MarkerSize', 8, ...
             'DisplayName', ['MLSE: ' channel_names{ch_idx}]);
end

xlabel('E_b/N_0 (dB)', 'FontSize', 12);
ylabel('Bit Error Rate (BER)', 'FontSize', 12);
title('MLSE Viterbi Equalizer Performance over ISI Channels', 'FontSize', 14);
legend('Location', 'southwest', 'FontSize', 11);
ylim([1e-5 1]);
grid on;

% Figure: Channel Frequency Responses
figure('Position', [350 350 1000 500]);
for ch_idx = 1:num_channels
    h = channels{ch_idx};
    [H, W] = freqz(h, 1, 512);
    
    subplot(2, num_channels, ch_idx);
    plot(W/pi, 20*log10(abs(H)), 'LineWidth', 2);
    grid on;
    xlabel('Normalized Frequency (\times\pi rad/sample)');
    ylabel('Magnitude (dB)');
    title(['Channel ' num2str(ch_idx) ': Magnitude']);
    
    subplot(2, num_channels, ch_idx + num_channels);
    plot(W/pi, angle(H)*180/pi, 'LineWidth', 2);
    grid on;
    xlabel('Normalized Frequency (\times\pi rad/sample)');
    ylabel('Phase (degrees)');
    title(['Channel ' num2str(ch_idx) ': Phase']);
end
sgtitle('ISI Channel Frequency Responses', 'FontSize', 14, 'FontWeight', 'bold');

% Figure: MLSE vs ZF vs AWGN (per channel, subplots)
figure('Position', [400 400 1200 400]);
for ch_idx = 1:num_channels
    subplot(1, num_channels, ch_idx);
    semilogy(EbN0_dB_isi, BER_theo_isi, 'k--', 'LineWidth', 2, ...
             'DisplayName', 'AWGN (No ISI)');
    hold on; grid on;
    semilogy(EbN0_dB_isi, BER_mlse(ch_idx, :), colors{ch_idx}, ...
             'LineWidth', 1.5, 'MarkerSize', 7, 'DisplayName', 'MLSE');
    semilogy(EbN0_dB_isi, BER_zf(ch_idx, :), 'g-.*', ...
             'LineWidth', 1.5, 'MarkerSize', 7, 'DisplayName', 'ZF');
    
    xlabel('E_b/N_0 (dB)', 'FontSize', 11);
    ylabel('BER', 'FontSize', 11);
    title(channel_names{ch_idx}, 'FontSize', 12);
    ylim([1e-5 1]);
    legend('Location', 'southwest', 'FontSize', 9);
end
sgtitle('MLSE vs ZF Equalizer Performance over ISI Channels', ...
        'FontSize', 14, 'FontWeight', 'bold');