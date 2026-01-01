function [thr, lvl, delta, xmin, xmax] = uniform_quant_params(x, M)
    x = x(:).';
    xmin = min(x); 
    xmax = max(x);

    if xmin == xmax
        xmin = xmin - 1; 
        xmax = xmax + 1; 
    end

    delta = (xmax - xmin)/M;
    thr = xmin + (1:M-1)*delta;
    m = 1:M;                         
    lvl = xmin + (m - 0.5) * delta;  
end
