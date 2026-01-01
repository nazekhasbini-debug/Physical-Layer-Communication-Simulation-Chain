function x_hat = zf_equalizer(y, h, Lg)
    h  = h(:);
    H = convmtx(h, Lg);           
    Ltot = size(H, 1);
    d = ceil(Ltot/2);
    e = zeros(Ltot, 1);
    e(d) = 1;
    HtH = H' * H;
    HtE = H' * e;
    gZF = HtH \ HtE;
    z = filter(gZF, 1, y);
    delay = d - 1; 

    if length(z) > delay
        z = z(delay + 1 : end);
    end

    x_hat = z;
end
