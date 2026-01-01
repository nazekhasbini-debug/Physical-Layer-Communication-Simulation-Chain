function y = awgn_channel(x, Es, SNR_dB)
    x = x(:)';
    SNR_linear = 10^(SNR_dB/10);
    sigma_squared = Es / SNR_linear;
    sigma = sqrt(sigma_squared / 2); 
    noise_real = sigma * randn(size(x));
    noise_imag = sigma * randn(size(x));
    n = noise_real + 1j*noise_imag;
    y = x + n;
end