clear; close all; clc;

% Generate Message Signal
Fs_orig = 8000;  
duration = 0.5;  % 500 ms
t_orig = 0:1/Fs_orig:duration;
t_orig = t_orig(1:end-1);  % Make it exactly duration seconds

f1 = 200;   
f2 = 800;  
f3 = 50;    

m_full = 0.6*sin(2*pi*f1*t_orig) + 0.3*sin(2*pi*f2*t_orig);
m_full = m_full .* (1 + 0.3*sin(2*pi*f3*t_orig));

fprintf('Message signal: %.2f sec, Fs = %d Hz\n', duration, Fs_orig);
fprintf('Signal range: [%.3f, %.3f]\n', min(m_full), max(m_full));

%% Create main figure with tab group
mainFig = figure('Position', [50, 50, 1400, 800], 'Name', 'Communication Systems Analysis');
tabGroup = uitabgroup(mainFig);

%  TAB 1: Original Signal
tab1 = uitab(tabGroup, 'Title', '1. Original Signal');
ax1 = axes('Parent', tab1, 'Position', [0.1 0.15 0.85 0.75]);
plot(ax1, t_orig*1000, m_full, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.5);
grid(ax1, 'on'); xlabel(ax1, 'Time (ms)'); ylabel(ax1, 'Amplitude');
title(ax1, '1. Original Message Signal m(t)');
xlim(ax1, [0, 50]);

% Nyquist Sampling
fprintf('\n=== Nyquist Sampling ===\n');

% Estimate bandwidth
NFFT = 2^nextpow2(length(m_full));
M_fft = fft(m_full, NFFT);
f_axis = Fs_orig*(0:(NFFT/2))/NFFT;
P = abs(M_fft(1:NFFT/2+1)).^2;
threshold = 0.05 * max(P);
idx_bw = find(P > threshold, 1, 'last');
f_bandwidth = f_axis(idx_bw);
f_Nyquist = 2 * f_bandwidth;

fprintf('Estimated bandwidth: %.1f Hz\n', f_bandwidth);
fprintf('Nyquist rate: %.1f Hz\n', f_Nyquist);

% Sampling scenarios
fs_below = 0.5 * f_Nyquist;
fs_above = 2.0 * f_Nyquist;

[t_below, x_below] = sampling(t_orig, m_full, fs_below);
[t_above, x_above] = sampling(t_orig, m_full, fs_above);

x_recon_below = reconstruct(t_orig, x_below, fs_below);
x_recon_above = reconstruct(t_orig, x_above, fs_above);

%% TAB 2: Nyquist Sampling
tab2 = uitab(tabGroup, 'Title', '2. Nyquist Sampling');
ax2 = axes('Parent', tab2, 'Position', [0.08 0.55 0.88 0.38]);
plot(ax2, t_orig*1000, m_full, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.5); hold(ax2, 'on');
stem(ax2, t_below*1000, x_below, 'r', 'LineWidth', 1, 'MarkerSize', 4);
plot(ax2, t_orig*1000, x_recon_below, 'r--', 'LineWidth', 1.5);
grid(ax2, 'on'); xlabel(ax2, 'Time (ms)'); ylabel(ax2, 'Amplitude');
title(ax2, sprintf('2a. Below Nyquist Sampling (fs = %.1f Hz < fN = %.1f Hz) - Aliasing', fs_below, f_Nyquist));
legend(ax2, 'Original', 'Samples', 'Reconstructed');
xlim(ax2, [0, 50]);

ax3 = axes('Parent', tab2, 'Position', [0.08 0.08 0.88 0.38]);
plot(ax3, t_orig*1000, m_full, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.5); hold(ax3, 'on');
stem(ax3, t_above*1000, x_above, 'Color', [0.9 0.5 0.1], 'LineWidth', 1, 'MarkerSize', 4);
plot(ax3, t_orig*1000, x_recon_above, 'Color', [0.9 0.5 0.1], 'LineStyle', '--', 'LineWidth', 1.5);
grid(ax3, 'on'); xlabel(ax3, 'Time (ms)'); ylabel(ax3, 'Amplitude');
title(ax3, sprintf('2b. Above Nyquist Sampling (fs = %.1f Hz > fN = %.1f Hz) - Proper', fs_above, f_Nyquist));
legend(ax3, 'Original', 'Samples', 'Reconstructed');
xlim(ax3, [0, 50]);

fprintf('MSE (below Nyquist): %.6f\n', mean((m_full - x_recon_below).^2));
fprintf('MSE (above Nyquist): %.6f\n', mean((m_full - x_recon_above).^2));


% Fourier Series Representation
fprintf('\n=== Fourier Series ===\n');

T_period = 0.05;
t_chunk_idx = t_orig <= T_period;
t_chunk = t_orig(t_chunk_idx);
x_chunk = m_full(t_chunk_idx);

n_values = [5, 10, 20, 40];
colors = {'r', 'g', 'b', 'm'};

%% TAB 3: Fourier Series - Varying n
tab3 = uitab(tabGroup, 'Title', '3. FS - Varying n');
ax4 = axes('Parent', tab3, 'Position', [0.1 0.15 0.85 0.75]);
plot(ax4, t_chunk*1000, x_chunk, 'Color', [0.2 0.4 0.8], 'LineWidth', 2); hold(ax4, 'on');
legend_entries = {'Original'};

for i = 1:length(n_values)
    n = n_values(i);
    [xhat, ck] = ffs(x_chunk, t_chunk, n, T_period);
    plot(ax4, t_chunk*1000, real(xhat), colors{i}, 'LineWidth', 1.5);
    legend_entries{end+1} = sprintf('n = %d', n);
    fprintf('  n = %d: %d coefficients\n', n, length(ck));
end
grid(ax4, 'on'); xlabel(ax4, 'Time (ms)'); ylabel(ax4, 'Amplitude');
title(ax4, '3. Fourier Series Approximation (varying n, T = 50 ms)');
legend(ax4, legend_entries, 'Location', 'best');

%% TAB 4: Fourier Series - Varying T
T_values_demo = [0.02, 0.04, 0.06, 0.08];
n_fixed_demo = 40;
colors_T = {'r', 'g', 'b', 'm'};

tab4 = uitab(tabGroup, 'Title', '4. FS - Varying T');

for i = 1:length(T_values_demo)
    T_val = T_values_demo(i);
    t_idx = t_orig <= T_val;
    t_temp = t_orig(t_idx);
    x_temp = m_full(t_idx);
    [xhat_T, ~] = ffs(x_temp, t_temp, n_fixed_demo, T_val);
    
    ax_pos = [0.08, 0.77 - (i-1)*0.23, 0.88, 0.20];
    ax_t = axes('Parent', tab4, 'Position', ax_pos);
    plot(ax_t, t_orig*1000, m_full, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.5); hold(ax_t, 'on');
    plot(ax_t, t_temp*1000, real(xhat_T), colors_T{i}, 'LineWidth', 2);
    grid(ax_t, 'on'); xlabel(ax_t, 'Time (ms)'); ylabel(ax_t, 'Amplitude');
    title(ax_t, sprintf('T = %.0f ms (n = %d)', T_val*1000, n_fixed_demo));
    legend(ax_t, 'Original', sprintf('FS approx (T=%.0fms)', T_val*1000), 'Location', 'northeast');
    xlim(ax_t, [0, 100]); ylim(ax_t, [-1.2, 1.2]);
end

%  Fourier Series Error Analysis
n_range = 2:2:50;
T_fixed = 0.05;
errors_vs_n = zeros(size(n_range));

for i = 1:length(n_range)
    [xhat, ~] = ffs(x_chunk, t_chunk, n_range(i), T_fixed);
    errors_vs_n(i) = mean(abs(x_chunk - real(xhat)).^2) * (t_chunk(end)-t_chunk(1));
end

T_range = [0.02, 0.03, 0.04, 0.05, 0.075, 0.1];
n_fixed = 40;
errors_vs_T = zeros(size(T_range));

for i = 1:length(T_range)
    T_val = T_range(i);
    t_idx = t_orig <= T_val;
    t_temp = t_orig(t_idx);
    x_temp = m_full(t_idx);
    [xhat, ~] = ffs(x_temp, t_temp, n_fixed, T_val);
    errors_vs_T(i) = mean(abs(x_temp - real(xhat)).^2) * (t_temp(end)-t_temp(1));
end

%% TAB 5: FS Error Analysis
tab5 = uitab(tabGroup, 'Title', '5. FS Error Analysis');
ax5 = axes('Parent', tab5, 'Position', [0.08 0.15 0.4 0.75]);
semilogy(ax5, n_range, errors_vs_n, 'b-o', 'LineWidth', 2, 'MarkerSize', 6);
grid(ax5, 'on'); xlabel(ax5, 'Number of Harmonics (n)'); ylabel(ax5, 'Approximation Error Energy');
title(ax5, sprintf('4a. Error vs n (T = %.2f s fixed)', T_fixed));

ax6 = axes('Parent', tab5, 'Position', [0.55 0.15 0.4 0.75]);
plot(ax6, T_range*1000, errors_vs_T, 'r-s', 'LineWidth', 2, 'MarkerSize', 8);
grid(ax6, 'on'); xlabel(ax6, 'Period T (ms)'); ylabel(ax6, 'Approximation Error Energy');
title(ax6, sprintf('4b. Error vs T (n = %d fixed)', n_fixed));

% DTFT-based Sampling
fs_proper = fs_above;
[t_s, x_s] = sampling(t_orig, m_full, fs_proper);

Nf = 512;
[f_dtft, X_dtft] = dtft(x_s, fs_proper, Nf);

%% TAB 6: DTFT Spectrum
tab6 = uitab(tabGroup, 'Title', '6. DTFT Spectrum');
ax7 = axes('Parent', tab6, 'Position', [0.08 0.55 0.88 0.38]);
plot(ax7, f_dtft/1000, abs(X_dtft), 'LineWidth', 1.5);
grid(ax7, 'on'); xlabel(ax7, 'Frequency (kHz)'); ylabel(ax7, '|X(f)|');
title(ax7, '5a. DTFT Magnitude Spectrum');
xlim(ax7, [-fs_proper/2, fs_proper/2]/1000);

ax8 = axes('Parent', tab6, 'Position', [0.08 0.08 0.88 0.38]);
plot(ax8, f_dtft/1000, angle(X_dtft), 'LineWidth', 1.5);
grid(ax8, 'on'); xlabel(ax8, 'Frequency (kHz)'); ylabel(ax8, 'Phase (rad)');
title(ax8, '5b. DTFT Phase Spectrum');
xlim(ax8, [-fs_proper/2, fs_proper/2]/1000);

% QUANTIZATION
fprintf('\n=== Quantization ===\n');
m_s = x_s;

%% 2-Level Quantization
M2 = 2;
[thr2, lvl2] = uniform_quant_params(m_s, M2);
xq2 = quan(m_s, thr2, lvl2);
mse2 = mean((m_s - xq2).^2);

fprintf('2-level: thr = [%.3f], lvl = [%.3f, %.3f], MSE = %.6f\n', thr2, lvl2(1), lvl2(2), mse2);

%% TAB 7: 2-Level Quantization
tab7 = uitab(tabGroup, 'Title', '7. 2-Level Quant');
ax9 = axes('Parent', tab7, 'Position', [0.1 0.15 0.85 0.75]);
plot(ax9, t_s*1000, m_s, 'b', 'LineWidth', 1); hold(ax9, 'on');
stairs(ax9, t_s*1000, xq2, 'r', 'LineWidth', 1.5);
grid(ax9, 'on'); xlabel(ax9, 'Time (ms)'); ylabel(ax9, 'Amplitude');
title(ax9, '6. Two-Level Quantization');
legend(ax9, 'Original Samples', '2-level Quantized');
xlim(ax9, [0, 50]);

%% Uniform Multi-Level Quantization
M_values = [4, 8, 16, 32];
xq_uniform = cell(size(M_values));
mse_uniform = zeros(size(M_values));
thr_uniform = cell(size(M_values));
lvl_uniform = cell(size(M_values));

for i = 1:length(M_values)
    M = M_values(i);
    [thr_uniform{i}, lvl_uniform{i}] = uniform_quant_params(m_s, M);
    xq_uniform{i} = quan(m_s, thr_uniform{i}, lvl_uniform{i});
    mse_uniform(i) = mean((m_s - xq_uniform{i}).^2);
    fprintf('Uniform M=%d: MSE = %.6f\n', M, mse_uniform(i));
end

%% TAB 8: Uniform Quantization
tab8 = uitab(tabGroup, 'Title', '8. Uniform Quant');
for i = 1:length(M_values)
    M = M_values(i);
    ax_pos = [0.08 + mod(i-1,2)*0.48, 0.55 - floor((i-1)/2)*0.45, 0.4, 0.36];
    ax_u = axes('Parent', tab8, 'Position', ax_pos);
    plot(ax_u, t_s*1000, m_s, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.2); hold(ax_u, 'on');
    stairs(ax_u, t_s*1000, xq_uniform{i}, 'Color', [0.8 0.2 0.4], 'LineWidth', 1.5);
    grid(ax_u, 'on'); xlabel(ax_u, 'Time (ms)'); ylabel(ax_u, 'Amplitude');
    title(ax_u, sprintf('7.%d. Uniform Quantization (M = %d, MSE = %.4f)', i, M, mse_uniform(i)));
    legend(ax_u, 'Original', sprintf('M=%d', M));
    xlim(ax_u, [0, 50]);
end

%% Lloyd-Max Quantization
fprintf('\nLloyd-Max Quantization:\n');
M_lm_values = [4, 8, 16, 32];
xq_lm = cell(size(M_lm_values));
mse_lm = zeros(size(M_lm_values));
thr_lm = cell(size(M_lm_values));
lvl_lm = cell(size(M_lm_values));

for i = 1:length(M_lm_values)
    M = M_lm_values(i);
    [thr_lm{i}, lvl_lm{i}] = lloyd_max(m_s, M, 100, 1e-7);
    xq_lm{i} = quan(m_s, thr_lm{i}, lvl_lm{i});
    mse_lm(i) = mean((m_s - xq_lm{i}).^2);
    fprintf('Lloyd-Max M=%d: MSE = %.6f\n', M, mse_lm(i));
end

%% TAB 9: Lloyd-Max Quantization
tab9 = uitab(tabGroup, 'Title', '9. Lloyd-Max Quant');
for i = 1:length(M_lm_values)
    M = M_lm_values(i);
    ax_pos = [0.08 + mod(i-1,2)*0.48, 0.55 - floor((i-1)/2)*0.45, 0.4, 0.36];
    ax_lm = axes('Parent', tab9, 'Position', ax_pos);
    plot(ax_lm, t_s*1000, m_s, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.2); hold(ax_lm, 'on');
    stairs(ax_lm, t_s*1000, xq_lm{i}, 'Color', [0.2 0.7 0.3], 'LineWidth', 1.5);
    grid(ax_lm, 'on'); xlabel(ax_lm, 'Time (ms)'); ylabel(ax_lm, 'Amplitude');
    title(ax_lm, sprintf('8.%d. Lloyd-Max (M = %d, MSE = %.4f)', i, M, mse_lm(i)));
    legend(ax_lm, 'Original', sprintf('LM M=%d', M));
    xlim(ax_lm, [0, 50]);
end

%% TAB 10: MSE Comparison
tab10 = uitab(tabGroup, 'Title', '10. MSE Comparison');
ax10 = axes('Parent', tab10, 'Position', [0.1 0.15 0.8 0.75]);
semilogy(ax10, M_values, mse_uniform, 'b-o', 'LineWidth', 2, 'MarkerSize', 8); hold(ax10, 'on');
semilogy(ax10, M_lm_values, mse_lm, 'r-s', 'LineWidth', 2, 'MarkerSize', 8);
grid(ax10, 'on'); xlabel(ax10, 'Number of Levels (M)'); ylabel(ax10, 'MSE');
title(ax10, '9. MSE Comparison: Uniform vs Lloyd-Max');
legend(ax10, 'Uniform', 'Lloyd-Max', 'Location', 'best');

%% Reconstructed Signal Comparison (M=16)
idx_16 = find(M_values == 16, 1);
if isempty(idx_16)
    idx_16 = length(M_values);
    fprintf('Warning: M=16 not found, using M=%d instead\n', M_values(idx_16));
end
x_recon_uniform = reconstruct(t_orig, xq_uniform{idx_16}, fs_proper);
x_recon_lm = reconstruct(t_orig, xq_lm{idx_16}, fs_proper);

%% TAB 11: Reconstructed Signals
tab11 = uitab(tabGroup, 'Title', '11. Reconstructed');
ax11a = axes('Parent', tab11, 'Position', [0.08 0.55 0.88 0.38]);
plot(ax11a, t_orig*1000, m_full, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.5); hold(ax11a, 'on');
plot(ax11a, t_orig*1000, x_recon_uniform, 'Color', [0.8 0.2 0.4], 'LineWidth', 1.2);
grid(ax11a, 'on'); xlabel(ax11a, 'Time (ms)'); ylabel(ax11a, 'Amplitude');
title(ax11a, '10a. Reconstructed Signal: Uniform M=16');
legend(ax11a, 'Original', 'Reconstructed');
xlim(ax11a, [0, 100]);

ax11b = axes('Parent', tab11, 'Position', [0.08 0.08 0.88 0.38]);
plot(ax11b, t_orig*1000, m_full, 'Color', [0.2 0.4 0.8], 'LineWidth', 1.5); hold(ax11b, 'on');
plot(ax11b, t_orig*1000, x_recon_lm, 'Color', [0.2 0.7 0.3], 'LineWidth', 1.2);
grid(ax11b, 'on'); xlabel(ax11b, 'Time (ms)'); ylabel(ax11b, 'Amplitude');
title(ax11b, '10b. Reconstructed Signal: Lloyd-Max M=16');
legend(ax11b, 'Original', 'Reconstructed');
xlim(ax11b, [0, 100]);

% SOURCE CODING
if ~exist('idx_16', 'var') || isempty(idx_16)
    idx_16 = length(M_values);
end

test_cases = {
    sprintf('Uniform M=%d', M_values(idx_16)), xq_uniform{idx_16}, lvl_uniform{idx_16}
    sprintf('Lloyd-Max M=%d', M_lm_values(idx_16)), xq_lm{idx_16}, lvl_lm{idx_16}
};

results = cell(size(test_cases, 1), 1);

for tc = 1:size(test_cases, 1)
    name = test_cases{tc, 1};
    xq = test_cases{tc, 2};
    symbols = test_cases{tc, 3};
    
    fprintf('\n--- %s ---\n', name);
    
    [syms, p] = emp_dist(xq);
    H = entropy(p);
    fprintf('Entropy H = %.4f bits/symbol\n', H);
    
    [bits_fixed, L_fixed] = fixed_length_code(xq, symbols);
    fprintf('Fixed-length: L = %d bits/symbol, Total = %d bits\n', L_fixed, length(bits_fixed));
    
    dict = build_huffman(syms, p);
    [bits_huff, avgLen_huff] = huffman_encode(xq, dict);
    fprintf('Huffman: Avg length = %.4f bits/symbol, Total = %d bits\n', avgLen_huff, length(bits_huff));
    fprintf('Compression ratio: %.2f%%\n', (1 - avgLen_huff/L_fixed)*100);
    
    xq_decoded = huffman_decode(bits_huff, dict);
    decode_error = sum(xq(:) ~= xq_decoded);
    fprintf('Decoding errors: %d\n', decode_error);
    
    results{tc} = struct('name', name, 'H', H, 'L_fixed', L_fixed, ...
        'avgLen_huff', avgLen_huff, 'bits_fixed', length(bits_fixed), ...
        'bits_huff', length(bits_huff));
end

%% TAB 12: Source Coding Performance
tab12 = uitab(tabGroup, 'Title', '12. Source Coding');
num_results = length(results);
names = cell(num_results, 1);
H_vals = zeros(num_results, 1);
L_fixed_vals = zeros(num_results, 1);
L_huff_vals = zeros(num_results, 1);

for i = 1:num_results
    if ~isempty(results{i})
        names{i} = results{i}.name;
        H_vals(i) = results{i}.H;
        L_fixed_vals(i) = results{i}.L_fixed;
        L_huff_vals(i) = results{i}.avgLen_huff;
    end
end

ax12 = axes('Parent', tab12, 'Position', [0.1 0.15 0.8 0.75]);
x_pos = 1:num_results;
bar_width = 0.25;
bar(ax12, x_pos - bar_width, H_vals, bar_width, 'FaceColor', 'g'); hold(ax12, 'on');
bar(ax12, x_pos, L_fixed_vals, bar_width, 'FaceColor', 'b');
bar(ax12, x_pos + bar_width, L_huff_vals, bar_width, 'FaceColor', 'r');
set(ax12, 'XTick', x_pos, 'XTickLabel', names);
ylabel(ax12, 'Bits per Symbol'); grid(ax12, 'on');
title(ax12, '11. Source Coding Performance');
legend(ax12, 'Entropy H', 'Fixed-length', 'Huffman', 'Location', 'best');
ylim(ax12, [0, max([H_vals; L_fixed_vals; L_huff_vals])*1.15]);
 
%  BLOCK SOURCE CODING
k_values = [2, 3, 4];
block_results = cell(length(k_values), 1);

% Use Lloyd-Max M=16 for block coding
if exist('idx_16', 'var') && ~isempty(idx_16) && idx_16 <= length(xq_lm)
    xq_block = xq_lm{idx_16};
    symbols_block = lvl_lm{idx_16};
else
    % Fallback to last available
    idx_16 = length(xq_lm);
    xq_block = xq_lm{idx_16};
    symbols_block = lvl_lm{idx_16};
    fprintf('Using M=%d for block coding (M=16 not available)\n', M_lm_values(idx_16));
end

fprintf('\n=== Forming length-k blocks A^k ===\n');
fprintf('Alphabet size |A| = %d\n', length(symbols_block));
fprintf('Testing block sizes k = [%s]\n', num2str(k_values));

for ki = 1:length(k_values)
    k = k_values(ki);
    fprintf('\n--- Block size k = %d ---\n', k);
    
    % Reshape into blocks 
    n_samples = length(xq_block);
    n_blocks = floor(n_samples / k);
    xq_blocks = reshape(xq_block(1:n_blocks*k), k, n_blocks)';
    
    fprintf('Number of samples: %d\n', n_samples);
    fprintf('Number of k-blocks: %d\n', n_blocks);
    fprintf('Possible block symbols |A^k| = %d\n', length(symbols_block)^k);
    
    % Convert blocks to single symbols (concatenate)
    block_symbols = zeros(n_blocks, 1);
    for i = 1:n_blocks
        % Map k-tuple to unique integer
        block_symbols(i) = 0;
        for j = 1:k
            % Find index of symbol
            idx_sym = find(symbols_block == xq_blocks(i,j), 1);
            block_symbols(i) = block_symbols(i) * length(symbols_block) + (idx_sym-1);
        end
    end
    
    % Get empirical distribution of blocks p(a^k)
    [block_syms, block_p] = emp_dist(block_symbols);
    fprintf('Unique blocks observed: %d / %d possible\n', length(block_syms), length(symbols_block)^k);
    
    % Calculate block entropy Hk and rate Hk/k
    H_k = entropy(block_p);
    fprintf('\n Block entropy H_%d = %.4f bits/block\n', k, H_k);
    fprintf('    Per-symbol rate H_%d/%d = %.4f bits/symbol\n', k, k, H_k/k);
    
    % Fixed-length for blocks
    L_fixed_block = ceil(log2(length(symbols_block)^k));
    L_fixed_per_symbol = L_fixed_block / k;
    fprintf('\n Fixed-length coding:\n');
    fprintf('       %d bits/block = %.4f bits/symbol\n', L_fixed_block, L_fixed_per_symbol);
    fprintf('       Total bits: %d\n', L_fixed_block * n_blocks);
    
    % Huffman for blocks
    fprintf('\n Huffman coding on p(a^k):\n');
    dict_block = build_huffman(block_syms, block_p);
    [bits_huff_block, avgLen_block] = huffman_encode(block_symbols, dict_block);
    avgLen_per_symbol = avgLen_block / k;
    fprintf('        %.4f bits/block = %.4f bits/symbol\n', avgLen_block, avgLen_per_symbol);
    fprintf('        Total bits: %d\n', length(bits_huff_block));
    
    % Efficiency comparison
    fprintf('\n Efficiency Analysis:\n');
    fprintf('    Entropy rate H_%d/%d:        %.4f bits/symbol (lower bound)\n', k, k, H_k/k);
    fprintf('    Fixed-length ℓ_fixed:       %.4f bits/symbol\n', L_fixed_per_symbol);
    fprintf('    Huffman avg length ℓ̄_%d:     %.4f bits/symbol\n', k, avgLen_per_symbol);
    fprintf('    Compression vs fixed:       %.2f%%\n', (1 - avgLen_per_symbol/L_fixed_per_symbol)*100);
    fprintf('    Huffman overhead vs H_%d/%d:  %.4f bits/symbol (%.2f%%)\n', ...
        k, k, avgLen_per_symbol - H_k/k, (avgLen_per_symbol/(H_k/k) - 1)*100);
    
    % Store results
    block_results{ki} = struct('k', k, 'H_k', H_k, 'rate', H_k/k, ...
        'L_fixed', L_fixed_per_symbol, 'L_huff', avgLen_per_symbol, ...
        'n_blocks', n_blocks, 'total_bits_fixed', L_fixed_block * n_blocks, ...
        'total_bits_huff', length(bits_huff_block), ...
        'unique_blocks', length(block_syms), 'possible_blocks', length(symbols_block)^k);
end

%% TAB 13: Block Source Coding Performance
tab13 = uitab(tabGroup, 'Title', '13. Block Coding');

% Create subplots for comprehensive analysis
ax13a = axes('Parent', tab13, 'Position', [0.08 0.55 0.4 0.38]);
k_plot = cellfun(@(x) x.k, block_results);
rate_plot = cellfun(@(x) x.rate, block_results);
L_fixed_plot = cellfun(@(x) x.L_fixed, block_results);
L_huff_plot = cellfun(@(x) x.L_huff, block_results);

plot(ax13a, k_plot, rate_plot, 'g-o', 'LineWidth', 2, 'MarkerSize', 8); hold(ax13a, 'on');
plot(ax13a, k_plot, L_fixed_plot, 'b-s', 'LineWidth', 2, 'MarkerSize', 8);
plot(ax13a, k_plot, L_huff_plot, 'r-d', 'LineWidth', 2, 'MarkerSize', 8);
grid(ax13a, 'on'); xlabel(ax13a, 'Block size k'); ylabel(ax13a, 'Bits per symbol');
title(ax13a, '12a. Block Coding: Bits per Symbol');
legend(ax13a, 'Entropy rate H_k/k', 'Fixed-length', 'Huffman', 'Location', 'best');

% Total bits comparison
ax13b = axes('Parent', tab13, 'Position', [0.55 0.55 0.4 0.38]);
total_fixed = cellfun(@(x) x.total_bits_fixed, block_results);
total_huff = cellfun(@(x) x.total_bits_huff, block_results);
bar_data = [total_fixed'; total_huff']' / 1000; % Convert to kilobits
bar(ax13b, k_plot, bar_data);
grid(ax13b, 'on'); xlabel(ax13b, 'Block size k'); ylabel(ax13b, 'Total bits (kb)');
title(ax13b, '12b. Total Bits Required');
legend(ax13b, 'Fixed-length', 'Huffman', 'Location', 'best');

% Block sparsity analysis
ax13c = axes('Parent', tab13, 'Position', [0.08 0.08 0.4 0.38]);
unique_blocks = cellfun(@(x) x.unique_blocks, block_results);
possible_blocks = cellfun(@(x) x.possible_blocks, block_results);
sparsity = (1 - unique_blocks ./ possible_blocks) * 100;
bar(ax13c, k_plot, [unique_blocks'; possible_blocks']');
set(ax13c, 'YScale', 'log');
grid(ax13c, 'on'); xlabel(ax13c, 'Block size k'); ylabel(ax13c, 'Number of blocks (log scale)');
title(ax13c, '12c. Block Sparsity (Unique vs Possible)');
legend(ax13c, 'Observed unique', 'Total possible |A|^k', 'Location', 'best');

% Compression efficiency
ax13d = axes('Parent', tab13, 'Position', [0.55 0.08 0.4 0.38]);
compression_ratio = (1 - L_huff_plot ./ L_fixed_plot) * 100;
bar(ax13d, k_plot, compression_ratio, 'FaceColor', [0.8 0.2 0.4]);
grid(ax13d, 'on'); xlabel(ax13d, 'Block size k'); ylabel(ax13d, 'Compression gain (%)');
title(ax13d, '12d. Huffman Compression vs Fixed-Length');
ylim(ax13d, [0 max(compression_ratio)*1.2]);

% END-TO-END PERFORMANCE
fprintf('\n=== End-to-End Performance ===\n');

% Compare different quantizer + coding strategies
% Ensure we have valid M values
if length(M_values) < 2
    M_low = M_values(1);
    M_high = M_values(1);
else
    M_low = M_values(2);    % Second M 
    M_high = M_values(end); % Highest M
end

strategies = {
    sprintf('Uniform M=%d + Fixed', M_low), M_low, 'uniform', 'fixed';
    sprintf('Uniform M=%d + Huffman', M_low), M_low, 'uniform', 'huffman';
    sprintf('Uniform M=%d + Fixed', M_high), M_high, 'uniform', 'fixed';
    sprintf('Uniform M=%d + Huffman', M_high), M_high, 'uniform', 'huffman';
    sprintf('Lloyd-Max M=%d + Huffman', M_low), M_low, 'lloyd', 'huffman';
    sprintf('Lloyd-Max M=%d + Huffman', M_high), M_high, 'lloyd', 'huffman';
};

e2e_results = zeros(size(strategies, 1), 4); % MSE, bits/sample, SNR, bitrate
valid_results = false(size(strategies, 1), 1); % Track which strategies succeeded

for si = 1:size(strategies, 1)
    name = strategies{si, 1};
    M = strategies{si, 2};
    quant_type = strategies{si, 3};
    coding_type = strategies{si, 4};
    
    % Get quantized signal - check both uniform and Lloyd-Max arrays
    idx_M = find(M_values == M, 1);
    idx_M_lm = find(M_lm_values == M, 1);
    
    if strcmp(quant_type, 'uniform')
        if isempty(idx_M) || idx_M > length(xq_uniform)
            fprintf('Warning: M=%d not found in uniform, skipping %s\n', M, name);
            continue;
        end
        xq_e2e = xq_uniform{idx_M};
        symbols_e2e = lvl_uniform{idx_M};
    else
        if isempty(idx_M_lm) || idx_M_lm > length(xq_lm)
            fprintf('Warning: M=%d not found in Lloyd-Max, skipping %s\n', M, name);
            continue;
        end
        xq_e2e = xq_lm{idx_M_lm};
        symbols_e2e = lvl_lm{idx_M_lm};
    end
    
    % Encode
    if strcmp(coding_type, 'fixed')
        [bits_e2e, ~] = fixed_length_code(xq_e2e, symbols_e2e);
        bits_per_sample = ceil(log2(M));
    else
        [syms_e2e, p_e2e] = emp_dist(xq_e2e);
        dict_e2e = build_huffman(syms_e2e, p_e2e);
        [bits_e2e, bits_per_sample] = huffman_encode(xq_e2e, dict_e2e);
    end
    
    % Reconstruct
    x_recon_e2e = reconstruct(t_orig, xq_e2e, fs_proper);
    
    % Compute metrics
    mse_e2e = mean((m_full - x_recon_e2e).^2);
    signal_power = mean(m_full.^2);
    snr_e2e = 10*log10(signal_power / (mse_e2e + eps));
    bitrate = bits_per_sample * fs_proper;
    
    e2e_results(si, :) = [mse_e2e, bits_per_sample, snr_e2e, bitrate];
    valid_results(si) = true;
    
    fprintf('%s: MSE=%.6f, %.3f bits/sample, SNR=%.2f dB, %.1f kbps\n', ...
        name, mse_e2e, bits_per_sample, snr_e2e, bitrate/1000);
end