function b = bpsk_demod(x)
    b = zeros(size(x));
    for i = 1:length(x)
        if real(x(i)) >= 0
            b(i) = 1;
        else
            b(i) = 0;
        end
    end
end