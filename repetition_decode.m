function b_hat = repetition_decode(c_hat, r)
    c_hat = double(c_hat(:)).';  
    L = length(c_hat);
    num_blocks = floor(L / r);
    c_used = c_hat(1 : num_blocks * r);
    c_blocks = reshape(c_used, r, num_blocks);
    votes = sum(c_blocks, 1);       
    b_hat = votes >= (r/2);          
    b_hat = logical(b_hat);
end
