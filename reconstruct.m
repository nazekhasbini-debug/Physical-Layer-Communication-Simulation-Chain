function xrcon = reconstruct(t, x_sample, fs)

if isempty(x_sample)
    xrcon = zeros(size(t));
    return;
end

t = t(:).';
x_sample = x_sample(:).';
Ts = 1/fs;

t0 = min(t); 
M = length(x_sample);
t_s = t0 + (0:(M-1))*Ts;

xrcon = zeros(size(t));
for k = 1:M
    arg = (t - t_s(k)) / Ts;
    sinc_vals = ones(size(arg));  
    nonzero_idx = abs(arg) > 1e-10;
    
    sinc_vals(nonzero_idx) = sin(pi * arg(nonzero_idx)) ./ (pi * arg(nonzero_idx));
    
    xrcon = xrcon + x_sample(k) * sinc_vals;
end

end