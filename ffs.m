function [xhat, ck] = ffs(xt, t, n, T)
    xt = xt(:).';
    t = t(:).';
    dt = mean(diff(t));
    
    a = 0;    
    b = T;    
    
    mask = (t >= a) & (t <= b);
    t_in = t(mask);    
    x_in = xt(mask);   
    
    kvec = -n:n;
    ck = zeros(size(kvec));
    
    for j = 1:numel(kvec)
        k = kvec(j);
        kernel = exp(-1j*2*pi*k*(t_in)/T);    
        ck(j) = (1/T) * sum( x_in .* kernel ) * dt;
    end
    
    xhat = zeros(size(t));
    for j = 1:numel(kvec)
        k = kvec(j);
        xhat = xhat + ck(j) * exp( 1j*2*pi*k*(t)/T );
    end
    
    xhat = xhat(:).';
    ck = ck(:).';
end