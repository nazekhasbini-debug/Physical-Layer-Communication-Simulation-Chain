function [thr, lvl] = lloyd_max(x, M, max_iter, tol)
    if nargin < 3, max_iter = 50; end
    if nargin < 4, tol = 1e-6;    end
    x = x(:).';

    [thr, lvl] = uniform_quant_params(x, M);

    for it = 1:max_iter
        lvl_old = lvl;
        thr = 0.5*(lvl(1:end-1) + lvl(2:end));
        idx = zeros(1, numel(x));    
        
        for i = 1:numel(x)                  
            count = 0;                      
            for t = 1:numel(thr)            
                if x(i) > thr(t)
                    count = count + 1;
                end
            end
            idx(i) = count + 1;             
        end

        for m = 1:M
            xm = x(idx == m);          
            if ~isempty(xm)
                lvl(m) = mean(xm);
            end
             
        end

        if max(abs(lvl - lvl_old)) < tol
            break
        end
    end
end