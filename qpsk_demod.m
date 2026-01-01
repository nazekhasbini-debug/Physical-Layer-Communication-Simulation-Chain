function b = qpsk_demod(x)
if size(x, 1) > 1
    x = x(:).';
end

N = length(x);
b = zeros(1, 2*N); 

for k = 1:N
    re = real(x(k));
    im = imag(x(k));
    
    if re >= 0 && im >= 0
        b(2*k-1) = 1;
        b(2*k)   = 1;
    elseif re < 0 && im >= 0
        b(2*k-1) = 1;
        b(2*k)   = 0;
    elseif re < 0 && im < 0
        b(2*k-1) = 0;
        b(2*k)   = 0;
    else
        b(2*k-1) = 0;
        b(2*k)   = 1;
    end
end

end