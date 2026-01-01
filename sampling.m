function [t_sample, x_sample] = sampling(t, x_t, fs)
    Ts = 1/fs;
    t0 = t(1);  
    t1 = t(end);
    t_sample = t0 : Ts : t1;
    x_sample = interp1(t, x_t, t_sample, 'linear', 'extrap');
end