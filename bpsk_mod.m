function x = bpsk_mod(b, A)
    x = zeros(size(b));
    for i = 1:length(b)
        if b(i) == 1
            x(i) = A;
        else
            x(i) = -A;
        end
    end
end