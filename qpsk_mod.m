function x = qpsk_mod(b, A)
if size(b, 1) > 1
    b = b(:).';
end

N = length(b);
if mod(N, 2) ~= 0
    error('Number of bits must be even for QPSK modulation');
end

Nsym = N / 2;
x = zeros(1, Nsym);
norm_factor = A / sqrt(2);

for k = 1:Nsym
    b1 = b(2*k-1);
    b2 = b(2*k);
    
    if b1 == 1 && b2 == 1
        x(k) = norm_factor * (1 + 1j);
    elseif b1 == 1 && b2 == 0
        x(k) = norm_factor * (-1 + 1j);
    elseif b1 == 0 && b2 == 0
        x(k) = norm_factor * (-1 - 1j);
    else 
        x(k) = norm_factor * (1 - 1j);
    end
end

end