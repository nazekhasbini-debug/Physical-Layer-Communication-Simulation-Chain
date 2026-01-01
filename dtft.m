function [f_axis, Xf] = dtft(x, fs, Nf)

    if nargin < 3 || isempty(Nf), Nf = 1024; end
    if nargin < 2
        error('dtft_manual:NotEnoughInputs','Provide x and fs.');
    end
    if fs <= 0
        error('dtft_manual:BadFs','Sampling rate fs must be > 0.');
    end

    x = double(x(:)).';          
    N = numel(x);
    f_axis = linspace(-fs/2, fs/2, Nf);  
    n = 0:N-1;
    Xf = zeros(1, Nf);

    for k = 1:Nf
        fk = f_axis(k);
        s = 0;
        for ni = 1:N
            s = s + x(ni) * exp(-1j*2*pi*fk*(n(ni))/fs);
        end
        Xf(k) = s;
    end
end
